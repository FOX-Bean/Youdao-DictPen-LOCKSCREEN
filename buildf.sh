#!/bin/bash
set -e
cd "$(dirname "$0")"

PROJECT_ROOT="$(pwd)"

# 交叉工具链压缩包名可用环境变量覆盖：
#   X7 Pro (aarch64): aarch64--glibc--stable-2022.08-1.tar.bz2（默认）
#   S7 Pro (armhf):   例如 arm--glibc--stable-2022.08-1.tar.bz2，解压出 armv7 目录
#                     用法：TOOLCHAIN_TAR_NAME="arm--glibc--stable-2022.08-1.tar.bz2" TOOLCHAIN_DIR_NAME="arm" bash buildf.sh
EXPECTED_TOOLCHAIN_TAR="${TOOLCHAIN_TAR_NAME:-aarch64--glibc--stable-2022.08-1.tar.bz2}"
TOOLCHAIN_DIR_NAME="${TOOLCHAIN_DIR_NAME:-aarch64}"

for cmd in cmake make node pnpm tar bzip2 find sed strings; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        exit 1
    fi
done

TOOLCHAIN_DIR="$PROJECT_ROOT/$TOOLCHAIN_DIR_NAME"
TOOLCHAIN_BIN="$TOOLCHAIN_DIR/bin"
TOOLCHAIN_TAR="$PROJECT_ROOT/$EXPECTED_TOOLCHAIN_TAR"

NEED_EXTRACT=0
if ! ls "$TOOLCHAIN_BIN"/*-gcc >/dev/null 2>&1; then
    NEED_EXTRACT=1
fi

if [ "$NEED_EXTRACT" = "1" ]; then
    if [ ! -f "$TOOLCHAIN_TAR" ]; then
        echo "Missing toolchain tar: $TOOLCHAIN_TAR" >&2
        exit 1
    fi
    rm -rf "$TOOLCHAIN_DIR"
    echo "Extracting toolchain to $PROJECT_ROOT ..."
    tar -xjf "$TOOLCHAIN_TAR" -C "$PROJECT_ROOT"

    SRC_DIR=$(find "$PROJECT_ROOT" -maxdepth 1 -mindepth 1 -type d -name "${TOOLCHAIN_DIR_NAME}--glibc*" | head -n1)
    if [ -n "$SRC_DIR" ] && [ "$SRC_DIR" != "$TOOLCHAIN_DIR" ]; then
        mv "$SRC_DIR" "$TOOLCHAIN_DIR"
    fi

    chmod -R u+rwX,go+rX "$TOOLCHAIN_DIR"
    chmod -R +x "$TOOLCHAIN_DIR"
    if [ -f "$TOOLCHAIN_DIR/relocate-sdk.sh" ]; then
        (cd "$TOOLCHAIN_DIR" && bash ./relocate-sdk.sh || true)
    fi
fi

GCC=$(find "$TOOLCHAIN_BIN" -maxdepth 1 -name "*-gcc" 2>/dev/null | head -n1)
if [ -z "$GCC" ]; then
    exit 1
fi
PREFIX="${GCC%gcc}"

rm -rf jsapi/build
mkdir -p jsapi/build
export CROSS_TOOLCHAIN_PREFIX="$PREFIX"
cmake -S jsapi -B jsapi/build \
    -DCMAKE_C_COMPILER="${PREFIX}gcc" \
    -DCMAKE_CXX_COMPILER="${PREFIX}g++" \
    -DCMAKE_BUILD_TYPE=Release
make -C jsapi/build -j"$(nproc)"
unset CROSS_TOOLCHAIN_PREFIX

if [ ! -f jsapi/build/libjsapi_editor.so ]; then
    exit 1
fi

rm -f ui/libs/*.so
mkdir -p ui/libs
cp jsapi/build/libjsapi_editor.so ui/libs/
chmod +x ui/libs/*.so

GLIBC_REQ=$(strings ui/libs/libjsapi_editor.so | grep -E '^GLIBC_2\.[0-9]+$' | sort -V | tail -1)
if [ "$GLIBC_REQ" = "GLIBC_2.37" ] || [ "$GLIBC_REQ" = "GLIBC_2.38" ] || [ "$GLIBC_REQ" = "GLIBC_2.39" ] || [ "$GLIBC_REQ" = "GLIBC_2.40" ]; then
    exit 1
fi

NEED_INSTALL=0
if [ ! -d ui/node_modules ]; then
    NEED_INSTALL=1
elif [ ! -f ui/node_modules/.modules.yaml ] \
     && [ ! -f node_modules/.modules.yaml ]; then
    NEED_INSTALL=1
fi

if [ "$NEED_INSTALL" = "1" ]; then
    pnpm -C ui install
fi

for base in "$PROJECT_ROOT/node_modules" "$PROJECT_ROOT/ui/node_modules"; do
    [ -d "$base" ] || continue
    find -L "$base/.bin" -type f -exec chmod +x {} \; 2>/dev/null || true
    find "$base" -maxdepth 5 -type f -path "*/.bin/*" -exec chmod +x {} \; 2>/dev/null || true
done

VUE3_VERSION=""
for p in "$PROJECT_ROOT/ui/node_modules/vue/package.json" \
         "$PROJECT_ROOT/node_modules/vue/package.json"; do
    if [ -f "$p" ]; then
        VUE3_VERSION=$(node -e "console.log(require('$p').version)" 2>/dev/null || echo "")
        [ -n "$VUE3_VERSION" ] && break
    fi
done
if [ -z "$VUE3_VERSION" ]; then
    VUE3_VERSION="3.5.17"
fi

PATCH_COUNT=0
for base in "$PROJECT_ROOT/node_modules" "$PROJECT_ROOT/ui/node_modules"; do
    [ -d "$base" ] || continue
    while IFS= read -r -d '' pkg; do
        sed -i -E '0,/"version"[[:space:]]*:[[:space:]]*"[^"]*"/s//"version": "'"${VUE3_VERSION}"'"/' "$pkg"
        PATCH_COUNT=$((PATCH_COUNT+1))
    done < <(find "$base" -path "*aiot-vue-cli*" -path "*vue-template-compiler*" -name "package.json" -print0 2>/dev/null)
done

if [ "$PATCH_COUNT" -eq 0 ]; then
    for base in "$PROJECT_ROOT/node_modules" "$PROJECT_ROOT/ui/node_modules"; do
        [ -d "$base" ] || continue
        while IFS= read -r -d '' js; do
            sed -i "s#require(['\"]\./package\.json['\"])\.version#require('vue/package.json').version#g" "$js"
        done < <(find "$base" -path "*aiot-vue-cli*" -path "*vue-template-compiler*" -name "index.js" -print0 2>/dev/null)
    done
fi

rm -rf ui/.falcon_
rm -f ui/800*.amr

pnpm -C ui package

mkdir -p dist
AMR=$(find ui -maxdepth 1 -name "800*.amr" | head -n1)
if [ -z "$AMR" ]; then
    exit 1
fi
cp -f "$AMR" dist/miniapp.amr

# 编译产物已就绪：dist/miniapp.amr。下面只是 WSL 下顺手复制到 Windows 桌面，失败不影响交付
{
    DESKTOP_WIN=$(powershell.exe -NoProfile -Command "[Environment]::GetFolderPath('Desktop')" 2>/dev/null | tr -d '\r')
    DESKTOP_WSL=""
    if [ -n "$DESKTOP_WIN" ]; then
        DESKTOP_WSL=$(wslpath "$DESKTOP_WIN" 2>/dev/null || echo "")
    fi
    if [ -n "$DESKTOP_WSL" ] && [ -d "$DESKTOP_WSL" ]; then
        mkdir -p "$DESKTOP_WSL" 2>/dev/null || true
        cp -f dist/miniapp.amr "$DESKTOP_WSL/miniapp.amr" 2>/dev/null || true
        echo "已复制到 Windows 桌面: $DESKTOP_WSL/miniapp.amr"
    fi
} || true
echo "BUILD OK: dist/miniapp.amr"