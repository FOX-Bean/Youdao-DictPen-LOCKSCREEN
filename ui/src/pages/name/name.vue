<template>
  <div :style="lockStyle()">
    <image :src="wallBotSrc" :style="st.wall" resize="cover" />
    <image v-if="wallBotSrc !== wallSrc" :src="wallSrc" :style="wallTopStyle()" resize="cover" />
    <div v-if="wallKind === 'user'" :style="st.userDim"></div>

    <div v-if="toast !== ''" :style="toastStyle()">
      <text :style="st.toastTxt">{{ toast }}</text>
    </div>

    <div v-if="regState === 'ok' && !setOpen && !padOpen && !wallOpen && !toolOpen && !ringOpen && !securityOpen && !sponsorOpen && !weatherOpen && !wheelOpen" :style="st.tapLayer" @click="onTap" @touchstart="tpStart" @touchmove="tpMove" @touchend="tpEnd">
      <div :style="clockWrapStyle()">
        <div :style="st.timeRow">
          <text :style="st.timeTxt">{{ hh }}</text>
          <text :style="sepStyle()">:</text>
          <text :style="st.timeTxt">{{ mm }}</text>
        </div>
        <div :style="st.dateRow">
          <div :style="st.rule"></div>
          <text :style="st.dateTxt">{{ dateStr }}</text>
        </div>
        <div :style="st.wxRow1">
          <image :style="wxIcoStyle()" :src="wxIco" resize="contain" />
          <text :style="st.wxTemp">{{ wxTemp }}</text>
          <text :style="st.wxDesc">{{ wxDesc }}</text>
        </div>
        <text :style="st.wxLine2">{{ wxLine2 }}</text>
        <text :style="st.wxCacheTag">{{ wxCacheLabel }}</text>
      </div>

      <div :style="st.hint">
        <div v-for="(d, i) in 3" :key="'hd' + i" :style="hintDotStyle(i)"></div>
        <text :style="st.hintTxt">{{ hint }}</text>
      </div>
    </div>
    <div v-if="regState === 'ok' && !setOpen && !padOpen && !wallOpen && !toolOpen && !ringOpen && !securityOpen && !sponsorOpen && !weatherOpen && !wheelOpen && !alarmFiring" :style="btnPressStyle(st.gear, 'gear')" @touchstart="pressDown('gear')" @touchend="pressUp()" @click="openSettings">
      <image :style="st.gearIco" :src="ICO.settings" resize="contain" />
    </div>

    <div v-if="padOpen" :style="st.padBlank" @click="closePad"></div>
    <div v-if="padOpen" :style="padFade()" @click="noop">
      <div :style="st.padTopRow">
        <text :style="st.padMsg">{{ padMsg }}</text>
        <div :style="st.padDots">
          <div v-for="(d, i) in 4" :key="'pd' + i" :style="padDotStyle(i)"></div>
        </div>
      </div>
      <div v-for="(row, ri) in padRows" :key="'pr' + ri" :style="st.padRow">
        <div v-for="(k, ki) in row" :key="'pk' + ri + '_' + ki" :style="padKeyStyle(k)"
          @click="padPress(k)" @touchstart="padTouch(k)" @touchend="padUntouch(k)">
          <text :style="st.padKeyTxt">{{ k }}</text>
        </div>
      </div>
    </div>

    <div :style="scrimStyle()" @click="noop"></div>

    <div v-if="wheelOpen" :style="panelFade()">
      <div :style="st.ktHead">
        <text :style="st.ktTitle">{{ whPreview() }}</text>
        <div :style="btnPressStyle(st.ktClose, 'wclose')" @touchstart="pressDown('wclose')" @touchend="pressUp()" @click="closeWheel"><image :style="st.ktCloseIco" :src="ICO.x" resize="contain" /></div>
      </div>
      <div :style="st.whArea">
        <div v-for="(c, ci) in whColDefs()" :key="'wc' + c.k" :style="st.whCol">
          <div :style="st.whBand"></div>
          <scroller :style="st.whScroll" :show-scrollbar="false" :scrollEventInterval="24" :offset-accuracy="4"
            @scroll="whScroll(c.k, $event)">
            <div :ref="'wha_' + c.k + '_0'" :style="st.whSp"></div>
            <div :ref="'wha_' + c.k + '_1'" :style="st.whSp"></div>
            <div v-for="v in whMax(c.k) + 1" :key="c.k + '_' + v" :ref="'whr_' + c.k + '_' + (v - 1)"
              :style="st.whRowBox" @click="whTap(c.k, v - 1)">
              <text :style="whRowTxt(c.k, v - 1)">{{ whTxt(v - 1) }}</text>
            </div>
            <div :style="st.whSp2"></div>
          </scroller>
        </div>
        <text :style="st.whColon">:</text>
      </div>
      <div :style="st.whFoot">
        <div :style="btnPressStyle(st.whCancel, 'whc')" @touchstart="pressDown('whc')" @touchend="pressUp()" @click="closeWheel"><text :style="st.whBtnTxtDim">取消</text></div>
        <div :style="btnPressStyle(st.whOk, 'who')" @touchstart="pressDown('who')" @touchend="pressUp()" @click="whConfirm"><text :style="st.whBtnTxt">确定</text></div>
      </div>
    </div>

    <div v-if="setOpen" :style="panelFade()">
      <div :style="st.setHead">
        <text :style="st.ktTitle">锁屏设置</text>
        <div :style="btnPressStyle(st.setClose, 'sclose')" @touchstart="pressDown('sclose')" @touchend="pressUp()" @click="closeSettings">
          <image :style="st.setCloseIco" :src="ICO.x" resize="contain" />
        </div>
      </div>

      <div :style="st.settingsGrid">
        <div v-for="(row, ri) in settingsRows" :key="'sr' + ri" :style="st.settingRow">
          <div v-for="(item, ii) in row" :key="item.key" :style="btnPressStyle(st.settingTile, 'sti' + item.key)" @touchstart="pressDown('sti' + item.key)" @touchend="pressUp()" @click="openSettingItem(item.key)">
            <image :style="st.settingIcon" :src="item.icon" resize="contain" />
            <div :style="st.settingCopy">
              <text :style="st.settingLabel">{{ item.label }}</text>
              <text :style="st.settingDetail">{{ item.detail }}</text>
            </div>
            <image :style="st.settingArrow" :src="ICO.chevronRight || ICO.x" resize="contain" />
          </div>
        </div>
      </div>

    </div>

    <div v-if="wallOpen" :style="panelFade()">
      <div :style="st.setHead">
        <text :style="st.ktTitle">选择壁纸</text>
        <div :style="btnPressStyle(st.setClose, 'wlclose')" @touchstart="pressDown('wlclose')" @touchend="pressUp()" @click="closeWallPanel">
          <image :style="st.setCloseIco" :src="ICO.x" resize="contain" />
        </div>
      </div>
      <scroller :style="st.wallScroll" :show-scrollbar="false">
        <div v-for="(row, ri) in wallPageRows" :key="'wr' + ri" :style="st.wallRow">
          <div v-for="(it, ii) in row" :key="it.key" :style="st.cell" @click="chooseWall(it)">
            <image :style="st.cellImg" :src="it.thumb || it.src" resize="cover" />
            <div v-if="isWallOn(it.kind, it.key)" :style="st.cellOn"></div>
          </div>
        </div>
      </scroller>
      <div :style="st.wallCaption">
        <text :style="st.wallCapTxt">{{ wallCapText }}</text>
      </div>
    </div>

    <div v-if="toolOpen" :style="panelFade()">
      <div :key="'th' + toolTab" :style="st.ktHead">
        <text :style="st.ktTitle">闹钟与计时</text>
        <div :style="st.ktHeadBtns">
          <div :style="btnPressStyle(toolPlusStyle(), 'tplus')" @touchstart="pressDown('tplus')" @touchend="pressUp()" @click="onPlusTap"><image :style="st.ktCloseIco" :src="ICO.plus" resize="contain" /></div>
          <div :style="btnPressStyle(st.ktClose, 'tclose')" @touchstart="pressDown('tclose')" @touchend="pressUp()" @click="closeToolPanel"><image :style="st.ktCloseIco" :src="ICO.x" resize="contain" /></div>
        </div>
      </div>
      <div :key="'tt' + toolTab" :style="st.ktTabs">
        <div v-for="(tb, ti) in toolTabs" :key="'tb' + ti" :style="btnPressStyle(tabStyle(tb.key), 'tb' + tb.key)" @touchstart="pressDown('tb' + tb.key)" @touchend="pressUp()" @click="setToolTab(tb.key)">
          <text :style="tabTxtStyle(tb.key)">{{ tb.name }}</text>
        </div>
      </div>
      <div :key="'tbd' + toolTab" :style="st.ktBody">

        <scroller v-if="toolTab === 'alarm' && alarms.length" :style="st.ktScroll" :show-scrollbar="false">
          <div v-for="(a, ai) in alarms" :key="'a' + ai" :style="st.ktRow">
            <div :style="st.ktLeft">
              <text :style="a.on ? st.ktTime : st.ktTimeOff">{{ a.t }}</text>
              <text :style="st.ktSub">{{ a.on ? '已开启' : '已关闭' }}</text>
            </div>
            <div :style="btnPressStyle(st.ktTrash, 'tr' + ai)" @touchstart="pressDown('tr' + ai)" @touchend="pressUp()" @click="delAlarm(ai)">
              <image :style="st.ktTrashIco" :src="ICO.trash" resize="contain" />
            </div>
            <div :style="btnPressStyle(a.on ? st.swTrackOn : st.swTrackOff, 'sw' + ai)" @touchstart="pressDown('sw' + ai)" @touchend="pressUp()" @click="toggleAlarm(ai)">
              <div :style="a.on ? st.swKnobOn : st.swKnobOff"></div>
            </div>
          </div>
        </scroller>
        <div v-if="toolTab === 'alarm' && !alarms.length" :style="st.ktEmpty"><text :style="st.ktEmptyTxt">还没有闹钟  点右上角 ＋ 添加</text></div>

        <div v-if="toolTab === 'timer'" :style="st.ktBodyCol">
          <div :style="st.ktCols">
            <div :style="st.ktHalf">
              <text :style="st.ktCap">秒表</text>
              <text :style="st.ktBig">{{ swTxt }}</text>
              <div :style="st.ktBtnRow">
                <div :style="btnPressStyle(sw.run ? st.ktBtnAlt : st.ktBtn, 'swgo')" @touchstart="pressDown('swgo')" @touchend="pressUp()" @click="swToggle"><text :style="st.ktBtnTxt">{{ sw.run ? '暂停' : '开始' }}</text></div>
                <div :style="btnPressStyle(st.ktBtnAlt, 'swrs')" @touchstart="pressDown('swrs')" @touchend="pressUp()" @click="swReset"><text :style="st.ktBtnTxt">清零</text></div>
              </div>
            </div>
            <div :style="st.ktHalf">
              <text :style="st.ktCap">倒计时</text>
              <text :style="st.ktBig">{{ cdTxt }}</text>
              <div :style="st.ktBtnRow3">
                <div :style="btnPressStyle(cd.run ? st.ktBtnSmallAlt : st.ktBtnSmall, 'cdgo')" @touchstart="pressDown('cdgo')" @touchend="pressUp()" @click="cdToggle"><text :style="st.ktBtnSmallTxt">{{ cd.run ? '暂停' : '开始' }}</text></div>
                <div :style="btnPressStyle(st.ktBtnSmall, 'cdst')" @touchstart="pressDown('cdst')" @touchend="pressUp()" @click="cdSet"><text :style="st.ktBtnSmallTxt">设定</text></div>
                <div :style="btnPressStyle(st.ktBtnSmall, 'cdrs')" @touchstart="pressDown('cdrs')" @touchend="pressUp()" @click="cdReset"><text :style="st.ktBtnSmallTxt">清零</text></div>
              </div>
            </div>
          </div>
        </div>

        <scroller v-if="toolTab === 'world'" :style="st.ktScroll" :show-scrollbar="false">
          <div v-for="(row, ri) in worldRows2Up" :key="'wr' + ri" :style="st.ktWRow">
            <div v-for="(w, wi) in row" :key="'w' + w.city" :style="st.ktWCell">
              <div :style="st.ktWLeft">
                <text :style="st.ktWCity">{{ w.city }}</text>
                <text :style="st.ktWDay">{{ w.day }}</text>
              </div>
              <text :style="st.ktWTime">{{ w.txt }}</text>
            </div>
          </div>
        </scroller>

      </div>
    </div>

    <div v-if="ringOpen" :style="panelFade()">
      <div :style="st.setHead">
        <text :style="st.ktTitle">闹钟铃声</text>
        <div :style="btnPressStyle(st.setClose, 'rnclose')" @touchstart="pressDown('rnclose')" @touchend="pressUp()" @click="closeRingPanel">
          <image :style="st.setCloseIco" :src="ICO.x" resize="contain" />
        </div>
      </div>

      <scroller :style="st.ringScroll" :show-scrollbar="false">
        <div v-for="(r, ri) in ringAll" :key="'rg' + r.key" :style="st.ringRow">
          <text :style="st.ringName">{{ r.name }}</text>
          <div v-if="r.kind === 'm'" :style="st.ringTag"><text :style="st.ringTagTxt">本地</text></div>
          <div v-if="ringKey === r.key" :style="st.ringOn"><text :style="st.ringOnTxt">当前</text></div>
          <div :style="btnPressStyle(st.ringChip, 'pv' + r.key)" @touchstart="pressDown('pv' + r.key)" @touchend="pressUp()" @click="previewRing(r.key)"><text :style="st.chipTxt">{{ previewKey === r.key ? '停止' : '试听' }}</text></div>
          <div :style="btnPressStyle(st.ringChip, 'ap' + r.key)" @touchstart="pressDown('ap' + r.key)" @touchend="pressUp()" @click="applyRing(r.key)"><text :style="st.chipTxt">选用</text></div>
        </div>
      </scroller>
      <div :style="st.ringFoot">
        <text :style="st.ringCountTxt">内置 {{ RINGTONES.length }} 首 - 本地音乐 {{ localMusic.length }} 首</text>
        <div :style="btnPressStyle(st.ringRefresh, 'rnrf')" @touchstart="pressDown('rnrf')" @touchend="pressUp()" @click="scanMusic"><text :style="st.chipTxt">刷新本地音乐</text></div>
      </div>
    </div>

    <div v-if="weatherOpen" :style="panelFade()">
      <div :style="st.setHead">
        <text :style="st.ktTitle">天气</text>
        <div :style="btnPressStyle(st.setClose, 'wxclose')" @touchstart="pressDown('wxclose')" @touchend="pressUp()" @click="closeWeatherPanel">
          <image :style="st.setCloseIco" :src="ICO.x" resize="contain" />
        </div>
      </div>
      <div :style="st.wxBody">
        <div :style="btnPressStyle(st.wxCard, 'wxcard')" @touchstart="pressDown('wxcard')" @touchend="pressUp()" @click="manualWx">
          <image :style="st.wxCardIco" :src="wxIco" resize="contain" />
          <div :style="st.wxCardCopy">
            <text :style="st.wxCardCity">{{ wxArea }}</text>
            <text :style="st.wxCardMeta">{{ wxTemp }} {{ wxDesc }}  {{ wxStateText }}</text>
          </div>
        </div>
        <div :style="btnPressStyle(st.wxGo, 'wxgo')" @touchstart="pressDown('wxgo')" @touchend="pressUp()" @click="manualWx"><text :style="st.wxGoTxt">重新定位 - 更新天气</text></div>
        <text :style="st.wxHint">按网络 IP 自动定位所在城市并获取实时天气，全球城市均可识别，结果缓存 90 分钟</text>
      </div>
    </div>

    <div v-if="securityOpen" :style="panelFade()">
      <div :style="st.setHead">
        <text :style="st.ktTitle">密码与安全</text>
        <div :style="btnPressStyle(st.setClose, 'secclose')" @touchstart="pressDown('secclose')" @touchend="pressUp()" @click="closeSecurityPanel"><image :style="st.setCloseIco" :src="ICO.x" resize="contain" /></div>
      </div>
      <div :style="st.securityBody">
        <div :style="btnPressStyle(st.securityTile, 'sec1')" @touchstart="pressDown('sec1')" @touchend="pressUp()" @click="toggleLock">
          <image :style="st.securityIcon" :src="ICO.lock" resize="contain" />
          <text :style="st.securityLabel">{{ lockOn ? '密码锁已开启' : '开启密码锁' }}</text>
          <text :style="st.securityHint">{{ lockOn ? '验证后可关闭' : '设置 4 位数字密码' }}</text>
        </div>
        <div :style="btnPressStyle(st.securityTile, 'sec2')" @touchstart="pressDown('sec2')" @touchend="pressUp()" @click="beginPass">
          <image :style="st.securityIcon" :src="ICO.shield" resize="contain" />
          <text :style="st.securityLabel">修改密码</text>
          <text :style="st.securityHint">更新当前数字密码</text>
        </div>
        <div :style="btnPressStyle(st.securityTile, 'sec3')" @touchstart="pressDown('sec3')" @touchend="pressUp()" @click="cancelLock">
          <image :style="st.securityIcon" :src="ICO.info" resize="contain" />
          <text :style="st.securityLabel">取消密码锁</text>
          <text :style="st.securityHint">需要验证当前密码</text>
        </div>
      </div>
    </div>

    <div v-if="sponsorOpen" :style="panelFade()">
      <div :style="st.setHead">
        <text :style="st.ktTitle">支持开发</text>
        <div :style="btnPressStyle(st.setClose, 'spclose')" @touchstart="pressDown('spclose')" @touchend="pressUp()" @click="closeSponsorPanel"><image :style="st.setCloseIco" :src="ICO.x" resize="contain" /></div>
      </div>
      <div :style="st.sponsorBody">
        <image :style="st.sponsorQr" :src="sponsorQrSrc" resize="contain" />
        <text :style="st.sponsorText">开发不易，耗资巨大，感谢支持</text>
      </div>
    </div>

    <div v-if="alarmCardOn && !setOpen && !padOpen && !wallOpen && !toolOpen && !ringOpen && !securityOpen && !sponsorOpen && !weatherOpen && !wheelOpen" :style="alarmCardStyle()" @click="noop">
      <text :style="st.alarmBig">{{ alarmFiring.t }}</text>
      <text :style="st.alarmTip">闹钟</text>
      <div :style="btnPressStyle(st.alarmStopButton, 'astop')" @touchstart="pressDown('astop')" @touchend="pressUp()" @click="stopAlarm">
        <text :style="st.alarmStopText">停止闹钟</text>
      </div>
      <div :style="btnPressStyle(st.alarmSnoozeButton, 'asnz')" @touchstart="pressDown('asnz')" @touchend="pressUp()" @click="snoozeAlarm">
        <text :style="st.alarmSnoozeText">延迟 5 分钟</text>
      </div>
      <text :style="st.alarmAutoStop"> 1 分钟自动停止</text>
    </div>

    <div v-if="upcard" :style="upcardStyle()" @click="noop">
      <text :style="st.upcardTime">{{ upcard.t }}</text>
      <text :style="st.upcardTip">即将响铃</text>
      <div :style="btnPressStyle(st.upcardBtn, 'upb')" @touchstart="pressDown('upb')" @touchend="pressUp()" @click="closeUpcoming">
        <text :style="st.upcardBtnTxt">关闭</text>
      </div>
    </div>

    <video v-if="ringVidOn" ref="ringVid" :style="st.ringVid" />

    <div v-if="regCoverOn" :style="regCoverStyle()" @click="noop">
      <div v-if="regState === 'need' || regState === 'fail'" :style="st.regCenter">
        <image :style="st.regLogo" :src="ICO.lock" resize="contain" />
        <text :style="st.regTitle">{{ regState === 'fail' ? '激活没有完成' : '欢迎使用锁屏工具' }}</text>
        <text :style="st.regSub">{{ regState === 'fail' ? '刚才的注册被中断，点击下面按钮重试' : '首次启动需要先注册工具，点击下面按钮开始' }}</text>
        <div :style="btnPressStyle(st.regBtn, 'regb')" @touchstart="pressDown('regb')" @touchend="pressUp()" @click="startActivate">
          <text :style="st.regBtnTxt">{{ regState === 'fail' ? '重试激活' : '开始激活' }}</text>
        </div>
      </div>
      <div v-else-if="regState === 'boot'" :style="st.regDoing">
        <image :style="regSpinStyle()" :src="ICO.loader" resize="contain" />
        <text :style="st.regDoingTxt">正在启动…</text>
      </div>
      <div v-else-if="regState === 'doing'" :style="st.regDoing">
        <image :style="regSpinStyle()" :src="ICO.loader" resize="contain" />
        <text :style="st.regDoingTxt">正在注册工具，请勿关机…</text>
      </div>
    </div>
  </div>
</template>

<script>

const DEVICE = { name: 'X7 Pro', VW: 936, VH: 280, ANIM_MS: 200 }
const IS_S7 = DEVICE.name === 'S7 Pro'

    const GUARD_VER = IS_S7 ? '6.10.0' : '6.9.9'
const APPID_FALLBACK = '8006668956771111'
const VENDOR = '8080222437664451'
const WORKDIR = '/userdisk/Favorite/OS'
const CLI = '/usr/bin/miniapp_cli'
const PICS = '/userdisk/Pictures'          // 设备拍照目录（相册壁纸来源）
const CACHE = WORKDIR + '/wallcache'       // 照片缩放缓存（缩略图/整幅）

const ICO = {
  settings: require('./images/icons/settings-w.png'),
  x: require('./images/icons/x-w.png'),
  palette: require('./images/icons/palette-w.png'),
  sun: require('./images/icons/sun-w.png'),
  moon: require('./images/icons/moon-w.png'),
  cloud: require('./images/icons/cloud-w.png'),
  bolt: require('./images/icons/bolt-w.png'),
  bell: require('./images/icons/bell-w.png'),
  volume: require('./images/icons/volume-2-w.png'),
  shield: require('./images/icons/shield-w.png'),
  lock: require('./images/icons/lock-w.png'),
  refresh: require('./images/icons/refresh-w.png'),
  sparkle: require('./images/icons/sparkles-w.png'),
  info: require('./images/icons/info-circle-w.png'),
  chevronRight: require('./images/icons/chevron-right-w.png'),
  trash: require('./images/icons/trash-w.png'),
  plus: require('./images/icons/plus-w.png'),
  loader: require('./images/icons/loader-w.png')
}
const SPONSOR_QR = require('./images/qr.png')

const SETTINGS_ITEMS = [
  { key: 'wall', label: '壁纸', detail: '更换锁屏背景', icon: ICO.palette },
  { key: 'alarm', label: '闹钟与计时', detail: '闹钟  秒表', icon: ICO.bell },
  { key: 'ring', label: '铃声', detail: '选择闹钟铃声', icon: ICO.volume },
  { key: 'weather', label: '天气', detail: '自动定位  全球城市', icon: ICO.refresh },
  { key: 'security', label: '密码与安全', detail: '密码锁设置', icon: ICO.shield },
  { key: 'sponsor', label: '支持开发', detail: '赞助与支持', icon: ICO.sparkle }
]

const WALLS = [
  { key: 'b0', name: '默认星空', src: require('./images/wall.png') },
  { key: 'b1', name: '山湖晨光', src: require('./images/wallpapers/w01.jpg') },
  { key: 'b3', name: '冰海雪峰', src: require('./images/wallpapers/w03.jpg') },
  { key: 'b4', name: '星河海岸', src: require('./images/wallpapers/w04.jpg') },
  { key: 'b5', name: '暮色海湾', src: require('./images/wallpapers/w05.jpg') },
  { key: 'b6', name: '紫夜海崖', src: require('./images/wallpapers/w06.jpg') },
  { key: 'b7', name: '落日海平线', src: require('./images/wallpapers/w07.jpg') },
  { key: 'b8', name: '金色湖山', src: require('./images/wallpapers/w08.jpg') },
  { key: 'b9', name: '橙霞峡谷', src: require('./images/wallpapers/w09.jpg') },
  { key: 'b10', name: '松林岩峰', src: require('./images/wallpapers/w10.jpg') },
  { key: 'b11', name: '暮光城市', src: require('./images/wallpapers/w11.jpg') },
  { key: 'b12', name: '林间银河', src: require('./images/wallpapers/w12.jpg') },
  { key: 'b14', name: '秋林溪谷', src: require('./images/wallpapers/w14.jpg') },
  { key: 'b15', name: '秋色山谷', src: require('./images/wallpapers/w15.jpg') },
  { key: 'b16', name: '极光夜空', src: require('./images/wallpapers/w16.jpg') },
  { key: 'b17', name: '流彩抽象', src: require('./images/wallpapers/w17.jpg') },
  { key: 'b18', name: '雪山极光', src: require('./images/wallpapers/w18.jpg') },
  { key: 'b19', name: '樱花晴空', src: require('./images/wallpapers/w19.jpg') },
  { key: 'b20', name: '夜城灯火', src: require('./images/wallpapers/w20.jpg') },
  { key: 'b21', name: '暮色沙丘', src: require('./images/wallpapers/w21.jpg') },
  { key: 'b22', name: '微距花语', src: require('./images/wallpapers/w22.jpg') },
  { key: 'b23', name: '晨雾松林', src: require('./images/wallpapers/w23.jpg') },
  { key: 'b24', name: '雪山映湖', src: require('./images/wallpapers/w24.jpg') },
  { key: 'b25', name: '山巅银河', src: require('./images/wallpapers/w25.jpg') },
  { key: 'b26', name: '深空星云', src: require('./images/wallpapers/w26.jpg') },
  { key: 'b27', name: '海岸晨光', src: require('./images/wallpapers/w27.jpg') },
  { key: 'b28', name: '雪峰冰川', src: require('./images/wallpapers/w28.jpg') },
  { key: 'b29', name: '林间飞瀑', src: require('./images/wallpapers/w29.jpg') },
  { key: 'b30', name: '乡野湖光', src: require('./images/wallpapers/w30.jpg') }
]

const RINGTONES = [
  { key: 'r1', name: '马林巴', src: require('./sounds/marimba.jpg') },
  { key: 'r2', name: '雷达', src: require('./sounds/radar.jpg') },
  { key: 'r3', name: '和弦', src: require('./sounds/chord.jpg') },
  { key: 'r4', name: '数字', src: require('./sounds/digital.jpg') },
  { key: 'r5', name: '门铃', src: require('./sounds/doorbell.jpg') },
  { key: 'r6', name: '日出', src: require('./sounds/sunrise.jpg') },
  { key: 'r7', name: '竖笛', src: require('./sounds/panflute.jpg') },
  { key: 'r8', name: '风铃', src: require('./sounds/chimes.jpg') },
  { key: 'r9', name: '苹果·开场', src: require('./sounds/apple_opening.jpg') },
  { key: 'r10', name: '苹果·流光', src: require('./sounds/apple_reflection.jpg') },
  { key: 'r11', name: '像素·钛', src: require('./sounds/pixel_titanium.jpg') },
  { key: 'r12', name: '像素·禅', src: require('./sounds/pixel_zen.jpg') },
  { key: 'r13', name: '像素·大冒险', src: require('./sounds/pixel_bigadventure.jpg') },
  { key: 'r14', name: '像素·新冒险', src: require('./sounds/pixel_newadventure.jpg') },
  { key: 'r15', name: 'LG·经典', src: require('./sounds/lg_2012.jpg') },
  { key: 'r16', name: 'LG·2014', src: require('./sounds/lg_2014.jpg') },
  { key: 'r17', name: 'LG·蓝宝石', src: require('./sounds/lg_sapphire.jpg') },
  { key: 'r18', name: 'OPPO·欢愉', src: require('./sounds/oppo_enjoy.jpg') },
  { key: 'r19', name: 'OPPO·未来', src: require('./sounds/oppo_future.jpg') },
  { key: 'r20', name: 'OPPO·纯净', src: require('./sounds/oppo_pure.jpg') },
  { key: 'r21', name: 'OPPO·平静', src: require('./sounds/oppo_calm.jpg') },
  { key: 'r22', name: '三星·2006', src: require('./sounds/sam_2006.jpg') },
  { key: 'r23', name: '三星·笛声', src: require('./sounds/sam_flute.jpg') },
  { key: 'r24', name: '三星·地平线11', src: require('./sounds/sam_oth11.jpg') },
  { key: 'r25', name: '三星·地平线15', src: require('./sounds/sam_oth15.jpg') },
  { key: 'r26', name: '三星·地平线19', src: require('./sounds/sam_oth19.jpg') },
  { key: 'r27', name: '三星·地平线20', src: require('./sounds/sam_oth20.jpg') },
  { key: 'r28', name: '索尼·2013', src: require('./sounds/sony_2013.jpg') },
  { key: 'r29', name: '索尼·2016', src: require('./sounds/sony_2016.jpg') },
  { key: 'r30', name: 'vivo·木琴', src: require('./sounds/vivo_xylo.jpg') },
  { key: 'r31', name: 'vivo·蓝流星', src: require('./sounds/vivo_meteor.jpg') },
  { key: 'r32', name: '小米·2013', src: require('./sounds/mi_2013.jpg') },
  { key: 'r33', name: '小米·2016', src: require('./sounds/mi_2016.jpg') },
  { key: 'r34', name: '小米·木琴', src: require('./sounds/mi_xylo.jpg') },
  { key: 'r35', name: '小米·电子', src: require('./sounds/mi_electronic.jpg') },
  { key: 'r36', name: 'POCO·2018', src: require('./sounds/poco.jpg') }
]
const MUSIC_DIR = '/userdisk/Favorite/Music'   // 用户本地音乐（闹铃可选来源）
const WX_DESC = {
  0: '晴', 1: '大部晴朗', 2: '多云', 3: '阴',
  45: '雾', 48: '雾凇',
  51: '毛毛雨', 53: '细雨', 55: '浓毛毛雨', 56: '冻毛毛雨', 57: '浓冻毛毛雨',
  61: '小雨', 63: '中雨', 65: '大雨', 66: '冻雨', 67: '强冻雨',
  71: '小雪', 73: '中雪', 75: '大雪', 77: '雪粒',
  80: '阵雨', 81: '强阵雨', 82: '暴雨', 85: '阵雪', 86: '强阵雪',
  95: '雷阵雨', 96: '雷雨伴冰雹', 99: '强雷雨冰雹'
}

const WWO_DESC = {
  113: '晴', 116: '局部多云', 119: '多云', 122: '阴', 143: '薄雾', 146: '雾',
  149: '零星冻毛毛雨', 153: '轻毛毛雨', 156: '冻毛毛雨', 159: '浓毛毛雨',
  161: '零星小雨', 163: '小雨', 165: '中雨', 167: '中雨', 169: '大雨', 171: '大雨',
  173: '小冻雨', 175: '冻雨', 177: '小雨夹雪', 179: '雨夹雪', 182: '零星阵雪', 183: '阵雪',
  185: '零星冻毛毛雨', 200: '雷阵雨', 202: '局部雷阵雨', 210: '强雷', 212: '雷暴',
  215: '冰雹', 217: '大冰雹', 221: '阵雨', 224: '冻阵雨', 227: '阵雪', 230: '吹雪',
  232: '阵雪', 233: '暴风雪', 235: '阵雪', 248: '雾', 260: '冻雾', 263: '零星毛毛雨',
  266: '小毛毛雨', 281: '冻毛毛雨', 284: '强冻毛毛雨', 293: '零星小雨', 296: '小雨',
  299: '局部中雨', 302: '中雨', 305: '局部大雨', 308: '大雨', 311: '小冻雨', 314: '冻雨',
  317: '小冰雹', 320: '中冰雹', 323: '零星小雪', 326: '小雪', 329: '局部中雪', 332: '中雪',
  335: '局部大雪', 338: '大雪', 350: '冰粒', 353: '小阵雨', 356: '中阵雨', 359: '暴雨',
  362: '小冻雨', 365: '冻雨', 368: '小阵雪', 371: '大阵雪', 374: '零星冻毛毛雨',
  377: '冻毛毛雨', 386: '雷阵雨', 389: '雷阵雨', 392: '零星雷雪', 395: '中到大雪'
}

const METNO_DESC = {
  clearsky: '晴', fair: '晴朗', partlycloudy: '多云', cloudy: '阴',
  rain: '小雨', lightrain: '小雨', heavyrain: '大雨', rainshowers: '阵雨',
  lightrainshowers: '阵雨', heavyrainshowers: '暴雨', rainshowersandthunder: '雷阵雨',
  heavyrainandthunder: '强雷雨', lightrainshowersandthunder: '雷阵雨',
  sleet: '雨夹雪', lightsleet: '小雨夹雪', heavysleet: '大雪夹雪',
  sleetshowers: '雨夹雪', lightsleetshowers: '雨夹雪', heavysleetshowers: '大雪夹雪',
  snow: '雪', lightsnow: '小雪', heavysnow: '大雪', snowshowers: '阵雪',
  lightsnowshowers: '小阵雪', heavysnowshowers: '大雪', fog: '雾',
  drizzle: '毛毛雨', lightdrizzle: '毛毛雨', heavydrizzle: '浓毛毛雨',
  sleetandthunder: '雷雨夹雪', snowandthunder: '雷雪', lightssnowshowersandthunder: '雷阵雪',
  snowshowersandthunder: '雷阵雪', rainandthunder: '雷雨', lightsnowandthunder: '雷小雪'
}

const TYPE_ICON = [
  ['雷', 'bolt'], ['冰雹', 'bolt'],
  ['晴', 'sun'], ['霾', 'cloud'], ['雾', 'cloud'],
  ['云', 'cloud'], ['阴', 'cloud'], ['雨夹雪', 'cloud'], ['雨', 'cloud'],
  ['雪', 'cloud'], ['沙', 'cloud'], ['尘', 'cloud']
]

const WEEK = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']
const WORLD_TZ = [
  ['北京', 8, 0], ['香港', 8, 0], ['东京', 9, 0], ['首尔', 9, 0],
  ['新加坡', 8, 0], ['悉尼', 10, 'au'], ['奥克兰', 12, 'au'], ['新德里', 5.5, 0],
  ['迪拜', 4, 0], ['莫斯科', 3, 0], ['伊斯坦布尔', 3, 0], ['开罗', 2, 0],
  ['内罗毕', 3, 0], ['巴黎', 1, 'eu'], ['柏林', 1, 'eu'], ['罗马', 1, 'eu'],
  ['伦敦', 0, 'eu'], ['里斯本', 0, 'eu'], ['纽约', -5, 'us'], ['多伦多', -5, 'us'],
  ['芝加哥', -6, 'us'], ['墨西哥城', -6, 0], ['丹佛', -7, 'us'], ['洛杉矶', -8, 'us'],
  ['安克雷奇', -9, 'us'], ['檀香山', -10, 0], ['里约热内卢', -3, 0], ['布宜诺斯艾利斯', -3, 0]
]
const FREE_IP_WX_SRC = 'free-ip-geolocation-v1'
const WX_CACHE_TTL = 90 * 60 * 1000 // 天气与 IP 定位结果本地缓存 90 分钟
const WX_GAP = 15 * 60 * 1000      // 仅每 15 分钟检查一次缓存是否到期
const WX_STALE = WX_CACHE_TTL      // 回到前台后只有缓存过期才重新请求
const MEM_FLOOR = 150              // MemAvailable 低于该值(MB)时清理页缓存
const MEM_DROP_GAP = 5 * 60 * 1000 // 两次清理最小间隔

const WH_RH = 30
const WH_U = DEVICE.VH / 280
const WH_RH_S = Math.round(WH_RH * WH_U)
const WH_MAX = { h: 23, m: 59, cm: 99, cs: 59 }

function pad2(n) {
  return n < 10 ? '0' + n : '' + n
}

function num(v) {
  const n = parseFloat(v)
  return isFinite(n) ? n : NaN
}

function unwrapHttp(resp) {
  let o = resp
  for (let i = 0; i < 4 && o !== null && o !== undefined; i++) {
    if (typeof o === 'string') {
      try { o = JSON.parse(o) } catch (e) { break }
    } else if (o.status !== undefined && o.info !== undefined && typeof o.result !== 'undefined') {
      break // 保留业务接口自带的 status/info/result 结构，不继续拆包
    } else if (typeof o.result !== 'undefined' && (typeof o.result === 'string' || typeof o.result === 'object')) {
      o = o.result
    } else if (o.statusCode !== undefined && typeof o.data !== 'undefined') {
      o = o.data
    } else if (typeof o.data === 'string' || (o.data && typeof o.data === 'object' && (o.data.current_weather || o.data.latitude !== undefined))) {
      o = o.data
    } else {
      break
    }
    if (typeof o === 'string') { try { o = JSON.parse(o) } catch (e2) { break } }
  }
  if (typeof o === 'string') { try { o = JSON.parse(o) } catch (e3) { return null } }
  return o && typeof o === 'object' ? o : null
}

function S() {
  const U = DEVICE.VH / 280
  const px = (n) => Math.round(n * U) + 'px'
  const cellW = Math.floor((DEVICE.VW * 0.94 - 24 - 24) / 4)
  const cellH = Math.round(cellW * DEVICE.VH / DEVICE.VW)
  return {
    lock: { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%', display: 'flex', flexDirection: 'column', overflow: 'hidden', backgroundColor: '#0A0E1C' },
    wall: { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%' },
    userDim: { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%', backgroundColor: 'rgba(0,0,0,0.25)' },

    tapLayer: { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%' },

    // 时钟区：左上
    clockWrap: { position: 'absolute', left: '4.5%', top: '12%', width: '52%' },
    timeRow: { flexDirection: 'row', alignItems: 'flex-end', height: px(70) },
    timeTxt: { fontSize: '56px', fontWeight: '300', lineHeight: px(70), height: px(70), color: '#FFFFFF' },
    timeSep: { fontSize: '56px', fontWeight: '300', lineHeight: px(70), height: px(70), color: '#FFFFFF', marginLeft: '4px', marginRight: '4px' },
    dateRow: { flexDirection: 'row', alignItems: 'center', height: px(26), marginTop: px(12) },
    rule: { width: '26px', height: '1px', backgroundColor: 'rgba(255,255,255,0.38)', marginRight: '10px' },
    dateTxt: { fontSize: '20px', lineHeight: px(26), height: px(26), letterSpacing: '2px', color: 'rgba(255,255,255,0.66)' },

    wxRow1: { flexDirection: 'row', alignItems: 'flex-end', height: px(38), marginTop: px(6) },
    wxIco: { width: px(28), height: px(28), marginBottom: px(4), marginRight: px(10), opacity: '0.9' },
    wxTemp: { fontSize: '34px', fontWeight: '300', lineHeight: '40px', height: '40px', color: '#FFFFFF' },
    wxDesc: { fontSize: '24px', lineHeight: px(30), height: px(30), marginBottom: px(2), marginLeft: px(10), color: 'rgba(255,255,255,0.92)', lines: '1', textOverflow: 'ellipsis' },
    wxLine2: { fontSize: '20px', lineHeight: px(26), height: px(52), marginTop: px(4), color: 'rgba(255,255,255,0.58)', lines: '2' },
    wxCacheTag: { fontSize: '20px', lineHeight: px(22), height: px(22), marginTop: px(1), color: 'rgba(255,255,255,0.42)', lines: '1', textOverflow: 'ellipsis' },

    gear: { position: 'absolute', right: '12px', top: '10px', width: '44px', height: '44px', borderRadius: '22px', backgroundColor: 'rgba(255,255,255,0.06)', alignItems: 'center', justifyContent: 'center', opacity: '0.85' },
    gearIco: { width: '22px', height: '22px' },

    hint: { position: 'absolute', left: '0', bottom: px(12), width: '100%', flexDirection: 'row', alignItems: 'center', justifyContent: 'center' },
    hintDot: { width: '5px', height: '5px', borderRadius: '5px', backgroundColor: '#FFFFFF', marginRight: '7px' },
    hintTxt: { fontSize: '20px', lineHeight: px(24), height: px(24), letterSpacing: '2px', color: 'rgba(255,255,255,0.42)' },

    pad: { position: 'absolute', left: '27%', width: '46%', top: '2%', height: '96%', backgroundColor: 'rgba(22,29,47,0.97)', borderRadius: px(20), border: '1px solid rgba(255,255,255,0.20)', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', paddingLeft: px(10), paddingRight: px(10), paddingTop: px(8), paddingBottom: px(8) },
    padBlank: { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%', backgroundColor: 'rgba(0,0,0,0.001)' },
    padTopRow: { width: '100%', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', height: px(44), marginBottom: px(0) },
    padMsg: { width: '100%', fontSize: '22px', lineHeight: px(26), height: px(26), color: 'rgba(255,255,255,0.8)', textAlign: 'center', lines: '1', textOverflow: 'ellipsis' },
    padDots: { width: '100%', height: px(14), flexDirection: 'row', alignItems: 'center', justifyContent: 'center' },
    padDot: { width: px(10), height: px(10), borderRadius: px(10), marginLeft: px(7), marginRight: px(7), border: '1px solid rgba(255,255,255,0.55)' },
    padRow: { width: '100%', height: px(52), flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
    padKey: { width: '30%', height: px(45), borderRadius: px(14), backgroundColor: 'rgba(255,255,255,0.10)', border: '1px solid rgba(255,255,255,0.14)', alignItems: 'center', justifyContent: 'center' },
    padKeyOn: { width: '30%', height: px(45), borderRadius: px(14), backgroundColor: 'rgba(255,255,255,0.26)', border: '1px solid rgba(255,255,255,0.36)', alignItems: 'center', justifyContent: 'center' },
    padKeyTxt: { fontSize: '28px', lineHeight: px(34), height: px(34), color: '#FFFFFF' },

    ktHead: { width: '100%', height: px(44), flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
    ktHeadBtns: { flexDirection: 'row', alignItems: 'center' },
    ktTitle: { fontSize: '24px', lineHeight: px(32), height: px(32), letterSpacing: '2px', color: '#FFFFFF' },
    ktClose: { width: px(44), height: px(44), borderRadius: px(22), backgroundColor: 'rgba(255,255,255,0.10)', border: '1px solid rgba(255,255,255,0.14)', alignItems: 'center', justifyContent: 'center', marginLeft: px(6) },
    ktCloseIco: { width: px(18), height: px(18) },
    ktTabs: { width: '100%', height: px(40), flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
    ktTabOn: { width: '32%', height: px(38), borderRadius: px(12), backgroundColor: 'rgba(86,148,242,0.95)', alignItems: 'center', justifyContent: 'center' },
    ktTabOff: { width: '32%', height: px(38), borderRadius: px(12), backgroundColor: 'rgba(255,255,255,0.08)', alignItems: 'center', justifyContent: 'center' },
    ktTabTxtOn: { fontSize: '22px', lineHeight: px(28), height: px(28), fontWeight: '500', color: '#FFFFFF' },
    ktTabTxtOff: { fontSize: '22px', lineHeight: px(28), height: px(28), fontWeight: '400', color: 'rgba(255,255,255,0.62)' },
    ktBody: { width: '100%', height: px(152), flexDirection: 'column' },
    ktBodyCol: { width: '100%', height: px(152), flexDirection: 'column' },
    ktScroll: { width: '100%', height: px(152) },
    ktRow: { width: '100%', height: px(54), flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', backgroundColor: 'rgba(255,255,255,0.07)', borderRadius: px(14), border: '1px solid rgba(255,255,255,0.09)', marginBottom: px(2), paddingLeft: px(16), paddingRight: px(12) },
    ktLeft: { flex: '1', flexDirection: 'column', justifyContent: 'center' },
    ktTime: { fontSize: '29px', fontWeight: '300', lineHeight: px(32), height: px(32), letterSpacing: '1px', color: '#FFFFFF' },
    ktTimeOff: { fontSize: '29px', fontWeight: '300', lineHeight: px(32), height: px(32), letterSpacing: '1px', color: 'rgba(255,255,255,0.34)' },
    ktSub: { fontSize: '20px', lineHeight: px(22), height: px(22), marginTop: px(0), color: 'rgba(255,255,255,0.45)' },
    ktTrash: { width: px(40), height: px(40), borderRadius: px(20), alignItems: 'center', justifyContent: 'center', marginRight: px(8) },
    ktTrashIco: { width: px(20), height: px(20), opacity: '0.45' },
    swTrackOn: { width: px(62), height: px(30), borderRadius: px(15), backgroundColor: 'rgba(90,160,255,0.92)' },
    swTrackOff: { width: px(62), height: px(30), borderRadius: px(15), backgroundColor: 'rgba(255,255,255,0.16)' },
    swKnobOn: { position: 'absolute', top: px(3), left: px(35), width: px(24), height: px(24), borderRadius: px(12), backgroundColor: '#FFFFFF', transition: 'left 160ms ease' },
    swKnobOff: { position: 'absolute', top: px(3), left: px(3), width: px(24), height: px(24), borderRadius: px(12), backgroundColor: 'rgba(255,255,255,0.82)', transition: 'left 160ms ease' },
    ktEmpty: { width: '100%', height: px(152), alignItems: 'center', justifyContent: 'center' },
    ktEmptyTxt: { fontSize: '21px', lineHeight: px(28), height: px(28), color: 'rgba(255,255,255,0.5)' },
    ktCols: { width: '100%', height: px(152), flexDirection: 'row', justifyContent: 'space-between' },
    ktHalf: { width: '49%', height: px(152), borderRadius: px(14), backgroundColor: 'rgba(255,255,255,0.07)', border: '1px solid rgba(255,255,255,0.09)', flexDirection: 'column', alignItems: 'center', justifyContent: 'space-between', paddingTop: px(12), paddingBottom: px(12) },
    ktCap: { fontSize: '20px', lineHeight: px(24), height: px(24), letterSpacing: '1px', color: 'rgba(255,255,255,0.55)' },
    ktBig: { fontSize: '46px', fontWeight: '200', lineHeight: px(54), height: px(54), color: '#FFFFFF' },
    ktBtnRow: { width: '92%', height: px(46), flexDirection: 'row', justifyContent: 'space-between' },
    ktBtnRow3: { width: '94%', height: px(46), flexDirection: 'row', justifyContent: 'space-between' },
    ktBtn: { width: '48%', height: px(46), borderRadius: px(23), backgroundColor: 'rgba(90,160,255,0.92)', alignItems: 'center', justifyContent: 'center' },
    ktBtnAlt: { width: '48%', height: px(46), borderRadius: px(23), backgroundColor: 'rgba(255,255,255,0.12)', alignItems: 'center', justifyContent: 'center' },
    ktBtnTxt: { fontSize: '21px', lineHeight: px(28), height: px(28), color: '#FFFFFF' },
    ktBtnSmall: { width: '32%', height: px(46), borderRadius: px(23), backgroundColor: 'rgba(255,255,255,0.12)', alignItems: 'center', justifyContent: 'center' },
    ktBtnSmallAlt: { width: '32%', height: px(46), borderRadius: px(23), backgroundColor: 'rgba(90,160,255,0.92)', alignItems: 'center', justifyContent: 'center' },
    ktBtnSmallTxt: { fontSize: '20px', lineHeight: px(26), height: px(26), color: '#FFFFFF' },
    ktWRow: { width: '100%', height: px(54), flexDirection: 'row', justifyContent: 'space-between', marginBottom: px(4) },
    ktWCell: { width: '49%', height: px(50), borderRadius: px(12), backgroundColor: 'rgba(255,255,255,0.06)', flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingLeft: px(12), paddingRight: px(12) },
    ktWLeft: { flexDirection: 'column', justifyContent: 'center' },
    ktWCity: { fontSize: '22px', lineHeight: px(26), height: px(26), color: 'rgba(255,255,255,0.86)' },
    ktWDay: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.42)' },
    ktWTime: { fontSize: '30px', fontWeight: '200', lineHeight: px(34), height: px(34), color: '#FFFFFF' },

    whArea: { width: '100%', height: px(150), flexDirection: 'row', justifyContent: 'center', alignItems: 'center', marginTop: px(0) },
    whCol: { width: '26%', height: px(150), marginLeft: '3%', marginRight: '3%', backgroundColor: 'rgba(255,255,255,0.05)', borderRadius: px(14), overflow: 'hidden', flexDirection: 'column' },
    whBand: { position: 'absolute', left: '0', top: px(57), width: '100%', height: px(36), backgroundColor: 'rgba(90,160,255,0.16)', borderTop: '1px solid rgba(90,160,255,0.45)', borderBottom: '1px solid rgba(90,160,255,0.45)' },
    whColon: { position: 'absolute', left: '50%', marginLeft: '-11px', top: '0', width: '22px', height: px(150), lineHeight: px(150), fontSize: '40px', fontWeight: '200', color: 'rgba(255,255,255,0.9)', textAlign: 'center' },
    whScroll: { width: '100%', height: px(150) },
    whRowBox: { width: '100%', height: WH_RH_S + 'px', alignItems: 'center', justifyContent: 'center' },
    whSp: { width: '100%', height: WH_RH_S + 'px' },
    whSp2: { width: '100%', height: (WH_RH_S * 2) + 'px' },
    whFoot: { width: '100%', height: px(40), flexDirection: 'row', alignItems: 'center', justifyContent: 'center', marginTop: px(4) },
    whCancel: { width: '26%', height: px(40), borderRadius: px(20), backgroundColor: 'rgba(255,255,255,0.12)', border: '1px solid rgba(255,255,255,0.16)', alignItems: 'center', justifyContent: 'center', marginRight: px(12) },
    whOk: { width: '42%', height: px(40), borderRadius: px(20), backgroundImage: 'linear-gradient(to bottom, rgba(110,170,255,0.95), rgba(72,136,246,0.92))', alignItems: 'center', justifyContent: 'center', marginLeft: px(12) },
    whBtnTxt: { fontSize: '22px', lineHeight: px(28), height: px(28), color: '#FFFFFF', fontWeight: '500' },
    whBtnTxtDim: { fontSize: '22px', lineHeight: px(28), height: px(28), color: 'rgba(255,255,255,0.82)' },

    panelBlank: { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%', backgroundColor: 'rgba(0,0,0,0.45)' },
    panel: { position: 'absolute', left: '3%', width: '94%', top: '3%', height: '94%', backgroundColor: 'rgba(23,31,50,0.97)', borderRadius: px(16), border: '1px solid rgba(255,255,255,0.18)', flexDirection: 'column', padding: px(12) },
    setHead: { width: '100%', flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginBottom: px(6), height: px(36) },
    setClose: { width: px(36), height: px(36), borderRadius: px(18), backgroundColor: 'rgba(255,255,255,0.08)', alignItems: 'center', justifyContent: 'center' },
    setCloseIco: { width: px(18), height: px(18) },
    settingsGrid: { width: '100%', height: px(190), flexDirection: 'column' },
    settingRow: { flexDirection: 'row', height: px(92), justifyContent: 'space-between', marginBottom: px(6) },
    settingTile: { width: '32.3%', height: px(92), flexDirection: 'row', alignItems: 'center', backgroundColor: 'rgba(255,255,255,0.075)', borderRadius: px(13), border: '1px solid rgba(255,255,255,0.08)', paddingLeft: px(13), paddingRight: px(10) },
    settingIcon: { width: px(30), height: px(30), marginRight: px(12), opacity: '0.92' },
    settingCopy: { flex: '1', flexDirection: 'column', justifyContent: 'center' },
    settingLabel: { fontSize: '22px', lineHeight: px(28), height: px(28), color: '#FFFFFF' },
    settingDetail: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.48)' },
    settingArrow: { width: px(16), height: px(16), marginLeft: px(4), opacity: '0.35' },
    securityBody: { width: '100%', height: px(190), flexDirection: 'row', alignItems: 'center', justifyContent: 'space-around' },
    securityTile: { width: '31%', height: px(116), borderRadius: px(14), backgroundColor: 'rgba(255,255,255,0.075)', alignItems: 'center', justifyContent: 'center', paddingLeft: px(8), paddingRight: px(8) },
    securityIcon: { width: px(30), height: px(30), marginBottom: px(7) },
    securityLabel: { fontSize: '22px', lineHeight: px(28), height: px(28), color: '#FFFFFF' },
    securityHint: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.5)' },
    sponsorBody: { width: '100%', height: px(190), alignItems: 'center', justifyContent: 'center', flexDirection: 'column' },
    sponsorQr: { width: px(142), height: px(142), marginBottom: px(5), borderRadius: px(10) },
    sponsorText: { fontSize: '24px', lineHeight: px(30), height: px(30), color: '#FFFFFF', letterSpacing: '1px' },

    wallScroll: { width: '100%', height: px(152) },
    wallRow: { flexDirection: 'row', height: (cellH + 8) + 'px' },
    cell: { position: 'relative', width: cellW + 'px', height: cellH + 'px', borderRadius: '8px', marginRight: '8px', marginBottom: '8px', backgroundColor: 'rgba(255,255,255,0.10)', overflow: 'hidden' },
    cellImg: { position: 'absolute', left: '0', top: '0', width: cellW + 'px', height: cellH + 'px' },
    cellOn: { position: 'absolute', left: '0', top: '0', width: cellW + 'px', height: cellH + 'px', borderRadius: '8px', border: '2px solid rgba(255,255,255,0.95)' },
    wallCaption: { width: '100%', height: px(28), flexDirection: 'row', alignItems: 'center', justifyContent: 'center', marginTop: px(4) },
    wallCapTxt: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.45)' },

    chipTxt: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.92)' },

    ringScroll: { width: '100%', height: px(152) },
    ringRow: { width: '100%', flexDirection: 'row', alignItems: 'center', height: px(44), backgroundColor: 'rgba(255,255,255,0.07)', borderRadius: px(12), marginBottom: px(3), paddingLeft: px(14), paddingRight: px(10) },
    ringName: { flex: '1', fontSize: '21px', lineHeight: px(28), height: px(28), color: 'rgba(255,255,255,0.92)', lines: '1', textOverflow: 'ellipsis' },
    ringTag: { height: px(26), borderRadius: px(13), backgroundColor: 'rgba(255,255,255,0.10)', alignItems: 'center', justifyContent: 'center', paddingLeft: px(10), paddingRight: px(10), marginLeft: px(6) },
    ringTagTxt: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.55)' },
    ringOn: { height: px(30), borderRadius: px(15), backgroundColor: 'rgba(90,160,255,0.30)', alignItems: 'center', justifyContent: 'center', paddingLeft: px(10), paddingRight: px(10), marginLeft: px(6) },
    ringOnTxt: { fontSize: '20px', lineHeight: px(26), height: px(26), color: 'rgba(255,255,255,0.86)' },
    ringChip: { height: px(36), borderRadius: px(18), backgroundColor: 'rgba(255,255,255,0.12)', alignItems: 'center', justifyContent: 'center', paddingLeft: px(14), paddingRight: px(14), marginLeft: px(8) },
    ringFoot: { width: '100%', height: px(40), flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginTop: px(2) },
    ringCountTxt: { flex: '1', fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.45)', lines: '1' },
    ringRefresh: { height: px(40), borderRadius: px(20), backgroundColor: 'rgba(255,255,255,0.10)', border: '1px solid rgba(255,255,255,0.12)', alignItems: 'center', justifyContent: 'center', paddingLeft: px(14), paddingRight: px(14) },

    wxBody: { width: '100%', height: px(190), flexDirection: 'column', paddingTop: px(2) },
    wxCard: { width: '100%', height: px(84), flexDirection: 'row', alignItems: 'center', backgroundColor: 'rgba(255,255,255,0.07)', borderRadius: px(14), border: '1px solid rgba(255,255,255,0.09)', paddingLeft: px(14), paddingRight: px(12) },
    wxCardIco: { width: px(34), height: px(34), marginRight: px(14) },
    wxCardCopy: { flex: '1', flexDirection: 'column', justifyContent: 'center' },
    wxCardCity: { fontSize: '23px', lineHeight: px(30), height: px(30), color: '#FFFFFF', lines: '1', textOverflow: 'ellipsis' },
    wxCardMeta: { fontSize: '20px', lineHeight: px(26), height: px(26), marginTop: px(2), color: 'rgba(255,255,255,0.55)', lines: '1', textOverflow: 'ellipsis' },
    wxGo: { width: '100%', height: px(48), borderRadius: px(14), backgroundImage: 'linear-gradient(to bottom, rgba(110,170,255,0.95), rgba(72,136,246,0.92))', alignItems: 'center', justifyContent: 'center', marginTop: px(12) },
    wxGoTxt: { fontSize: '22px', lineHeight: px(28), height: px(28), color: '#FFFFFF', fontWeight: '500' },
    wxHint: { width: '100%', fontSize: '20px', lineHeight: px(26), height: px(26), marginTop: px(8), color: 'rgba(255,255,255,0.45)', lines: '1', textOverflow: 'ellipsis' },

    alarmCard: { position: 'absolute', right: '2.5%', top: '5%', width: '33%', height: '90%', backgroundColor: 'rgba(28,37,60,0.96)', borderRadius: px(18), border: '1px solid rgba(255,255,255,0.24)', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', paddingTop: px(8), paddingBottom: px(8), paddingLeft: px(10), paddingRight: px(10) },
    alarmBig: { fontSize: '38px', fontWeight: '200', lineHeight: px(44), height: px(44), color: '#FFFFFF', letterSpacing: '2px' },
    alarmTip: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.72)', marginTop: px(2), marginBottom: px(10) },
    alarmStopButton: { width: '92%', height: px(54), borderRadius: px(16), backgroundColor: '#D94F50', border: '1px solid rgba(255,255,255,0.22)', alignItems: 'center', justifyContent: 'center', marginBottom: px(8) },
    alarmStopText: { fontSize: '24px', lineHeight: px(32), height: px(32), color: '#FFFFFF', fontWeight: '600', lines: '1' },
    alarmSnoozeButton: { width: '92%', height: px(50), borderRadius: px(16), backgroundColor: 'rgba(255,255,255,0.12)', border: '1px solid rgba(255,255,255,0.16)', alignItems: 'center', justifyContent: 'center', marginBottom: px(8) },
    alarmSnoozeText: { fontSize: '20px', lineHeight: px(28), height: px(28), color: '#FFFFFF', lines: '1' },
    alarmAutoStop: { fontSize: '20px', lineHeight: px(24), height: px(24), color: 'rgba(255,255,255,0.48)', lines: '1' },
    upcard: { position: 'absolute', right: '2.5%', top: '33%', width: '33%', height: '30%', backgroundColor: 'rgba(255,255,255,0.13)', borderRadius: px(18), border: '1.5px solid rgba(255,255,255,0.35)', flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingLeft: px(14), paddingRight: px(10) },
    upcardTime: { fontSize: '28px', fontWeight: '300', lineHeight: px(34), height: px(34), color: '#FFFFFF', letterSpacing: '1px', lines: '1' },
    upcardTip: { fontSize: '20px', lineHeight: px(26), height: px(26), color: 'rgba(255,255,255,0.75)', lines: '1', marginRight: px(2) },
    upcardBtn: { width: px(62), height: px(48), borderRadius: px(13), backgroundColor: 'rgba(255,255,255,0.18)', border: '1px solid rgba(255,255,255,0.3)', alignItems: 'center', justifyContent: 'center' },
    upcardBtnTxt: { fontSize: '20px', lineHeight: px(26), height: px(26), color: '#FFFFFF', fontWeight: '500', lines: '1' },

    ringVid: { position: 'absolute', left: '0', top: '0', width: '1px', height: '1px' },

    toast: { position: 'absolute', left: '30%', width: '40%', bottom: px(40), height: px(34), borderRadius: '17px', backgroundColor: 'rgba(0,0,0,0.6)', alignItems: 'center', justifyContent: 'center' },
    toastTxt: { fontSize: '20px', color: '#FFFFFF' },

    regBg: { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%', backgroundColor: '#282A2E', alignItems: 'center', justifyContent: 'center' },
    regCenter: { width: '100%', alignItems: 'center', justifyContent: 'center' },
    regLogo: { width: px(46), height: px(46), marginBottom: px(12), opacity: '0.9' },
    regTitle: { fontSize: '26px', lineHeight: px(34), height: px(34), color: '#FFFFFF', letterSpacing: '2px' },
    regSub: { fontSize: '20px', lineHeight: px(28), height: px(28), marginTop: px(6), color: 'rgba(255,255,255,0.52)', textAlign: 'center' },
    regBtn: { width: px(250), height: px(62), borderRadius: px(16), backgroundImage: 'linear-gradient(to bottom, rgba(110,170,255,0.95), rgba(72,136,246,0.92))', border: '1px solid rgba(255,255,255,0.30)', alignItems: 'center', justifyContent: 'center', marginTop: px(20) },
    regBtnTxt: { fontSize: '24px', lineHeight: px(32), height: px(32), color: '#FFFFFF', fontWeight: '500', letterSpacing: '3px' },
    regDoing: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', width: '100%' },
    regSpin: { width: px(30), height: px(30), marginRight: px(14) },
    regDoingTxt: { fontSize: '26px', lineHeight: px(36), height: px(36), color: 'rgba(255,255,255,0.94)', letterSpacing: '1px' }
  }
}

export default {
  name: 'X7Lock',
  data() {
    return {
      st: S(),
      ICO: ICO,
      padRows: [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['清', '0', '删']],
      settingsRows: [SETTINGS_ITEMS.slice(0, 3), SETTINGS_ITEMS.slice(3, 6)],
      securityOpen: false,
      sponsorOpen: false,
      sponsorQrSrc: SPONSOR_QR,

      hh: '--',
      mm: '--',
      dateStr: '',
      hint: '上滑解锁',

      t: 0,
      a: { out: 0, wall: 1, toast: 0, fade: 0, up: 0, alarm: 0, press: 1 },

      // 状态
      lockOn: false,
      pass: '',
      pad: [],
      padMsg: '',
      padOpen: false,
      settingPass: false,
      padAction: '',
      setOpen: false,
      wallOpen: false,
      done: false,
      bat: 0,
      charging: false,
      toast: '',
      appid: APPID_FALLBACK,
      hidFlag: false,
      prefsReady: false,

      wallKey: 'b0',
      wallKind: 'builtin',
      wallSrc: WALLS[0].src,
      userPics: [],

      wxTemp: '--°',
      wxDesc: '--',
      wxArea: '等待网络定位…',
      wxHiLo: '↑--° ↓--° · 风--',
      wxIco: ICO.cloud,
      wxState: 'idle',

      toolOpen: false,
      toolTab: 'alarm',
      toolTabs: [{ key: 'alarm', name: '闹钟' }, { key: 'timer', name: '秒表 计时' }, { key: 'world', name: '世界时钟' }],
      alarms: [],                 // { t:'07:30', on:true }
      alarmFiring: null,
      alarmCardOn: false, 
      upcard: null, 
      previewKey: '',
      ringOpen: false,
      wheelOpen: false,
      wheelMode: 'alarm',         // 'alarm' = 时:分  'cd' = 分:秒
      whPos: { h: 7, m: 0, cm: 5, cs: 0 },
      ringKey: 'r1',
      ringName: RINGTONES[0].name,
      ringVidOn: false, 
      localMusic: [],
      RINGTONES: RINGTONES,
      MUSIC_DIR: MUSIC_DIR,
      sw: { run: false, acc: 0 },  // 正计时：累计毫秒
      cd: { run: false, left: 0 }, // 倒计时：剩余秒
      swTxt: '00:00.0',
      cdTxt: '00:00',
      worldRows: [],
      followY: 0,                 // 上滑跟手位移（px）
      wallBotSrc: WALLS[0].src,   // 换壁纸淡入淡出的底层旧图
      pressedKey: '',
      pressedId: '',
      weatherOpen: false,

      regState: 'boot',
      regCover: 1, 
      regCoverOn: true, 
      regSpin: 0 
    }
  },
  computed: {
    wallAll() {
      const a = WALLS.map((w) => ({ kind: 'builtin', key: w.key, name: w.name, src: w.src, thumb: w.src }))
      const b2 = this.userPics.map((p) => ({ kind: 'user', key: p.key, name: p.name, src: p.src, thumb: p.thumb || p.src }))
      return a.concat(b2)
    },
    wallPageRows() {
      const rows = []
      for (let i = 0; i < this.wallAll.length; i += 4) rows.push(this.wallAll.slice(i, i + 4))
      return rows
    },
    wallCapText() {
      return '内置 ' + WALLS.length + ' 张 - 相册 ' + this.userPics.length + ' 张 - 上下滑动查看'
    },
    wxLine2() {
      if (this.wxState === 'ok') {
        const segs = [this.wxArea, this.wxHiLo].filter((s) => s)
        return segs.join(' · ')
      }
      return this.wxArea
    },
    wxCacheLabel() {
      if (!this._wxTs || this.wxState !== 'ok') return ''
      const d = new Date(this._wxTs)
      const at = '缓存 ' + pad2(d.getHours()) + ':' + pad2(d.getMinutes())
      return Date.now() - this._wxTs >= WX_CACHE_TTL ? at + ' - 已过期' : at
    },
    wxStateText() {
      if (this.wxState === 'ok') return '等待刷新'
      if (this.wxState === 'fail') return '定位失败'
      if (this.wxState === 'locating') return '定位中…'
      if (this.wxState === 'weather') return '获取天气中…'
      return '网络定位'
    },
    anyPanelOpen() {
      return this.setOpen || this.padOpen || this.wallOpen || this.toolOpen || this.ringOpen || this.securityOpen || this.sponsorOpen || this.weatherOpen || this.wheelOpen
    },
    worldRows2Up() {
      const rows = []
      for (let i = 0; i < this.worldRows.length; i += 2) rows.push(this.worldRows.slice(i, i + 2))
      return rows
    },
    ringAll() {
      const out = []
      this.RINGTONES.forEach((r) => out.push({ key: r.key, name: r.name, kind: 'r' }))
      this.localMusic.forEach((m) => out.push({ key: m.key, name: m.name, kind: 'm' }))
      return out
    }
  },
  created() {
    this._sy = 0
    this._sx = 0
    this._moved = false
    this._rf = 0
    this._lat = null
    this._lon = null
    this._city = ''
    this._cityKey = ''
    this._sid = ''
    this._locSrc = ''
    this._forceLocate = false
    this._wd = ''
    this._sidMap = null
    this._wxCache = null
    this._prefsLoaded = false
    this._weatherRequested = false
    this._locRadius = 0
    this._wxTs = 0
    this._wxTryAt = 0
    this._wxBusy = false
    this._pressAnim = '' 
    this._pressAt = 0
    this._pressTo = 0
    this._lastDrop = 0
    this._memCount = 0
    this.Shell = null
    this._shellDead = false
    this._unlocked = false
    this._unlockAt = 0
    this._homeBusy = false
    this._leftFg = false
    this._homeTry = 0
    this._noHome = false
    this._swT = 0
    this._cdT = 0
    this._almT = 0
    this._ringPlayer = false      // 设备上是否有任一 shell 播放器（aplay/mp3 系）
    this._audioP = null           // ensureAudio 的探测 Promise（一次性）
    this._durCache = null         // 铃声时长缓存（秒）
    this._ringFile = ''           // 当前铃声在设备上的绝对路径
    this._ringSeq = 0
    this._ringReTo = 0            // <video> 循环的下一次重播定时器
    this._ringT0 = 0               // 本轮响铃起始时刻（60s 封顶基准）
    this._closeFn = null          // 面板淡出完成后才执行的卸载回调
    this._closeTo = 0              // 面板淡出完成定时器
    this._firedKey = ''         // 当日已触发标记 alarm.t+日期
    this._snoozeAt = 0          // 贪睡目标（epoch 分钟）
    this._pvTo = 0
    this._alarmPollBusy = false
    this._alarmDaemonReady = false
    this._alarmDaemonPending = false
    this._externalAlarm = false
    // 滚轮的手势状态（非响应式）
    this._whDragAt = 0          // 最近一次滚轮滚动的时间戳（吞掉其后的误触发 click）
    this._whFromTool = false    // 滚轮是否从工具面板打开（确定后回工具面板）
    this._whSnapTo = {}         // 每列的吸附等待定时器（scroll 停止 150ms 后吸附）
    this._bpBound = false
    this._bp = null
    this.resolveId()
    this.loadShell()
    this.applyPageHooks()
    this.startGuard()
    this.loadButtons()
    this.startRegSpin()
    const self = this
    this._bootRegTo = setTimeout(() => {
      if (self.regState === 'boot') { self.stopRegSpin(); self.regState = 'ok'; self.activateNormal() }
    }, 8000)
    this._initTo = setTimeout(() => { if (!self.Shell) self._shellDead = true }, 3000)
    this._pt = setTimeout(() => { this.prefsReady = true; this._pt = 0 }, 1500)
  },
  mounted() {
    try {
      this.revive()
      this.applyPageHooks()
      this.startTick()
      this.startClock()
      this.startWxTimer()
      this.startMem()
      this.startWeather(true)
      this.armLock()
      this._bg = false
      this.sx('mkdir -p ' + this.WD() + '; date +%s > ' + this.WD() + '/ready; date +%s > ' + this.WD() + '/fgw')
      const self = this
      this.startAlarmLoop()
      setTimeout(() => { try { self.bootGuard() } catch (e) {} }, 2000)
    } catch (e) {
      console.error('[lock] mounted: ' + ((e && e.message) || e))
    }
  },
  beforeDestroy() {
    this.stopAll()
  },
  methods: {
    chunk(arr, n) {
      const out = []
      for (let i = 0; i < arr.length; i += n) out.push(arr.slice(i, i + n))
      return out
    },

    loadShell() {
      const self = this
      const modName = 'edi' + 'tor'
      let pr = null
      try { pr = import(modName) } catch (e) { pr = null }
      if (!pr || !pr.then) { this._shellDead = true; return }
      pr.then((m) => {
        const S2 = (m && m.Shell) ? m.Shell
          : (m && m.default && m.default.Shell) ? m.default.Shell
          : (m && m.default && typeof m.default.exec === 'function') ? m.default
          : m
        if (S2 && typeof S2.exec === 'function') {
          self.Shell = S2
          self._shellDead = false
          self.onShellReady()
        } else {
          self._shellDead = true
        }
      }).catch(() => { self._shellDead = true })
    },
    sx(cmd) {
      const S2 = this.Shell
      if (!S2 || typeof S2.exec !== 'function') return null
      try {
        const r = S2.exec(cmd)
        return (r && typeof r.then === 'function') ? r : Promise.resolve(r)
      } catch (e) { return null }
    },
    shT(cmd, secs) {
      const n = secs || 6
      const q = "'" + String(cmd).replace(/'/g, "'\\''") + "'"
      return 'if command -v timeout >/dev/null 2>&1; then timeout ' + n + ' sh -c ' + q
        + '; else sh -c ' + q + '; fi'
    },
    wdCandidates() {
      return IS_S7 ? ['/userdisk/Favorite/OS', '/userdisk/.os', '/data/.x7os', '/tmp/.x7os'] : [WORKDIR]
    },
    ensureWd() {
      if (this._wd) return Promise.resolve(this._wd)
      const self = this
      const cands = this.wdCandidates()
      const tryOne = (i) => {
        if (i >= cands.length) return Promise.resolve(cands[0])
        return new Promise((res) => {
          const p = self.sx('mkdir -p ' + cands[i] + ' 2>/dev/null; [ -w ' + cands[i] + ' ] && echo WOK || echo WNO')
          if (!p || !p.then) { res(null); return }
          p.then((out) => res(('' + out).indexOf('WOK') >= 0 ? cands[i] : null)).catch(() => res(null))
        }).then((okd) => okd || tryOne(i + 1))
      }
      return tryOne(0).then((wd) => { self._wd = wd || cands[0]; return self._wd })
    },
    WD() { return this._wd || WORKDIR },
    onShellReady() {
      const self = this
      this.ensureWd().then(() => {
        self.sx('mkdir -p ' + self.WD() + '; echo ' + self.appid + ' > ' + self.WD() + '/selfid')
        self.copySponsorQr()
        self.refreshSys()
        self.loadPrefsOnce()
        self.checkReg().then((reg) => {
          if (reg === 1) { self.activateNormal(); return }
          if (reg === -1) self.sx('echo 0 > ' + self.WD() + '/reg.txt')
          self.regState = 'need'
        })
      })
    },

    checkReg(strict) {
      const self = this
      const cmd = 'A=' + this.appid + '; d=0; '
        + '[ -f /userdisk/secondary/miniapp/data/mini_app/pkg/$A/.x7dyn ] && d=1; '
        + '[ -f /userdata/miniapp/data/mini_app/pkg/$A/.x7dyn ] && d=1; '
        + 'if [ -f ' + this.WD() + '/reg.txt ]; then v=$(cat ' + this.WD() + '/reg.txt 2>/dev/null); case "$v" in 1) [ "$d" = "1" ] && echo R1 || echo R0;; *) echo R0;; esac; else echo RMISS; fi'
      const p = this.sx(this.shT(cmd, 4))
      if (!p || !p.then) return Promise.resolve(1)
      return p.then((out) => {
        const t = '' + (out || '')
        if (t.indexOf('R1') >= 0) return 1
        if (t.indexOf('R0') >= 0) return 0
        if (t.indexOf('RMISS') >= 0) return -1
        return strict ? 0 : 1
      }).catch(() => (strict ? 0 : 1))
    },
    loadPrefsOnce() {
      if (!this._prefsP) this._prefsP = this.loadPrefs()
      return this._prefsP
    },
    activateNormal() {
      const self = this
      this.stopRegSpin()
      this.regState = 'ok'
      this.sx('mkdir -p ' + this.WD() + '; echo 1 > ' + this.WD() + '/state')
      try { this.claimHome(true) } catch (e) {}
      this.sx('sh ' + this.WD() + '/x7os.sh respawn')
      this.armLock()
      this.refreshSys()
      this._alarmDaemonPending = true
      this._daemonT0 = Date.now()
      if (this.regCoverOn) this.tweenRegCover()
      this.loadPrefsOnce()
        .then(() => self.ensureHook())
        .then(() => self.ensureAlarmDaemon())
        .then(() => self.ensureWakeDaemon())
        .catch(() => self.ensureAlarmDaemon().then(() => self.ensureWakeDaemon()))
    },
    startActivate() {
      if (this.regState === 'doing') return
      if (this._shellDead || !this.Shell) { this.regState = 'fail'; return }
      this.regState = 'doing'
      this._regAt = Date.now()
      this.startRegSpin()
      const self = this
      let ok = false
      Promise.resolve(this.genAutostart(true))
        .then((v) => { ok = !!v })
        .catch(() => { ok = false })
        .then(() => {
          const wait = Math.max(0, 1600 - (Date.now() - self._regAt))
          setTimeout(() => {
            if (ok) { self.finishReg(); return }
            self.stopRegSpin()
            self.regState = 'fail'
            self.sx('echo 0 > ' + self.WD() + '/state')
          }, wait)
        })
    },
    finishReg() {
      const self = this
      const t0 = Date.now()
      const poll = () => {
        if (self.regState !== 'doing') return
        self.checkReg(true).then((reg) => {
          if (self.regState !== 'doing') return
          if (reg === 1) {
            self.regState = 'ok'
            self.activateNormal()
            try { self.claimHome(true) } catch (e) {}
            return
          }
          if (Date.now() - t0 > 15000) {
            self.stopRegSpin()
            self.regState = 'fail'
            self.sx('echo 0 > ' + self.WD() + '/state')
            return
          }
          setTimeout(poll, 400)
        }).catch(() => {
          if (self.regState === 'doing' && Date.now() - t0 <= 15000) setTimeout(poll, 600)
          else if (self.regState === 'doing') { self.stopRegSpin(); self.regState = 'fail' }
        })
      }
      poll()
    },
    startRegSpin() {
      this.stopRegSpin()
      this.regSpin = 0
      const self = this
      this._regSpinT = setInterval(() => { self.regSpin = (self.regSpin + 30) % 360 }, 50)
    },
    stopRegSpin() {
      if (this._regSpinT) { clearInterval(this._regSpinT); this._regSpinT = 0 }
    },
    tweenRegCover() {
      if (this._regCvT) { clearInterval(this._regCvT); this._regCvT = 0 }
      const self = this
      let i = 0
      const n = 12   // 12 x 20ms = 240ms 淡出
      this._regCvT = setInterval(() => {
        i++
        self.regCover = Math.max(0, 1 - i / n)
        if (i >= n) { clearInterval(self._regCvT); self._regCvT = 0; self.regCover = 0; self.regCoverOn = false }
      }, 20)
    },

    resolveId() {
      let id = ''
      try { if (typeof $appid !== 'undefined' && $appid) id = '' + $appid } catch (e) {}
      try { if (!id && $falcon && $falcon.appid) id = '' + $falcon.appid } catch (e) {}
      try { if (!id && $falcon && $falcon.env && $falcon.env.appid) id = '' + $falcon.env.appid } catch (e) {}
      try { if (!id && this.$app && this.$app.appid) id = '' + this.$app.appid } catch (e) {}
      if (!/^[0-9]{15,17}$/.test(id)) id = ''
      this.appid = id || APPID_FALLBACK
    },

    screenAsleep() {
      const self = this
      const fast = this.sx(this.shT('b=; { read -r b </sys/class/backlight/backlight/brightness; } 2>/dev/null; case "$b" in ""|*[!0-9]*) echo UNKNOWN;; *) echo "$b";; esac', 2))
      if (!fast || !fast.then) return Promise.resolve(IS_S7)
      return fast.then((out) => {
        const raw = ('' + (out || '')).trim()
        if (/^\d+$/.test(raw)) return Number(raw) === 0
        const slow = self.sx(self.shT('/usr/bin/hal-screen state', 3))
        if (!slow || !slow.then) return IS_S7
        return slow.then((v) => {
          const m = /screen_state:(\d+)/.exec('' + (v || ''))
          return m ? m[1] !== '0' : IS_S7
        })
      }).catch(() => IS_S7)
    },


    refront(minGap) {
      if (this.done) return
      const now = Date.now()
      const gap = (minGap === undefined || minGap === null) ? 500 : Math.max(0, minGap)
      if (this._rf && now - this._rf < gap) return
      this._rf = now
      this.sx(this.shT(CLI + ' start ' + this.appid + ' index', 6))
    },
    startGuard() {
      if (this._guard) return
      this._guard = setInterval(() => {
        if (this.done) return
        if (!this.lockOn) return
        if (!this.hidFlag) return
        this.refront(700)
      }, 400)
    },
    stopGuard() {
      if (this._guard) { clearInterval(this._guard); this._guard = 0 }
    },

    loadButtons() {
      const self = this
      const modName = 'button' + 'Event'
      let pr = null
      try { pr = import(modName) } catch (e) { pr = null }
      if (!pr || !pr.then) return
      pr.then((m) => {
        const be = (m && m.default) ? m.default : m
        self.be = be
        self.bindEscape(be.headButtonPress, 'pen')
        self.bindEscape(be.homeButtonClick, 'home')
        self.bindEscape(be.homeButtonDoubleClick, 'home')
        if (self.lockOn) self.setCapOcr(true)
      }).catch((e) => {
        console.error('[lock] buttonEvent unavailable: ' + ((e && e.message) || e))
      })
    },
    bindEscape(ev, kind) {
      const self = this
      if (!ev || typeof ev.on !== 'function') return
      ev.on(() => { self.onEscape(kind) })
    },
    onEscape(kind) {
      if (this.done) return
      if (!this.lockOn) return
      this.hidFlag = true
      this.sx('echo 1 > ' + this.WD() + '/hidden; echo 1 > ' + this.WD() + '/state')
      this.refront(120)
    },
    // 锁屏期间关掉拍照+OCR（笔头压下去扫描的那条链路）
    setCapOcr(dis) {
      const be = this.be
      if (!be || typeof be.disableCapAndOcr !== 'function') return
      try {
        be.disableCapAndOcr(this.appid, 'name', !!dis)
      } catch (e) {
        try { be.disableCapAndOcr(!!dis, 'name') } catch (e2) {
          console.error('[lock] disableCapAndOcr failed: ' + ((e2 && e2.message) || e2))
        }
      }
    },

    applyPageHooks() {
      try {
        const np = this.$page && this.$page.$npage
        if (np) {
          if (np.setDisableLeftSwipeBack) np.setDisableLeftSwipeBack(true)
          if (np.setSupportTopPanel) np.setSupportTopPanel(false)
          if (np.on && !this._bpBound) {
            this._bpBound = true
            this._bp = () => { this.onBackpressed() }
            np.on('backpressed', this._bp)
          }
        }
      } catch (e) {}
    },
    onBackpressed() {
      // 左滑：面板开着就当返回键收起最上层；没有面板不响应
      if (this.anyPanelOpen) this.onScrim()
    },

    startTick() {
      if (this._tick) return
      this._tick = setInterval(() => {
        this.t = (this.t + 0.2) % 1000
      }, DEVICE.ANIM_MS)
    },
    startClock() {
      this.tickClock()
      if (this._clk) clearInterval(this._clk)
      this._clk = setInterval(() => { this.tickClock() }, 1000)
    },
    tickClock() {
      const d = new Date()
      this.hh = pad2(d.getHours())
      this.mm = pad2(d.getMinutes())
      const nowMs = Date.now()
      if (!this._rdAt || nowMs - this._rdAt > 10000) {
        this._rdAt = nowMs
        this.sx('date +%s > ' + this.WD() + '/ready' + (this._bg ? '' : '; date +%s > ' + this.WD() + '/fgw'))
      }
      const bat = this.bat > 0 ? ' · ' + this.bat + '%' : ''
      this.dateStr = WEEK[d.getDay()] + ' · ' + (d.getMonth() + 1) + '月' + d.getDate() + '日' + bat
      // 自愈：面板开着但透明度卡在中间且无补间/无淡出在途 → 强制置 1（防黑面板）
      if ((this.setOpen || this.padOpen || this.wallOpen || this.toolOpen || this.ringOpen
        || this.securityOpen || this.sponsorOpen || this.weatherOpen || this.wheelOpen)
        && this.a.fade < 1 && !this._tw_fade && !this._closeTo) this.a.fade = 1
      if (this.toolOpen && this.toolTab === 'world' && d.getSeconds() % 30 === 0) this.worldCompute()
      // 预告卡随时间推进评估（进入/离开"响铃前 5 分钟"窗口的边界由这里驱动）
      this.updateUpcard()
      // 天气缓存过期自动补拉：秒级检查，过期且距上次尝试超 3 分钟就静默刷新；
      // 网络不好时 3 分钟一重试，不再干等 15 分钟巡检
      if (this._prefsLoaded && !this._wxBusy && !this.done && this._wxCache
        && Date.now() - this._wxTs >= WX_CACHE_TTL
        && Date.now() - this._wxTryAt > 180000) {
        this._wxTryAt = Date.now()
        this.startWeather(true)
      }
      // 卡死按下的保险：touchend 被吞（引擎切前台/系统弹窗）3s 后自动弹回
      if (this.pressedId && Date.now() - this._pressAt > 3000) this.pressUp()
      // 响铃悬浮窗显隐兜底（面板开/关、响铃起/止的即时变化由各自入口同步）
      this.syncAlarmCard()
    },
    startWxTimer() {
      if (this._wx) return
      this._wx = setInterval(() => {
        if (this.done) return
        this.startWeather(true)
      }, WX_GAP)
    },
    startMem() {
      if (this._mem) return
      this._mem = setInterval(() => { this.memTick() }, 60000)
    },
    memTick() {
      if (this.done) return
      this._memCount++
      const self = this
      const p = this.sx("awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo 2>/dev/null")
      if (p && p.then) {
        p.then((out) => {
          const mb = parseInt(('' + (out || '')).trim(), 10)
          if (!isNaN(mb) && mb < MEM_FLOOR && Date.now() - self._lastDrop > MEM_DROP_GAP) {
            self._lastDrop = Date.now()
            self.sx('sync; echo 3 > /proc/sys/vm/drop_caches 2>/dev/null')
            self.sx('printf "%s " "$(date +%s)"; echo "avail=' + mb + 'M drop" >> ' + this.WD() + '/mem.log 2>/dev/null')
          }
        }).catch(() => {})
      }
      if (this._memCount % 3 === 0) this.refreshSys()
    },
    stopLoops() {
      if (this._tick) { clearInterval(this._tick); this._tick = 0 }
      if (this._clk) { clearInterval(this._clk); this._clk = 0 }
      if (this._wx) { clearInterval(this._wx); this._wx = 0 }
      if (this._mem) { clearInterval(this._mem); this._mem = 0 }
    },
    stopAll() {
      this.stopLoops()
      if (this._toast) { clearTimeout(this._toast); this._toast = 0 }
      if (this._bounce) { clearTimeout(this._bounce); this._bounce = 0 }
      if (this._initTo) { clearTimeout(this._initTo); this._initTo = 0 }
      if (this._pt) { clearTimeout(this._pt); this._pt = 0 }
      if (this._bootRegTo) { clearTimeout(this._bootRegTo); this._bootRegTo = 0 }
      if (this._almT) { clearInterval(this._almT); this._almT = 0 }
      if (this._swT) { clearInterval(this._swT); this._swT = 0 }
      if (this._cdT) { clearInterval(this._cdT); this._cdT = 0 }
      if (this._fwTo) { clearInterval(this._fwTo); this._fwTo = 0 }
      if (this._pvTo) { clearTimeout(this._pvTo); this._pvTo = 0 }
      if (this._ringCap) { clearTimeout(this._ringCap); this._ringCap = 0 }
      if (this._ringReTo) { clearTimeout(this._ringReTo); this._ringReTo = 0 }
      if (this._tw_fade) { clearInterval(this._tw_fade); this._tw_fade = 0 }
      if (this._tw_press) { clearInterval(this._tw_press); this._tw_press = 0 }
      if (this._pressTo) { clearTimeout(this._pressTo); this._pressTo = 0 }
      this.pressedId = ''
      this._pressAnim = ''
      this.a.press = 1
      this.cancelClose()
      // 滚轮吸附与激活流程的专用定时器一并回收，防泄漏
      this.stopRegSpin()
      if (this._regCvT) { clearInterval(this._regCvT); this._regCvT = 0 }
      const self = this
      Object.keys(this._whSnapTo || {}).forEach((k) => {
        if (self._whSnapTo[k]) { clearTimeout(self._whSnapTo[k]); self._whSnapTo[k] = 0 }
      })
      this.stopRingSound()
      this.stopGuard()
    },

    httpCandidates() {
      const out = []
      try {
        const js = (typeof $falcon !== 'undefined' && $falcon && $falcon.jsapi) || null
        if (js && js.http && typeof js.http.request === 'function') {
          out.push((p, cb) => js.http.request(p, cb))
        }
      } catch (e) {}
      try {
        if (typeof $falcon !== 'undefined' && $falcon && $falcon.request) {
          const rq = $falcon.request
          if (rq && typeof rq.request === 'function') {
            out.push((p, cb) => rq.request(p, cb))
          } else if (typeof rq === 'function') {
            out.push((p, cb) => rq(p.url, p, function () {
              const a = arguments
              cb((a.length > 1 && a[1] !== undefined) ? a[1] : a[0])
            }, p.method || 'GET'))
          }
        }
      } catch (e) {}
      return out
    },
    httpRequestJson(method, url, timeoutMs, sliceMs, headers, data) {
      return new Promise((resolve, reject) => {
        const cands = this.httpCandidates()
        if (!cands.length) { reject(new Error('no http api')); return }
        const budget = timeoutMs || 12000
        const slice = sliceMs || 9000
        const hd = headers || { 'Content-Type': 'application/json' }
        const t0 = Date.now()
        let i = 0
        let timer = 0
        let doneFlag = false
        const fin = (fn, v) => {
          if (doneFlag) return
          doneFlag = true
          if (timer) clearTimeout(timer)
          fn(v)
        }
        const attempt = () => {
          if (doneFlag) return
          if (i >= cands.length) { fin(reject, new Error('http all failed')); return }
          const left = budget - (Date.now() - t0)
          if (left <= 500) { fin(reject, new Error('http timeout')); return }
          const cand = cands[i++]
          let doneHere = false
          const mark = () => {
            if (!doneHere && !doneFlag) { doneHere = true; if (timer) clearTimeout(timer) }
          }
          const errCb = () => {
            if (doneHere || doneFlag) return
            mark()
            attempt()
          }
          const okCb = (resp) => {
            if (doneHere || doneFlag) return
            try {
              const d = unwrapHttp(resp)
              if (!d) throw new Error('empty body')
              mark(); fin(resolve, d)
            } catch (e) { errCb() }
          }
          timer = setTimeout(() => {
            if (doneHere || doneFlag) return
            mark()
            attempt()
          }, Math.min(left, slice))
          try {
            const params = { url: url, method: method || 'GET', headers: hd, header: hd, timeout: slice }
            if (data !== undefined && data !== null) params.data = data
            const ret = cand(params, okCb)
            if (ret && typeof ret.then === 'function') ret.then(okCb).catch(errCb)
          } catch (e) { errCb() }
        }
        attempt()
      })
    },
    httpGetJson(url, timeoutMs, sliceMs, headers) {
      return this.httpRequestJson('GET', url, timeoutMs, sliceMs, headers)
    },
    httpPostJson(url, data, timeoutMs, sliceMs, headers) {
      return this.httpRequestJson('POST', url, timeoutMs, sliceMs,
        headers || { 'Content-Type': 'application/x-www-form-urlencoded' }, data)
    },
    normalizeIpFix(raw, provider) {
      if (!raw || typeof raw !== 'object') throw new Error('定位服务返回为空')
      let lat = NaN
      let lon = NaN
      let city = ''
      let region = ''
      let country = ''
      let countryCode = ''
      if (provider === 'xxapi') {
        const d = (raw.data && typeof raw.data === 'object') ? raw.data : raw
        lat = num(d.lat !== undefined ? d.lat : d.latitude)
        lon = num(d.lng !== undefined ? d.lng : (d.lon !== undefined ? d.lon : d.longitude))
        city = String(d.address || d.cityName || d.city || '')
        region = String(d.regionName || d.region || '')
        country = String(d.countryName || d.country || '')
        countryCode = String(d.countryCode || '').toUpperCase()
      } else if (provider === 'ipwho') {
        if (raw.success !== true) throw new Error(raw.message || 'ipwho 定位失败')
        lat = num(raw.latitude)
        lon = num(raw.longitude)
        city = String(raw.city || '')
        region = String(raw.region || '')
        country = String(raw.country || '')
        countryCode = String(raw.country_code || '').toUpperCase()
      } else {
        lat = num(raw.latitude)
        lon = num(raw.longitude)
        city = String(raw.cityName || '')
        region = String(raw.regionName || '')
        country = String(raw.countryName || '')
        countryCode = String(raw.countryCode || '').toUpperCase()
      }
      if (!isFinite(lat) || !isFinite(lon) || Math.abs(lat) > 90 || Math.abs(lon) > 180) {
        throw new Error('定位服务未返回有效经纬度')
      }
      if (countryCode === 'CN') {
        const regionMap = {
          'Inner Mongolia': '内蒙古', 'Inner Mongolia Autonomous Region': '内蒙古', 'Nei Mongol': '内蒙古',
          'Xinjiang': '新疆', 'Xinjiang Uyghur Autonomous Region': '新疆',
          'Tibet': '西藏', 'Tibet Autonomous Region': '西藏', 'Xizang': '西藏',
          'Ningxia': '宁夏', 'Ningxia Hui Autonomous Region': '宁夏',
          'Guangxi': '广西', 'Guangxi Zhuang Autonomous Region': '广西',
          'Beijing': '北京', 'Shanghai': '上海', 'Tianjin': '天津', 'Chongqing': '重庆',
          'Guangdong': '广东', 'Zhejiang': '浙江', 'Jiangsu': '江苏', 'Sichuan': '四川',
          'Hubei': '湖北', 'Hunan': '湖南', 'Henan': '河南', 'Shandong': '山东',
          'Liaoning': '辽宁', 'Jilin': '吉林', 'Heilongjiang': '黑龙江', 'Hebei': '河北',
          'Shanxi': '山西', 'Shaanxi': '陕西', 'Gansu': '甘肃', 'Qinghai': '青海',
          'Yunnan': '云南', 'Guizhou': '贵州', 'Fujian': '福建', 'Jiangxi': '江西',
          'Anhui': '安徽', 'Hainan': '海南', 'Jiangsu Sheng': '江苏',
          'Hong Kong': '香港', 'Xianggang': '香港', 'Macau': '澳门', 'Aomen': '澳门',
          'Taiwan': '台湾'
        }
        const cityMap = {
          'Hohhot': '呼和浩特', 'Baotou': '包头', 'Ordos': '鄂尔多斯', 'Wuhai': '乌海',
          'Beijing': '北京', 'Shanghai': '上海', 'Tianjin': '天津', 'Chongqing': '重庆',
          'Guangzhou': '广州', 'Shenzhen': '深圳', 'Chengdu': '成都', 'Wuhan': '武汉',
          'Hangzhou': '杭州', 'Nanjing': '南京', 'Suzhou': '苏州', 'Xi’an': '西安', 'Xi An': '西安', 'Xian': '西安',
          'Zhengzhou': '郑州', 'Jinan': '济南', 'Qingdao': '青岛', 'Shenyang': '沈阳', 'Dalian': '大连',
          'Changchun': '长春', 'Harbin': '哈尔滨', 'Urumqi': '乌鲁木齐', 'Lanzhou': '兰州',
          'Xining': '西宁', 'Yinchuan': '银川', 'Taiyuan': '太原', 'Shijiazhuang': '石家庄',
          'Hefei': '合肥', 'Nanchang': '南昌', 'Fuzhou': '福州', 'Xiamen': '厦门',
          'Kunming': '昆明', 'Guiyang': '贵阳', 'Nanning': '南宁', 'Haikou': '海口',
          'Ningbo': '宁波', 'Wuxi': '无锡', 'Wenzhou': '温州', 'Dongguan': '东莞',
          'Foshan': '佛山', 'Zhuhai': '珠海', 'Changsha': '长沙', 'Zhuzhou': '株洲',
          'Xiangtan': '湘潭', 'Hengyang': '衡阳', 'Yueyang': '岳阳', 'Changde': '常德',
          'Changzhou': '常州', 'Nantong': '南通', 'Xuzhou': '徐州', 'Yangzhou': '扬州',
          'Taizhou': '台州', 'Jiaxing': '嘉兴', 'Shaoxing': '绍兴', 'Jinhua': '金华',
          'Huzhou': '湖州', 'Zhoushan': '舟山', 'Quzhou': '衢州', 'Lishui': '丽水',
          'Huizhou': '惠州', 'Zhongshan': '中山', 'Jiangmen': '江门', 'Shantou': '汕头',
          'Chaozhou': '潮州', 'Jieyang': '揭阳', 'Zhanjiang': '湛江', 'Maoming': '茂名',
          'Shaoguan': '韶关', 'Qingyuan': '清远', 'Zhaoqing': '肇庆', 'Meizhou': '梅州',
          'Heyuan': '河源', 'Yangjiang': '阳江', 'Chao-Shan': '潮汕',
          'Tangshan': '唐山', 'Baoding': '保定', 'Cangzhou': '沧州', 'Handan': '邯郸',
          'Langfang': '廊坊', 'Xingtai': '邢台', 'Zhangjiakou': '张家口', 'Chengde': '承德',
          'Qinhuangdao': '秦皇岛', 'Hengshui': '衡水', 'Luoyang': '洛阳', 'Kaifeng': '开封',
          'Xinyang': '信阳', 'Nanyang': '南阳', 'Anyang': '安阳', 'Xinxiang': '新乡',
          'Zhumadian': '驻马店', 'Pingdingshan': '平顶山', 'Jiaozuo': '焦作', 'Puyang': '濮阳',
          'Yantai': '烟台', 'Weifang': '潍坊', 'Zibo': '淄博', 'Weihai': '威海',
          'Jining': '济宁', 'Taian': '泰安', 'Linyi': '临沂', 'Dezhou': '德州',
          'Liaocheng': '聊城', 'Heze': '菏泽', 'Rizhao': '日照', 'Binzhou': '滨州',
          'Dongying': '东营', 'Zaozhuang': '枣庄', 'Tai’an': '泰安',
          'Anshan': '鞍山', 'Fushun': '抚顺', 'Jinzhou': '锦州', 'Yingkou': '营口',
          'Dandong': '丹东', 'Benxi': '本溪', 'Chaoyang': '朝阳', 'Fuxin': '阜新',
          'Tieling': '铁岭', 'Panjin': '盘锦', 'Huludao': '葫芦岛', 'Liaoyang': '辽阳',
          'Daqing': '大庆', 'Qiqihar': '齐齐哈尔', 'Mudanjiang': '牡丹江', 'Jiamusi': '佳木斯',
          'Jixi': '鸡西', 'Hegang': '鹤岗', 'Shuangyashan': '双鸭山', 'Yichun': '伊春',
          'Qitaihe': '七台河', 'Suihua': '绥化', 'Heihe': '黑河', 'Siping': '四平',
          'Songyuan': '松原', 'Baicheng': '白城', 'Liaoyuan': '辽源', 'Tonghua': '通化',
          'Baishan': '白山', 'Yanji': '延吉',
          'Qujing': '曲靖', 'Yuxi': '玉溪', 'Dali': '大理', 'Lijiang': '丽江',
          'Panzhihua': '攀枝花', 'Mianyang': '绵阳', 'Deyang': '德阳', 'Yibin': '宜宾',
          'Luzhou': '泸州', 'Nanchong': '南充', 'Leshan': '乐山', 'Zigong': '自贡',
          'Neijiang': '内江', 'Suining': '遂宁', 'Meishan': '眉山', 'Guangyuan': '广元',
          'Zunyi': '遵义', 'Liupanshui': '六盘水', 'Anshun': '安顺', 'Tongren': '铜仁',
          'Bijie': '毕节', 'Kaili': '凯里', 'Duyun': '都匀', 'Xingyi': '兴义',
          'Guilin': '桂林', 'Liuzhou': '柳州', 'Beihai': '北海', 'Wuzhou': '梧州',
          'Yulin': '玉林', 'Baise': '百色', 'Hechi': '河池', 'Qinzhou': '钦州',
          'Fangchenggang': '防城港', 'Guigang': '贵港', 'Sanya': '三亚', 'DanZhou': '儋州',
          'Wuzhong': '吴忠', 'Shizuishan': '石嘴山', 'Zhongwei': '中卫', 'Guyuan': '固原',
          'Jiuquan': '酒泉', 'Zhangye': '张掖', 'Tianshui': '天水', 'Wuwei': '武威',
          'Baoji': '宝鸡', 'Xianyang': '咸阳', 'Weinan': '渭南', 'Hanzhong': '汉中',
          'Yulin Yulin': '榆林', 'Yulin Shaanxi': '榆林', 'Ankang': '安康', 'Shangluo': '商洛', 'Tongchuan': '铜川',
          'Korla': '库尔勒', 'Aksu': '阿克苏', 'Kashgar': '喀什', 'Hotan': '和田',
          'Chifeng': '赤峰', 'Tongliao': '通辽', 'Hulun Buir': '呼伦贝尔', 'Bayannur': '巴彦淖尔',
          'Jinchang': '金昌', 'Longnan': '陇南', 'Dingxi': '定西', 'Linxia': '临夏',
          'Chuzhou': '滁州', 'Anqing': '安庆', 'Maanshan': '马鞍山', 'Wuhu': '芜湖',
          'Bengbu': '蚌埠', 'Huainan': '淮南', 'Huaibei': '淮北', 'Suzhou Anhui': '宿州',
          'Lu\'an': '六安', 'Bozhou': '亳州', 'Huangshan': '黄山', 'Xuancheng': '宣城',
          'Pingxiang': '萍乡', 'Jiujiang': '九江', 'Ganzhou': '赣州', 'Shangrao': '上饶',
          'Yichun Jiangxi': '宜春', 'Fuzhou Jiangxi': '抚州', 'Ji\'an': '吉安', 'Longyan': '龙岩',
          'Nanping': '南平', 'Ningde': '宁德', 'Putian': '莆田', 'Sanming': '三明',
          'Zhangzhou': '漳州', 'Quanzhou': '泉州', 'Longhai': '龙海', 'Hulan': '呼兰'
        }
        city = cityMap[city] || city
        region = regionMap[region] || region
        // 映射没收录的英文地名不上屏：清掉，用已映射的省份兜底，最后落到"中国"
        if (!/[\u4e00-\u9fff]/.test(city)) city = ''
        if (!/[\u4e00-\u9fff]/.test(region)) region = ''
        if (!/[\u4e00-\u9fff]/.test(country)) country = '中国'
      }
      if (provider === 'xxapi') {
        city = city.replace(/^中国/, '')
        region = ''
      }
      const area = [region, city].filter((x, i, a) => x && (i === 0 || x !== a[0])).join('·')
        || city || region || country || '网络位置'
      return {
        lat: lat, lon: lon, city: area, cityKey: '', adcode: '',
        radius: 0, src: FREE_IP_WX_SRC, provider: provider, countryCode: countryCode
      }
    },
    locateFreeIp() {
      const self = this
      const probes = [
        // xxapi.cn 优先（对中国 IP 定位最准）
        () => self.httpGetJson('https://v2.xxapi.cn/api/ip', 3000, 2600)
          .then((r) => self.normalizeIpFix(r, 'xxapi')),
        () => self.httpGetJson('https://ipwho.is/?lang=zh', 2600, 2200)
          .then((r) => self.normalizeIpFix(r, 'ipwho')),
        () => self.httpGetJson('https://free.freeipapi.com/api/v1/json', 2800, 2400)
          .then((r) => self.normalizeIpFix(r, 'freeipapi'))
      ]
      return new Promise((resolve, reject) => {
        let pending = probes.length
        let settled = false
        let timer = setTimeout(() => {
          if (settled) return
          settled = true
          reject(new Error('免费定位服务响应超时'))
        }, 4200)
        probes.forEach((probe) => {
          probe().then((fix) => {
            if (settled) return
            settled = true
            clearTimeout(timer)
            resolve(fix)
          }).catch((err) => {
            pending--
            if (pending <= 0 && !settled) {
              settled = true
              clearTimeout(timer)
              reject(err || new Error('免费定位服务暂不可用'))
            }
          })
        })
      })
    },
    wxIcoFor(code, isDay) {
      if (code >= 95) return ICO.bolt
      const day = !(isDay === 0 || isDay === false || isDay === '0')
      if (code === 0 || code === 1) return day ? ICO.sun : ICO.moon
      return ICO.cloud
    },
    typeIconFor(txt, day) {
      const t = (txt || '').trim()
      if (t === '晴' || t === 'Clear' || t === 'Sunny') return day ? ICO.sun : ICO.moon
      for (let i = 0; i < TYPE_ICON.length; i++) {
        if (t.indexOf(TYPE_ICON[i][0]) >= 0) {
          if (TYPE_ICON[i][1] === 'sun') return day ? ICO.sun : ICO.moon
          if (TYPE_ICON[i][1] === 'bolt') return ICO.bolt
          return ICO.cloud
        }
      }
      return ICO.cloud
    },
    isDayNow(sr, ss) {
      const mins = (s) => {
        const m = (s || '').match(/(\d{1,2}):(\d{2})\s*(AM|PM)?/i)
        if (!m) return NaN
        let h = parseInt(m[1], 10)
        const mi = parseInt(m[2], 10)
        if (m[3] && /^pm$/i.test(m[3]) && h < 12) h += 12
        if (m[3] && /^am$/i.test(m[3]) && h === 12) h = 0
        return h * 60 + mi
      }
      const a = mins(sr)
      const b = mins(ss)
      if (isNaN(a) || isNaN(b)) return true
      const d = new Date()
      const now = d.getHours() * 60 + d.getMinutes()
      return now >= a && now <= b
    },
    // 备用天气源：wttr.in（无 Key、全球、支持按坐标查询）
    wxWttr(lat, lon) {
      const self = this
      const url = 'https://wttr.in/' + lat + ',' + lon + '?lang=zh&format=j1'
      return self.httpGetJson(url, 10000, 7000).then((r) => {
        if (!r || !r.current_condition || !r.current_condition.length) throw new Error('bad wttr')
        const cc = r.current_condition[0]
        const w0 = (r.weather && r.weather[0]) || {}
        const code = num(cc.weatherCode)
        const astro = w0.astronomy && w0.astronomy[0]
        const day = self.isDayNow(astro && astro.sunrise, astro && astro.sunset)
        // 码表未收录时按码段给中文兜底，绝不让接口的英文描述上屏
        let desc = WWO_DESC[code]
        if (!desc) desc = code <= 122 ? '多云' : code < 143 ? '雾' : code < 200 ? '有雨'
          : code < 300 ? '雷雨' : code < 330 ? '有雨' : code < 400 ? '有雪' : '雨雪'
        const wspd = num(cc.windspeedKmph)
        const hi = num(w0.maxtempC)
        const lo = num(w0.mintempC)
        const na = (r.nearest_area && r.nearest_area[0]) || null
        return {
          temp: Math.round(num(cc.temp_C)) + '°',
          hi: isNaN(hi) ? '-' : Math.round(hi),
          lo: isNaN(lo) ? '-' : Math.round(lo),
          wind: isFinite(wspd) ? '风' + Math.round(wspd) + 'km/h' : '-',
          icon: self.typeIconFor(desc, day),
          desc: desc || '--',
          cityEcho: na && na.areaName && na.areaName[0] ? na.areaName[0].value : '',
          areaLat: na ? num(na.latitude) : NaN,
          areaLon: na ? num(na.longitude) : NaN
        }
      })
    },
    // 备用天气源：met.no（挪威气象局，无 Key 但要求 UA）
    wxMetno(lat, lon) {
      const self = this
      const url = 'https://api.met.no/weatherapi/locationforecast/2.0/compact?lat=' + lat + '&lon=' + lon
      const UA = { 'Content-Type': 'application/json', 'User-Agent': 'YoudaoDictPen-Lockscreen/0.21 (github.com/cubelikeplayDaniel)' }
      return self.httpGetJson(url, 10000, 7000, UA).then((r) => {
        if (!r || !r.timeseries || !r.timeseries.length) throw new Error('bad metno')
        const ts = r.timeseries
        const cur = ts[0].data
        const inst = (cur.instant && cur.instant.details) || {}
        let sym = ''
        if (cur.next_1_hours && cur.next_1_hours.summary) sym = cur.next_1_hours.summary.symbol_code || ''
        if (!sym && cur.next_6_hours && cur.next_6_hours.summary) sym = cur.next_6_hours.summary.symbol_code || ''
        const night = /_night$/.test(sym)
        const base = (sym || '').replace(/_(day|night|polartwilight)$/, '')
        // 码表未收录时按符号关键词给中文兜底，不带英文符号码上屏
        let desc = METNO_DESC[base]
        if (!desc) desc = /thunder/.test(base) ? '雷雨' : /sleet/.test(base) ? '雨夹雪'
          : /snow/.test(base) ? '有雪' : /drizzle|rain/.test(base) ? '有雨'
          : /fog/.test(base) ? '雾' : /fair|clear/.test(base) ? '晴' : /cloud/.test(base) ? '多云' : '--'
        // 用未来 24 个点估算今日本/最低温
        let hi = -999
        let lo = 999
        const n = Math.min(ts.length, 24)
        for (let i = 0; i < n; i++) {
          const de = ts[i].data && ts[i].data.instant && ts[i].data.instant.details
          if (de && isFinite(num(de.air_temperature))) {
            const v = num(de.air_temperature)
            if (v > hi) hi = v
            if (v < lo) lo = v
          }
        }
        const wspd = num(inst.wind_speed) * 3.6
        return {
          temp: Math.round(num(inst.air_temperature)) + '°',
          hi: hi > -900 ? Math.round(hi) : '-',
          lo: lo < 900 ? Math.round(lo) : '-',
          wind: isFinite(wspd) ? '风' + Math.round(wspd) + 'km/h' : '-',
          icon: (base === 'clearsky' || base === 'fair') ? (night ? ICO.moon : ICO.sun)
            : (base.indexOf('thunder') >= 0 ? ICO.bolt : ICO.cloud),
          desc: desc,
          cityEcho: ''
        }
      })
    },
    wxOpenmeteo(lat, lon) {
      const self = this
      const url = 'https://api.open-meteo.com/v1/forecast?latitude=' + lat + '&longitude=' + lon
        + '&current=temperature_2m,weather_code,is_day,wind_speed_10m'
        + '&daily=weather_code,temperature_2m_max,temperature_2m_min'
        + '&timezone=auto&forecast_days=1'
      return self.httpGetJson(url, 10000, 7000).then((r) => {
        if (!r || (!r.current && !r.current_weather)) throw new Error('bad openmeteo')
        const cw = r.current || r.current_weather
        const d = r.daily || {}
        const code = cw.weather_code !== undefined ? cw.weather_code : cw.weathercode
        const temperature = cw.temperature_2m !== undefined ? cw.temperature_2m : cw.temperature
        const wind = cw.wind_speed_10m !== undefined ? cw.wind_speed_10m : cw.windspeed
        const hi = d.temperature_2m_max && d.temperature_2m_max.length ? Math.round(num(d.temperature_2m_max[0])) : NaN
        const lo = d.temperature_2m_min && d.temperature_2m_min.length ? Math.round(num(d.temperature_2m_min[0])) : NaN
        return {
          temp: Math.round(num(temperature)) + '°',
          hi: isNaN(hi) ? '-' : hi,
          lo: isNaN(lo) ? '-' : lo,
          wind: isFinite(num(wind)) ? '风' + Math.round(num(wind)) + 'km/h' : '-',
          icon: self.wxIcoFor(code, cw.is_day),
          desc: WX_DESC[code] !== undefined ? WX_DESC[code] : '--',
          cityEcho: ''
        }
      })
    },
    fetchWeather(fix) {
      const self = this
      return self.wxOpenmeteo(fix.lat, fix.lon)
        .catch(() => self.wxWttr(fix.lat, fix.lon))
        .catch(() => self.wxMetno(fix.lat, fix.lon))
    },
    // 归一化结果 → 界面 + 缓存
    applyWxData(fix, w) {
      if (!w || !w.temp) throw new Error('no wx data')
      this.wxTemp = w.temp
      this.wxDesc = w.desc || '--'
      this.wxIco = w.icon || ICO.cloud
      this._windTxt = (w.wind && w.wind !== '-') ? w.wind : ''
      const windPart = this._windTxt ? ' · ' + this._windTxt : ''
      this.wxHiLo = '↑' + (w.hi === '-' ? '--' : w.hi) + '° ↓' + (w.lo === '-' ? '--' : w.lo) + '°' + windPart
      // 城市回显只认中文（wttr 的英文地名不上屏）
      const cityEcho = (w.cityEcho && /[\u4e00-\u9fff]/.test(w.cityEcho)) ? w.cityEcho : ''
      this.wxArea = fix.city || cityEcho || '未知位置'
      this.wxState = 'ok'
      this._lat = fix.lat
      this._lon = fix.lon
      this._city = this.wxArea
      this._cityKey = fix.adcode || fix.cityKey || ''
      this._sid = ''
      this._locRadius = fix.radius || 0
      this._locSrc = fix.src || FREE_IP_WX_SRC
      this._forceLocate = false
      this._wxTs = Date.now()
      this._wxCache = {
        t: this._wxTs,
        lat: this._lat, lon: this._lon, city: this.wxArea,
        key: this._cityKey, sid: this._sid,
        temp: this.wxTemp, hi: w.hi === '-' ? '-' : w.hi, lo: w.lo === '-' ? '-' : w.lo,
        wind: this._windTxt || '-', icon: this.iconKeyOf(w.icon), desc: this.wxDesc, src: FREE_IP_WX_SRC
      }
      this.saveConf()
    },
    iconKeyOf(ico) {
      if (ico === ICO.sun) return 'sun'
      if (ico === ICO.moon) return 'moon'
      if (ico === ICO.bolt) return 'bolt'
      return 'cloud'
    },
    applyWxCache(c) {
      if (!c || c.src !== FREE_IP_WX_SRC) return
      this.wxTemp = c.temp || '--°'
      this._lat = c.lat
      this._lon = c.lon
      this._city = c.city || '--'
      this._cityKey = c.key || ''
      this._sid = c.sid || ''
      this._locSrc = c.src || ''
      this._wxTs = c.t
      if (c.icon) {
        // 新格式：desc/icon 已是文本
        this.wxDesc = c.desc || '--'
        this.wxIco = ICO[c.icon] || ICO.cloud
        this._windTxt = (c.wind && c.wind !== '-') ? c.wind : ''
      } else {
        // 旧格式（WMO 码）兼容
        const code = c.code
        this.wxDesc = WX_DESC[code] !== undefined ? WX_DESC[code] : '--'
        this.wxIco = this.wxIcoFor(code, c.day)
        this._windTxt = (c.wind !== '-') ? '风' + Math.round(num(c.wind)) + 'km/h' : ''
      }
      const windPart = this._windTxt ? ' · ' + this._windTxt : ''
      this.wxHiLo = '↑' + (c.hi === '-' ? '--' : c.hi) + '° ↓' + (c.lo === '-' ? '--' : c.lo) + '°' + windPart
      this.wxArea = c.city || '--'
      this.wxState = 'ok'
    },
    weatherCacheFresh() {
      const age = Date.now() - (Number(this._wxTs) || 0)
      return !!(this._wxCache && this._wxCache.src === FREE_IP_WX_SRC && age >= 0 && age < WX_CACHE_TTL)
    },
    weatherCacheTime() {
      if (!this._wxTs) return ''
      const d = new Date(this._wxTs)
      return pad2(d.getHours()) + ':' + pad2(d.getMinutes())
    },
    startWeather(silent) {
      if (!this._prefsLoaded) { this._weatherRequested = true; return Promise.resolve(false) }
      if (this._wxBusy) return Promise.resolve(false)
      if (this.weatherCacheFresh()) {
        if (this.wxState !== 'ok') this.applyWxCache(this._wxCache)
        return Promise.resolve(true)
      }
      this._wxBusy = true
      const self = this
      const hasCachedDisplay = !!(this._wxCache && this._wxCache.src === FREE_IP_WX_SRC && this._wxTs)
      if (!hasCachedDisplay) {
        this.wxState = 'locating'
        this.wxArea = '正在获取网络位置…'
        this.wxTemp = '--°'
        this.wxDesc = '--'
        this.wxIco = ICO.cloud
        this.wxHiLo = '↑--° ↓--°'
      }
      const fixSrc = this.locateFreeIp()
      fixSrc.then((fix) => {
        if (!hasCachedDisplay) {
          self.wxState = 'weather'
          self.wxArea = fix.city + ' · 获取天气…'
        }
        return self.fetchWeather(fix).then((w) => self.applyWxData(fix, w))
      }).catch((e) => {
        self._forceLocate = false
        // 网络更新失败时保留已保存的天气，不用失败响应覆盖本地缓存。
        if (hasCachedDisplay) {
          self.applyWxCache(self._wxCache)
          if (!silent) self.toastMsg('天气更新失败，继续使用缓存')
        } else {
          self.wxState = 'fail'
          const msg = e && e.message ? String(e.message) : ''
          self.wxArea = /timeout|超时/i.test(msg) ? '定位超时' : '网络定位暂不可用'
        }
      }).then(() => { self._wxBusy = false })
      return Promise.resolve(true)
    },
    manualWx() {
      if (this.weatherCacheFresh()) {
        this.toastMsg('天气已缓存 ' + this.weatherCacheTime() + '，有效期 90 分钟')
        return
      }
      if (this._wxBusy) { this.toastMsg('正在获取中…'); return }
      this.startWeather(false)
      this.toastMsg('正在更新免费网络定位与天气…')
    },

    /* ---------- 动效：16ms 缓动 ---------- */
    tween(key, to, ms) {
      const from = this.a[key]
      if (from === to && to !== 0) return
      const step = 16
      const n = Math.max(1, Math.round(ms / step))
      let i = 0
      const self = this
      if (this['_tw_' + key]) clearInterval(this['_tw_' + key])
      this['_tw_' + key] = setInterval(() => {
        i++
        const p = i / n
        const e = 1 - Math.pow(1 - p, 3)
        self.a[key] = from + (to - from) * e
        if (i >= n) {
          clearInterval(self['_tw_' + key])
          self['_tw_' + key] = 0
          self.a[key] = to
        }
      }, step)
    },

    revive() {
      if (this['_tw_out']) { clearInterval(this['_tw_out']); this['_tw_out'] = 0 }
      if (this['_tw_fade']) { clearInterval(this['_tw_fade']); this['_tw_fade'] = 0 }
      this.cancelClose()
      const keepPad = !!this.padOpen
      const savedDigits = keepPad && Array.isArray(this.pad) ? this.pad.slice(0, 4) : []
      const savedAction = keepPad ? this.padAction : ''
      const savedMsg = keepPad ? this.padMsg : ''
      this.a.out = 0
      // 键盘跨后台保留时直接全量显示；其余情况归 0 —— 回前台后首次开面板同样有淡入动画
      this.a.fade = keepPad ? 1 : 0
      // 预告卡回前台重新评估（主界面且仍在响铃前 5 分钟窗口内则渐显）
      if (this._tw_up) { clearInterval(this._tw_up); this._tw_up = 0 }
      this.a.up = 0
      // 响铃悬浮窗：回前台复位，仍在响铃则由 onShow 的 syncAlarmCard 重新渐显
      if (this._tw_alarm) { clearInterval(this._tw_alarm); this._tw_alarm = 0 }
      this.a.alarm = 0
      this.alarmCardOn = false
      this.upcard = null
      this.padOpen = keepPad
      this.setOpen = false
      this.wallOpen = false
      this.pad = savedDigits
      this.padAction = savedAction
      this.padMsg = savedMsg
      this.settingPass = keepPad && savedAction === 'set'
      if (this.wheelOpen) {
        this.wheelOpen = false
        if (this._whFromTool) {
          this._whFromTool = false
          this.toolOpen = true
        }
      }
      if (this.weatherOpen) { this.weatherOpen = false }
      this.updateUpcard()
    },

    /* ---------- 动态样式 ---------- */
    clockWrapStyle() {
      // 上滑跟手：时钟区随手指上移并轻微淡出；面板打开时保持复位
      const f = this.followY
      return Object.assign({}, this.st.clockWrap, {
        transform: 'translateY(' + (-f) + 'px)',
        opacity: Math.max(0, 1 - f / 240)
      })
    },
    wallTopStyle() {
      return Object.assign({}, this.st.wall, { opacity: this.a.wall })
    },
    toastStyle() {
      const a2 = this.a.toast
      return Object.assign({}, this.st.toast, {
        opacity: a2,
        bottom: Math.round(40 + 12 * (1 - a2) * (DEVICE.VH / 280)) + 'px'
      })
    },
    /* ---------- 按钮按压缩放：按下平滑缩小、松手平滑弹回 ---------- */
    // 引擎无 CSS transition，复用 tween 的 16ms 补间；单指操作 → 全局共用一个 scale 值即可。
    // 松手后 _pressAnim 继续挂着该 id，等 130ms 放大补间跑完才卸下缩放（不会瞬间跳回 1）。
    pressDown(id) {
      if (this.pressedId && this.pressedId !== id) { this.pressedId = ''; this._pressAnim = '' }
      this.pressedId = id
      this._pressAt = Date.now()
      this.tween('press', 0.9, 90)
    },
    pressUp() {
      const id = this.pressedId
      if (!id) return
      this.pressedId = ''
      this._pressAnim = id
      this.tween('press', 1, 130)
      const self = this
      if (this._pressTo) clearTimeout(this._pressTo)
      this._pressTo = setTimeout(() => {
        self._pressTo = 0
        if (self._pressAnim === id) self._pressAnim = ''
      }, 170)
    },
    pressOn(id) { return this.pressedId === id || this._pressAnim === id },
    // 任何静态/动态样式包一层即得按压缩放；未按下时原样返回（不触发重渲染）
    btnPressStyle(base, id) {
      return this.pressOn(id)
        ? Object.assign({}, base, { transform: 'scale(' + (Math.round(this.a.press * 1000) / 1000) + ')' })
        : base
    },
    padKeyStyle(k) {
      return this.btnPressStyle(this.pressedKey === k ? this.st.padKeyOn : this.st.padKey, 'pk' + k)
    },
    padTouch(k) { this.pressedKey = k; this.pressDown('pk' + k) },
    padUntouch() { this.pressedKey = ''; this.pressUp() },
    tabStyle(key) {
      return Object.assign({}, this.toolTab === key ? this.st.ktTabOn : this.st.ktTabOff)
    },
    tabTxtStyle(key) {
      return Object.assign({}, this.toolTab === key ? this.st.ktTabTxtOn : this.st.ktTabTxtOff)
    },
    lockStyle() {
      return Object.assign({}, this.st.lock, { opacity: 1 - this.a.out * 0.9 })
    },
    scrimStyle() {
      const on = this.setOpen || this.wallOpen || this.toolOpen || this.ringOpen
        || this.securityOpen || this.sponsorOpen || this.weatherOpen || this.wheelOpen
      if (!on) {
        return Object.assign({}, this.st.panelBlank, { width: '0px', height: '0px', opacity: '0' })
      }
      // 引擎不支持 CSS transition：底衬透明度随面板一起由 tween 补间（淡入淡出同步）
      return Object.assign({}, this.st.panelBlank, { opacity: String(Math.round(0.45 * this.a.fade * 100) / 100) })
    },
    // 面板淡入：与解锁动画同一 tween 机制（16ms setInterval 改样式，引擎已验证的动画路径）。
    // 每次打开/切换面板都先归零再补间到 1 —— 上一块面板遗留的透明度不会让动画被跳过（tween 同值早退）。
    startFade() {
      this.a.fade = 0
      this.tween('fade', 1, 170)
    },
    // 面板淡出：补间到 0 后才真正卸载（卸载瞬时、时机收在补间完成点，不留半透明残影层）
    fadeOutClose(fn) {
      const self = this
      this.cancelClose()
      if (!this.anyPanelOpen) { fn(); return }
      this._closeFn = fn
      this.tween('fade', 0, 150)
      this._closeTo = setTimeout(() => {
        self._closeTo = 0
        const f = self._closeFn
        self._closeFn = null
        if (f) f()
        // 全部面板已卸载：停掉补间并把透明度归 0，下一次打开从全透明淡入
        if (!self.anyPanelOpen) {
          if (self._tw_fade) { clearInterval(self._tw_fade); self._tw_fade = 0 }
          self.a.fade = 0
          // 面板全关回到主界面：预告卡（若仍处于响铃前 5 分钟窗口）渐显回来；
          // 响铃中则响铃悬浮窗同样渐显回来
          self.updateUpcard()
          self.syncAlarmCard()
        }
      }, 170)
    },
    // 取消未决的淡出卸载（面板间快速切换时先撤销，再由新面板接管透明度）
    cancelClose() {
      if (this._closeTo) { clearTimeout(this._closeTo); this._closeTo = 0 }
      this._closeFn = null
    },
    panelFade() {
      return Object.assign({}, this.st.panel, { opacity: this.a.fade })
    },
    padFade() {
      return Object.assign({}, this.st.pad, { opacity: this.a.fade })
    },
    // 激活层：整体透明度（成功后淡出）；转圈每 50ms 一步
    regCoverStyle() {
      return Object.assign({}, this.st.regBg, { opacity: this.regCover })
    },
    regSpinStyle() {
      return Object.assign({}, this.st.regSpin, { transform: 'rotate(' + this.regSpin + 'deg)' })
    },
    sepStyle() {
      const b = 0.5 + 0.5 * Math.sin(this.t / 0.57)
      return Object.assign({}, this.st.timeSep, { opacity: 0.35 + 0.5 * b })
    },
    hintDotStyle(i) {
      const b = 0.5 + 0.5 * Math.sin(this.t * 1.6 - i * 0.5)
      return Object.assign({}, this.st.hintDot, { opacity: 0.18 + 0.6 * b })
    },
    wxIcoStyle() {
      const dim = this.wxState === 'ok' ? '0.9' : '0.45'
      return Object.assign({}, this.st.wxIco, { opacity: dim })
    },
    padDotStyle(i) {
      const on = this.pad.length > i
      return Object.assign({}, this.st.padDot, { backgroundColor: on ? '#FFFFFF' : 'rgba(255,255,255,0.10)' })
    },
    cellStyle(kind, key) {
      return this.st.cell
    },
    isWallOn(kind, key) {
      return this.wallKey === key
    },
    chooseWall(it) {
      if (!it) return
      if (it.kind === 'user') {
        const p = this.userPics.find((x) => x.key === it.key)
        if (p) this.applyUserPhoto(p)
        return
      }
      this.applyBuiltin(it.key)
    },

    /* ---------- 交互 ---------- */
    noop() {},
    onScrim() {
      if (this.wheelOpen) { this.closeWheel(); return }
      if (this.padOpen) { this.closePad(); return }
      if (this.ringOpen) { this.closeRingPanel(); return }
      if (this.toolOpen) { this.closeToolPanel(); return }
      if (this.wallOpen) { this.closeWallPanel(); return }
      if (this.securityOpen) { this.closeSecurityPanel(); return }
      if (this.sponsorOpen) { this.closeSponsorPanel(); return }
      if (this.weatherOpen) { this.closeWeatherPanel(); return }
      if (this.setOpen) this.closeSettings()
    },
    tryUnlock() {
      if (this.done) return
      if (!this.prefsReady) { this.toastMsg('正在载入…'); return }
      if (this.lockOn) { this.openPad('输入 4 位密码'); return }
      this.unlock()
    },
    // 上滑解锁：轻触不再解锁（防误触/防"碰一下就出去"），只给提示
    onTap() { this.toastMsg('上滑解锁') },
    swipeUnlock() { this.tryUnlock() },
    point(e) {
      const d = (e && e.data) || e || {}
      if (typeof d.clientX === 'number') return { x: d.clientX, y: d.clientY, ok: true }
      if (typeof d.x === 'number') return { x: d.x, y: d.y, ok: true }
      if (typeof d.pageX === 'number') return { x: d.pageX, y: d.pageY, ok: true }
      const ts = d.changedTouches || d.touches
      if (ts && ts.length && typeof ts[0].clientX === 'number') return { x: ts[0].clientX, y: ts[0].clientY || 0, ok: true }
      if (ts && ts.length && typeof ts[0].x === 'number') return { x: ts[0].x, y: ts[0].y || 0, ok: true }
      return { x: 0, y: 0, ok: false }   // 真机触摸事件常不带坐标：ok=false
    },
    tpStart(e) {
      const p = this.point(e)
      this._sy = p.y
      this._sx = p.x
      this._moved = false
      this._sok = p.ok
      this._t0 = (e && e.timestamp) || Date.now()
    },
    tpMove(e) {
      const p = this.point(e)
      if (p.ok) {
        const dy = (this._sy || 0) - p.y
        if (Math.abs(dy) > 4 || Math.abs((this._sx || 0) - p.x) > 4) this._moved = true
        // 无密码时上滑跟手：时钟区被手指"带起来"，松手回弹（平滑位移）
        if (dy > 4 && !this.lockOn && !this.done) {
          const want = Math.min(110, Math.max(0, dy * 0.55))
          if (Math.abs(want - this.followY) > 3) this.followY = Math.round(want)
        }
      } else {
        // 真机坐标不可读：有 touchmove 即视为滑动
        this._moved = true
      }
    },
    tpEnd(e) {
      const p = this.point(e)
      const dur = ((e && e.timestamp) || Date.now()) - (this._t0 || 0)
      let swiped = false
      if (p.ok && this._sok) {
        // 起止坐标都可读：竖向主导的上滑才解锁
        const dy = (this._sy || 0) - p.y
        const dx = Math.abs((this._sx || 0) - p.x)
        if ((this._moved && dy > 40 && dy > dx * 1.2) || dy >= 60) swiped = true
      } else if (this._moved && dur > 90) {
        // 坐标不可读（真机）：移动过且非瞬时点击 → 解锁
        swiped = true
      }
      this._sy = 0
      this._sx = 0
      this._moved = false
      this._sok = false
      this._t0 = 0
      if (this.followY > 0) this.animFollow(0, 180)   // 松手平滑回弹
      if (swiped) this.swipeUnlock()
    },
    // followY 的轻量缓动（16ms 步进，三次缓出）
    animFollow(to, ms) {
      if (this._fwTo) clearInterval(this._fwTo)
      const from = this.followY
      const n = Math.max(1, Math.round(ms / 16))
      let i = 0
      const self = this
      this._fwTo = setInterval(() => {
        i++
        const pr = i / n
        const e2 = 1 - Math.pow(1 - pr, 3)
        self.followY = Math.round(from + (to - from) * e2)
        if (i >= n) { clearInterval(self._fwTo); self._fwTo = 0; self.followY = to }
      }, 16)
    },

    armLock() {
      if (this.regState !== 'ok') return
      const cmd = 'if command -v evtest >/dev/null 2>&1; then '
        + 'pidof evtest >/dev/null 2>&1 || { setsid sh -c "exec evtest --grab /dev/input/event3 </dev/zero >/dev/null 2>&1" >/dev/null 2>&1 & }; fi; '
        + ': > /tmp/.Capture_not_enable 2>/dev/null; echo ARMED'
      this.sx(cmd)
    },

    unlock() {
      if (this.done) return
      this.done = true
      this._unlocked = true
      // 解锁时整页走 a.out 淡出：面板卸载瞬时完成，取消一切未决的淡出/补间
      this.cancelClose()
      if (this._tw_fade) { clearInterval(this._tw_fade); this._tw_fade = 0 }
      this.a.fade = 0
      this.padOpen = false
      this._padSessionAction = ''
      this.setOpen = false
      this.wallOpen = false
      this.toolOpen = false
      this.ringOpen = false
      this.wheelOpen = false
      this.weatherOpen = false
      this.followY = 0
      this.hidFlag = false
      // 解锁让位厂商桌面：预告悬浮卡一并隐藏（主界面之外不显示任何悬浮窗）
      this.updateUpcard()
      this.stopGuard()
      this.setCapOcr(false)
      if (this._bounce) { clearTimeout(this._bounce); this._bounce = 0 }
      this.tween('out', 1, 320)
      this.sx('mkdir -p ' + this.WD() + '; echo 0 > ' + this.WD() + '/state; killall evtest 2>/dev/null; rm -f /tmp/.Capture_not_enable')
      this._unlockAt = Date.now()
      const self = this
      this._leftFg = false
      this._vhTry = 0
      this._vhDead = 0
      setTimeout(() => {
        self.stopLoops()
        self.sx(self.shT(CLI + ' start ' + VENDOR + ' index', 6))
        const vhWatch = () => {
          if (!self._unlocked) return
          if (self._leftFg) { self._homeTry = 0; return }
          self.vendorAlive().then((ok) => {
            if (!self._unlocked || self._leftFg) { self._homeTry = 0; return }
            self._vhTry++
            self._vhDead = ok ? 0 : self._vhDead + 1
            // 没起来就补拉：引擎忙时第一次 start 可能被 6s 超时掐掉，
            // 补拉到位前不重新上锁
            if (!ok && (self._vhDead === 1 || self._vhDead % 3 === 0)) {
              self.sx(self.shT(CLI + ' start ' + VENDOR + ' index', 6))
            }
            if (self._vhTry < 12 && (ok || self._vhDead < 6)) { setTimeout(vhWatch, 1200); return }
            self._homeTry = (self._homeTry || 0) + 1
            if (self._homeTry >= 3) {
              self.done = true
              self.toastMsg('厂商桌面启动失败，请长按电源键重启')
              return
            }
            self._unlocked = false
            self.done = false
            self.revive()
            self.startTick()
            self.startClock()
            self.startMem()
            self.startWxTimer()
            self.startGuard()
            self.sx('echo 1 > ' + self.WD() + '/state')
          })
        }
        setTimeout(vhWatch, 2000)
      }, 340)
    },
    vendorAlive() {
      const p = this.sx(this.shT(CLI + ' memoryApp 2>/dev/null | grep -q "App(' + VENDOR + ')" && echo VA || echo VN', 5))
      if (!p || !p.then) return Promise.resolve(true)
      return p.then((out) => ('' + (out || '')).indexOf('VA') >= 0).catch(() => true)
    },
    hookProbe() {
      const pat = '"/userdisk/[A-Za-z0-9_/.-]+[.]sh"'
      const grab = 'grep -ohE ' + pat
      if (!IS_S7) {
        return 'hk=$(' + grab + ' /etc/init.d/S99_run_test_scripts 2>/dev/null | head -n 1); '
          + '[ -n "$hk" ] || hk=$(' + grab + ' /etc/init.d/S* 2>/dev/null | head -n 1); '
          + '[ -n "$hk" ] || hk=/userdisk/skip_re/skip_login.sh; '
      }
      return 'hk=$(' + grab + ' /etc/init.d/S99* 2>/dev/null | head -n 1); '
        + '[ -n "$hk" ] || hk=$(' + grab + ' /etc/init.d/S* 2>/dev/null | head -n 1); '
        + '[ -n "$hk" ] || hk=$(' + grab + ' /etc/rcS.d/S* 2>/dev/null | head -n 1); '
        + '[ -n "$hk" ] || hk=""; '
    },
    ensureHook() {
      const self = this
      const cmd = this.hookProbe()
        + '[ -f ' + this.WD() + '/x7os.sh ]'
        + ' && grep -q "X7OSVER=' + GUARD_VER + '" ' + this.WD() + '/x7os.sh'
        + ' && grep -q "APPID=' + this.appid + '" ' + this.WD() + '/x7os.sh'
        + ' && grep -q X7OS-GUARD "$hk"'
        + ' && echo "HAVED $hk" || echo "MISS $hk"'
      const p = this.sx(this.shT(cmd, 5))
      if (!p || !p.then) return Promise.resolve(false)
      return p.then((out) => {
        if (('' + (out || '')).indexOf('HAVED') >= 0) return true
        return self.genAutostart(true)
      }).catch(() => false)
    },
    bootGuard() {
      const self = this
      const F = this.WD() + '/boots'
      const cmd = 'mkdir -p ' + this.WD() + '; W=' + this.WD() + '; '
        + 'u=$(cut -d" " -f1 /proc/uptime); echo "$u" >> ' + F
        + '; n=$(wc -l < ' + F + ' 2>/dev/null); case "$n" in ""|*[!0-9]*) n=0;; esac; '
        + 'g=$(cat ' + this.WD() + '/giveups 2>/dev/null); case "$g" in ""|*[!0-9]*) g=0;; esac; '
        + 'echo "n=$n g=$g"; echo ---; '
        + '[ -f ' + this.WD() + '/nohome ] && echo NH || echo OK'
      const p = this.sx(this.shT(cmd, 6))
      if (!p || !p.then) return
      return p.then((out) => {
        const txt = '' + (out || '')
        const parts = txt.split('---')
        const head = (parts[0] || '').trim()
        const mN = /n=(\d+)/.exec(head)
        const mG = /g=(\d+)/.exec(head)
        const boots = mN ? Number(mN[1]) : 0
        const giveups = mG ? Number(mG[1]) : 0
        if ((parts[1] || '').indexOf('NH') >= 0) {
          // shell 侧曾交还厂商，但页面现在跑起来了 → 给自愈机会
          if (giveups >= 3) {
            self._noHome = true
            self.toastMsg('接管多次失败，保持厂商桌面')
            setTimeout(() => { try { self.recoverHome() } catch (e) {} }, 600000)
            return
          }
          self._noHome = true
          setTimeout(() => { try { self.recoverHome() } catch (e) {} }, 120000)
          return
        }
        if (boots < 2) return
        // 活满 45s 写 live，下次开机据此把 short 归零
        setTimeout(() => { self.sx('touch ' + self.WD() + '/live') }, 45000)
        if (self._homeClaimed) return
        const delay = 75000
        setTimeout(() => {
          try { self.claimHome(true) } catch (e) {}
        }, delay)
      }).catch(() => {})
    },

    claimHome(silent) {
      if (this.regState !== 'ok') return
      if (this._noHome) return
      if (this._homeBusy) return
      this._homeBusy = true
      const self = this
      const DB = '/userdata/miniapp/data/mini_app/pkg/packages.json'
      const finish = () => { self._homeBusy = false }
      const PKGD = '/userdisk/secondary/miniapp/data/mini_app/pkg/' + this.appid
      const p = this.sx(this.shT('( [ -f ' + PKGD + '/a/app.js.bin ] || [ -f ' + PKGD + '/b/app.js.bin ] ) || { echo NOPKG; exit 0; }; sz=$(wc -c <' + DB + ' 2>/dev/null); echo SZ=$sz; cat ' + DB, 6))
      if (!p || !p.then) { finish(); return }
      p.then((out) => {
        const txt0 = '' + (out || '')
        if (txt0.indexOf('NOPKG') >= 0) { finish(); return }
        const i0 = txt0.indexOf('\n')
        const szm = i0 > 0 ? /SZ=(\d+)/.exec(txt0.slice(0, i0)) : null
        const dbsize = szm ? szm[1] : ''
        let j = null
        try { j = JSON.parse(i0 > 0 ? txt0.slice(i0 + 1) : txt0) } catch (e) { j = null }
        if (!j || !j.packages || !j.packages.length) { finish(); return }
        let changed = false
        let mine = null
        let vendorOk = false
        for (const it of j.packages) {
          if (it.appid === VENDOR) vendorOk = true
          if (it.appid === self.appid) {
            mine = it
            if (it.category !== 'HOME') { it.category = 'HOME'; changed = true }
          }
          if (it.appid === VENDOR && it.category === 'HOME') { it.category = 'X7VENDOR'; changed = true }
        }
        // 厂商桌面必须还在，否则把 HOME 抢过来就没人兜底了
        if (!mine || !vendorOk) { finish(); return }
        if (!changed) { self._homeClaimed = true; finish(); return }
        const data = JSON.stringify(j)
        // 只写库不杀进程：改动在下次开机由引擎读取生效
        const cmd = '[ -f ' + this.WD() + '/nohome ] && { echo NOHOME; exit 0; }; '
          + '[ "$(cat ' + this.WD() + '/lastboot 2>/dev/null)" = "fail" ] && { echo LASTFAIL; exit 0; }; '
          + (dbsize ? '[ "$(wc -c <' + DB + ' 2>/dev/null)" = "' + dbsize + '" ] || { echo DBCHANGED; exit 0; }; ' : '')
          + '[ -f ' + DB + '.x7bak ] || cp ' + DB + ' ' + DB + '.x7bak 2>/dev/null; '
          + 'cat > ' + DB + '.tmp << "X7HOMEEOF"\n' + data + '\nX7HOMEEOF\n'
          + 'mv ' + DB + '.tmp ' + DB + ' || { echo MOVEFAIL; exit 0; }; '
          + 'echo N=$(grep -o \'"category"\' ' + DB + ' | wc -l); echo PATCHED'
        const q = self.sx(cmd)
        if (!q || !q.then) { finish(); return }
        q.then((r) => {
          const txt = '' + (r || '')
          if (txt.indexOf('NOHOME') >= 0) { self._noHome = true; finish(); return }
          if (txt.indexOf('DBCHANGED') >= 0) { finish(); return }
          if (txt.indexOf('LASTFAIL') >= 0) { finish(); return }
          if (txt.indexOf('MOVEFAIL') >= 0) { finish(); return }
          // 写完数一遍条目数：少了说明写坏了（断电/并发），当次不算成功
          const nm = /N=(\d+)/.exec(txt)
          const ok = txt.indexOf('PATCHED') >= 0 && (!nm || +nm[1] === j.packages.length)
          if (ok) self._homeClaimed = true
          if (!silent && ok) self.toastMsg('已接管为系统桌面')
          finish()
        }).catch(() => { finish() })
      }).catch(() => { finish() })
    },

    restoreHome() {
      const self = this
      const DB = '/userdata/miniapp/data/mini_app/pkg/packages.json'
      const p = this.sx(this.shT('cat ' + DB, 6))
      if (!p || !p.then) return null
      return p.then((out) => {
        let j = null
        try { j = JSON.parse('' + (out || '')) } catch (e) { j = null }
        if (!j || !j.packages) return
        let changed = false
        for (const it of j.packages) {
          if (it.appid === self.appid && it.category === 'HOME') { it.category = ''; changed = true }
          if (it.appid === VENDOR && it.category === 'X7VENDOR') { it.category = 'HOME'; changed = true }
        }
        if (!changed) return
        const data = JSON.stringify(j)
        self.sx('cat > ' + DB + '.tmp << "X7HOMEEOF"\n' + data + '\nX7HOMEEOF\nmv ' + DB + '.tmp ' + DB + ' && echo RESTORED')
      }).catch(() => {})
    },

    recoverHome() {
      const self = this
      const W = this.WD()
      if (!this._noHome) return
      this._noHome = false
      const p = this.sx(this.shT('rm -f ' + W + '/nohome ' + W + '/short ' + W + '/live; sh ' + W + '/x7os.sh install 2>&1 | tail -n 3; echo RECOVERED', 15))
      if (!p || !p.then) { this._noHome = true; return }
      p.then((out) => {
        const txt = '' + (out || '')
        if (txt.indexOf('RECOVERED') < 0) { self._noHome = true; return }
        self._homeClaimed = false
        self.toastMsg('已恢复锁屏接管')
        setTimeout(() => { try { self.claimHome(true) } catch (e) {} }, 20000)
      }).catch(() => { self._noHome = true })
    },

    /* ---------- 键盘（只服务密码） ---------- */
    openPad(msg) {
      // 同一密码操作内重复打开只更新提示；切换操作才清空已输入数字
      const wasOpen = this.padOpen
      const sameSession = this.padOpen && this._padSessionAction === this.padAction
      if (!sameSession) this.pad = []
      this._padSessionAction = this.padAction
      this.padMsg = msg || ''
      this.cancelClose()
      this.setOpen = false
      this.wallOpen = false
      this.toolOpen = false
      this.ringOpen = false
      this.securityOpen = false
      this.sponsorOpen = false
      this.wheelOpen = false
      this.weatherOpen = false
      this.padOpen = true
      // 新挂载才走"归零再淡入"；键盘本来就开着（同会话再次调用）只把淡出中的透明度补回 1，不闪黑
      if (!wasOpen) this.startFade()
      else if (this.a.fade < 1) this.tween('fade', 1, 170)
    },
    closePad() {
      this.fadeOutClose(() => {
        this.padOpen = false
        this.settingPass = false
        this.padAction = ''
        this._padSessionAction = ''
      })
    },
    padPress(k) {
      if (k === '清') { this.pad = []; return }
      if (k === '删') { this.pad.pop(); return }
      if (this.pad.length >= 4) return
      this.pad.push(k)
      if (this.pad.length === 4) this.submitPad(this.pad.join(''))
    },
    submitPad(code) {
      // 时间类输入（闹钟/倒计时）已改用数字滚轮面板，键盘只处理密码
      if (this.padAction === 'set') { this.savePass(code); return }
      if (this.padAction === 'off') {
        if (code !== this.pass) { this.padWrong('密码错误'); return }
        this.lockOn = false
        this.pass = ''
        this.padAction = ''
        this.setCapOcr(false)
        this.saveConf()
        this.padMsg = '密码锁已取消'
        const self = this
        setTimeout(() => { self.closePad(); self.toastMsg('密码锁已取消') }, 500)
        return
      }
      if (this.padAction === 'chg') {
        if (code !== this.pass) { this.padWrong('密码错误'); return }
        this.pad = []
        this.padAction = 'set'
        this.padMsg = '输入新密码'
        return
      }
      this.checkPass(code)
    },
    padWrong(msg) {
      this.padMsg = msg
      this.pad = []
      const self = this
      setTimeout(() => {
        if (!self.padOpen) return
        if (self.padAction === 'off') self.padMsg = '输入当前密码以取消'
        else if (self.padAction === 'chg') self.padMsg = '输入当前密码'
        else if (self.padAction === 'set') self.padMsg = '设置 4 位密码'
        else self.padMsg = '输入 4 位密码'
      }, 1000)
    },
    checkPass(code) {
      if (code === this.pass) {
        this.unlock()
      } else {
        // 密码输错：数字自动清空（无需手动按"清"），1 秒后提示复位
        this.padWrong('密码错误')
      }
    },
    savePass(code) {
      this.pass = code
      this.lockOn = true
      this.settingPass = false
      this.padAction = ''
      this.setCapOcr(true)
      this.saveConf()
      this.sx('mkdir -p ' + this.WD() + '; echo 1 > ' + this.WD() + '/state')
      this.armLock()
      this.ensureHook()
      this.padMsg = '已开启密码锁'
      const self = this
      setTimeout(() => { self.closePad() }, 500)
    },

    openToolPanel() {
      this.cancelClose()
      this.toolTab = 'alarm'
      this.setOpen = false
      this.securityOpen = false
      this.sponsorOpen = false
      this.wheelOpen = false
      this.startFade()
      this.toolOpen = true
      if (this.toolTab === 'world') this.worldCompute()
    },
    closeToolPanel() {
      this.fadeOutClose(() => { this.toolOpen = false })
    },
    setToolTab(key) {
      this.toolTab = key
      if (key === 'world') this.worldCompute()
    },
    toolPlusStyle() {
      return Object.assign({}, this.st.ktClose, { opacity: this.toolTab === 'alarm' ? '1' : '0.35' })
    },
    onPlusTap() {
      if (this.toolTab === 'alarm') this.addAlarm()
    },
    fmtSw(ms) {
      const s10 = Math.floor(ms / 100)
      const ds = s10 % 10
      const sec = Math.floor(s10 / 10)
      return pad2(Math.floor(sec / 60)) + ':' + pad2(sec % 60) + '.' + ds
    },
    fmtCd(sec) {
      const m = Math.floor(sec / 60)
      return pad2(m) + ':' + pad2(sec % 60)
    },
    startTimer(which) {
      const self = this
      if (which === 'sw') {
        this._sw0 = Date.now()
        if (this._swT) clearInterval(this._swT)
        this._swT = setInterval(() => {
          self.swTxt = self.fmtSw(self.sw.acc + (Date.now() - self._sw0))
        }, 100)
      } else {
        if (this._cdT) clearInterval(this._cdT)
        this._cdT = setInterval(() => {
          self.cd.left -= 1
          if (self.cd.left <= 0) {
            self.cd.left = 0
            self.cd.run = false
            self.stopTimer('cd')
            self.cdTxt = '00:00'
            self.beepOnce()
            self.toastMsg('时间到！')
            return
          }
          self.cdTxt = self.fmtCd(self.cd.left)
        }, 1000)
      }
    },
    stopTimer(which) {
      if (which === 'sw') {
        if (this._swT) { clearInterval(this._swT); this._swT = 0 }
        this.sw.acc = this.sw.acc + (Date.now() - (this._sw0 || Date.now()))
      } else {
        if (this._cdT) { clearInterval(this._cdT); this._cdT = 0 }
      }
    },
    swToggle() {
      if (this.sw.run) {
        this.stopTimer('sw')
        this.sw.run = false
      } else {
        this.sw.run = true
        this.startTimer('sw')
      }
    },
    swReset() {
      this.stopTimer('sw')
      this.sw.run = false
      this.sw.acc = 0
      this.swTxt = '00:00.0'
    },
    cdToggle() {
      if (!this.cd.run && this.cd.left <= 0) { this.toastMsg('请先设定倒计时'); return }
      if (this.cd.run) {
        this.cd.run = false
        this.stopTimer('cd')
      } else {
        this.cd.run = true
        this.startTimer('cd')
      }
    },
    cdSet() {
      this.openWheel('cd')
    },
    cdReset() {
      this.stopTimer('cd')
      this.cd.run = false
      this.cd.left = 0
      this.cdTxt = '00:00'
    },

    nthSun(y, nth, month0) {
      const first = new Date(y, month0, 1)
      const skip = (7 - first.getDay()) % 7
      if (nth === 0) {
        const next = new Date(y, month0 + 1, 0)
        return new Date(y, month0, next.getDate() - ((next.getDay()) % 7))
      }
      return new Date(y, month0, 1 + skip + (nth - 1) * 7)
    },
    dstActive(rule, d) {
      const y = d.getFullYear()
      if (rule === 'us') {   // 3月第2个周日 ~ 11月第1个周日
        const a = this.nthSun(y, 2, 2), b = this.nthSun(y, 1, 10)
        return d >= a && d < b
      }
      if (rule === 'eu') {   // 3月最后一个周日 ~ 10月最后一个周日
        const a = this.nthSun(y, 0, 2), b = this.nthSun(y, 0, 9)
        return d >= a && d < b
      }
      if (rule === 'au') {   // 10月第1个周日 ~ 次年4月第1个周日（跨年）
        const a = this.nthSun(y, 1, 9), b = this.nthSun(y, 1, 3)
        return d >= a || d < b
      }
      return false
    },
    worldCompute() {
      const d = new Date()
      const devOff = -d.getTimezoneOffset()
      const rows = []
      const devDay = d.getDate()
      WORLD_TZ.forEach((c) => {
        let off = c[1] * 60
        if (c[2] && this.dstActive(c[2], d)) off += 60
        const t = new Date(d.getTime() + (off - devOff) * 60000)
        const dayDiff = t.getDate() - devDay
        rows.push({
          city: c[0],
          txt: pad2(t.getHours()) + ':' + pad2(t.getMinutes()),
          day: dayDiff === 0 ? '今天' : (dayDiff > 0 ? '明天 +' + dayDiff : '昨天 ' + dayDiff)
        })
      })
      this.worldRows = rows
    },

    /* ---------- 铃声面板 ---------- */
    openRingPanel() {
      this.cancelClose()
      this.setOpen = false
      this.securityOpen = false
      this.sponsorOpen = false
      this.startFade()
      this.ringOpen = true
      this.scanMusic()
    },
    closeRingPanel() {
      // 关面板顺带停掉还在试听的铃声
      if (this.previewKey) { this.previewKey = ''; this.stopRingSound() }
      this.fadeOutClose(() => { this.ringOpen = false })
    },
    scanMusic() {
      const self = this
      if (!this.Shell) return
      const p = this.sx('ls -1 ' + MUSIC_DIR + ' 2>/dev/null | head -16')
      if (!p || !p.then) return
      p.then((out) => {
        const names = ('' + (out || '')).split('\n')
          .map((x) => x.trim())
          .filter((x) => /\.(mp3|m4a|wav)$/i.test(x))
          .slice(0, 12)
        self.localMusic = names.map((nm) => ({ key: 'm:' + nm, name: nm.replace(/\.[^.]+$/, '') }))
      }).catch(() => {})
    },
    ringNameOf(key) {
      if (!key || key === '-') return RINGTONES[0].name
      if (key.indexOf('m:') === 0) return key.substring(2).replace(/\.[^.]+$/, '')
      const r = RINGTONES.find((x) => x.key === key)
      return r ? r.name : RINGTONES[0].name
    },
    applyRing(key) {
      // 换铃声前先停掉还在试听的铃声
      if (this.previewKey) { this.previewKey = ''; this.stopRingSound() }
      this.ringKey = key
      this.ringName = this.ringNameOf(key)
      this.saveConf()
      this.toastMsg('闹钟铃声  ' + this.ringName)
    },

    /* ---------- 设置面板 ---------- */
    openSettings() {
      this.cancelClose()
      this.startFade()
      this.setOpen = true
      this.securityOpen = false
      this.sponsorOpen = false
    },
    closeSettings() {
      this.fadeOutClose(() => { this.setOpen = false })
    },
    openSettingItem(key) {
      if (key === 'wall') { this.openWallPanel(); return }
      if (key === 'alarm') { this.openToolPanel(); return }
      if (key === 'ring') { this.openRingPanel(); return }
      if (key === 'weather') { this.openWeatherPanel(); return }
      if (key === 'security') { this.setOpen = false; this.startFade(); this.securityOpen = true; return }
      if (key === 'sponsor') { this.setOpen = false; this.startFade(); this.sponsorOpen = true; this.copySponsorQr(); return }
    },

    openWeatherPanel() {
      this.cancelClose()
      this.setOpen = false
      this.securityOpen = false
      this.sponsorOpen = false
      this.startFade()
      this.weatherOpen = true
    },
    closeWeatherPanel() {
      this.fadeOutClose(() => { this.weatherOpen = false })
    },
    closeSecurityPanel() {
      this.fadeOutClose(() => { this.securityOpen = false })
    },
    closeSponsorPanel() {
      this.fadeOutClose(() => { this.sponsorOpen = false })
    },
    toggleLock() {
      if (this.lockOn) {
        // 关闭密码锁必须先验证当前密码，否则拿到设备的人可以随手关掉
        this.padAction = 'off'
        this.setOpen = false
        this.openPad('输入当前密码以取消')
      } else {
        this.padAction = 'set'
        this.setOpen = false
        this.openPad('设置 4 位密码')
      }
    },
    cancelLock() {
      if (!this.lockOn) { this.toastMsg('当前未开启密码锁'); return }
      this.padAction = 'off'
      this.setOpen = false
      this.openPad('输入当前密码以取消')
    },
    beginPass() {
      if (!this.lockOn) { this.toastMsg('请先开启密码锁'); return }
      this.padAction = 'chg'
      this.setOpen = false
      this.openPad('输入当前密码')
    },
    /* ---------- 闹钟 / 铃声 ---------- */
    sq(v) {
      return "'" + ('' + v).replace(/'/g, "'\\''") + "'"
    },
    resolveBuiltinRing(key, rel) {
      const self = this
      if (this._ringFile && this._ringFile.key === key) return Promise.resolve(this._ringFile.path)
      const roots = ['/userdisk/secondary/miniapp/data/mini_app/pkg', '/userdata/miniapp/data/mini_app/pkg']
      let chain = Promise.resolve(null)
      roots.forEach((r) => {
        ['a', 'b'].forEach((sl) => {
          chain = chain.then((found) => {
            if (found) return found
            const abs = r + '/' + self.appid + '/' + sl + '/' + rel
            const dst = self.WD() + '/ring_' + key + '.mp3'
            return new Promise((res) => {
              const p2 = self.sx('[ -f ' + abs + ' ] && { mkdir -p ' + self.WD() + '; cp -f ' + abs + ' ' + dst + '; echo ' + dst + '; } || echo NO')
              if (!p2 || !p2.then) { res(null); return }
              p2.then((out) => {
                const t = ('' + (out || '')).trim()
                res(t.indexOf('NO') >= 0 || t.indexOf('/ring_') < 0 ? null : t)
              }).catch(() => res(null))
            })
          })
        })
      })
      return chain.then((found) => {
        if (found) self._ringFile = { key: key, path: found }
        return found
      })
    },
    ringPathOf(key) {
      const self = this
      if (!key || key === '-') key = 'r1'
      if (key.indexOf('m:') === 0) {
        const nm = key.substring(2)
        return Promise.resolve(MUSIC_DIR + '/' + nm)
      }
      const r = RINGTONES.find((x) => x.key === key)
      if (!r) return Promise.resolve(null)
      return self.resolveBuiltinRing(key, r.src)
    },
    // 设备文档的播放链：ffmpeg 解码成 WAV 由 aplay 播放（干净解码，不走年久失修的 mp3 直放），
    // 一个都没有时回退 <video>（VideoElmApi：setSrc/play/stop）。探测一次性缓存。
    ensureAudio() {
      if (this._audioP) return this._audioP
      const self = this
      // 先把 ringplay.sh 写好（幂等、sh -n 校验后原子落盘），再探测播放器；
      // 探测完成前任何播放请求都在这条 Promise 后面排队
      const wp = this.ensureRingPlay()
      const wfin = (wp && wp.then) ? wp.catch(() => {}) : Promise.resolve()
      this._audioP = wfin.then(() => new Promise((resolve) => {
        const p = self.sx('for c in aplay mp3play mp3player madplay mpg123; do command -v $c >/dev/null 2>&1 && echo P:$c; done; echo END')
        if (p && p.then) {
          p.then((out) => {
            self._ringPlayer = ('' + (out || '')).indexOf('P:') >= 0
            resolve()
          }).catch(() => { self._ringPlayer = false; resolve() })
        } else {
          self._ringPlayer = false
          resolve()
        }
      }))
      return this._audioP
    },
    // 铃声时长（秒）：ffmpeg 探测一次并缓存，失败按 10s 兜底
    ringDurationOf(path) {
      const self = this
      if (this._durCache && this._durCache[path]) return Promise.resolve(this._durCache[path])
      return new Promise((resolve) => {
        const p = this.sx(this.shT('command -v ffmpeg >/dev/null 2>&1 && ffmpeg -i ' + self.sq(path) + ' 2>&1 | grep -m1 Duration || echo DNONE', 6))
        if (!p || !p.then) { resolve(10); return }
        p.then((out) => {
          const m = /Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)/.exec('' + (out || ''))
          let d = 10
          if (m) d = Math.max(1, Number(m[1]) * 3600 + Number(m[2]) * 60 + parseFloat(m[3]))
          if (!self._durCache) self._durCache = {}
          self._durCache[path] = d
          resolve(d)
        }).catch(() => resolve(10))
      })
    },
    // shell 播放：ringplay.sh start <file> <once|loop>；脚本内自带 播完→1s→重播 与 60s 封顶
    ringShellStart(path, loop) {
      if (!this._ringPlayer) return false
      this.sx('rm -f ' + this.sq(this.WD() + '/ringstop') + '; setsid sh ' + this.sq(this.WD() + '/ringplay.sh')
        + ' start ' + this.sq(path) + ' ' + (loop ? 'loop' : 'once') + ' >/dev/null 2>&1 &')
      this._ringMode = 'sh'
      return true
    },
    // <video> 兜底（VideoElmApi：setSrc/play/stop）：首次使用才挂载，避免开机路径引入未实测组件
    ringVideoPlay(path, cb) {
      const self = this
      const go = () => {
        const v = self.$refs && self.$refs.ringVid
        if (!v || typeof v.setSrc !== 'function' || typeof v.play !== 'function') { cb(false); return }
        try {
          v.setSrc('file://' + path)
          v.play()
          self._ringMode = 'vid'
          cb(true)
        } catch (e) { cb(false) }
      }
      if (this.ringVidOn) { go(); return }
      this.ringVidOn = true
      setTimeout(() => { if (self.ringVidOn) go(); else cb(false) }, 60)
    },
    ringVideoStop() {
      const v = this.$refs && this.$refs.ringVid
      if (v && typeof v.stop === 'function') { try { v.stop() } catch (e) {} }
      else if (v && typeof v.pause === 'function') { try { v.pause() } catch (e) {} }
    },
    // 闹钟铃声循环：播放 → 播放完成 → 等 1s → 从头重播，响满 60s 强制结束
    // shell 播放链在脚本内完成这个循环；<video> 兜底链在 JS 里按时长排程
    playRingLoop() {
      const self = this
      this.stopRingSound()
      const seq = this._ringSeq
      this._ringT0 = Date.now()
      if (this._ringCap) clearTimeout(this._ringCap)
      this._ringCap = setTimeout(() => { if (self.alarmFiring) self.stopAlarm(); else self.stopRingSound() }, 60000)
      this.ensureAudio().then(() => {
        if (self._ringSeq !== seq) return
        self.ringPathOf(self.ringKey).then((path) => {
          if (!path || self._ringSeq !== seq) return
          if (self.ringShellStart(path, true)) return
          self.ringVideoPlay(path, (ok) => {
            if (ok && self._ringSeq === seq) self.ringLoopVideo(path, seq)
          })
        }).catch(() => {})
      })
    },
    // <video> 模式的循环：播完 → 等 1s → 重播；到 60s 强制结束
    ringLoopVideo(path, seq) {
      const self = this
      if (self._ringSeq !== seq) return
      if (Date.now() - (self._ringT0 || Date.now()) >= 60000) { self.stopRingSound(); return }
      self.ringVideoPlay(path, () => {})
      self.ringDurationOf(path).then((dur) => {
        if (self._ringSeq !== seq) return
        if (self._ringReTo) clearTimeout(self._ringReTo)
        self._ringReTo = setTimeout(() => { self.ringLoopVideo(path, seq) }, Math.round(dur * 1000) + 1000)
      }).catch(() => {})
    },
    stopRingSound() {
      this._ringSeq = (this._ringSeq || 0) + 1
      if (this._ringReTo) { clearTimeout(this._ringReTo); this._ringReTo = 0 }
      if (this._ringMode === 'sh') {
        const rs = this.sq(this.WD() + '/ringplay.sh')
        this.sx('[ -f ' + rs + ' ] && sh ' + rs + ' stop || true')
      } else if (this._ringMode === 'vid') this.ringVideoStop()
      this._ringMode = ''
      if (this._ringCap) { clearTimeout(this._ringCap); this._ringCap = 0 }
    },
    // 试听：单次播放；再点一次停止；切歌直接换
    previewRing(key) {
      const self = this
      if (this.previewKey === key) { this.previewKey = ''; this.stopRingSound(); return }
      this.stopRingSound()
      const seq = this._ringSeq
      this.previewKey = key
      this.ensureAudio().then(() => {
        if (self._ringSeq !== seq) return
        self.ringPathOf(key).then((path) => {
          if (!path) { self.toastMsg('铃声文件不存在'); if (self.previewKey === key) self.previewKey = ''; return }
          if (self._ringSeq !== seq) return
          const done = () => {
            self.ringDurationOf(path).then((dur) => {
              if (self._ringSeq !== seq) return
              if (self._pvTo) clearTimeout(self._pvTo)
              self._pvTo = setTimeout(() => {
                if (self._ringSeq !== seq) return
                self.stopRingSound()
                if (self.previewKey === key) self.previewKey = ''
              }, Math.max(2000, Math.round(dur * 1000) + 1200))
            }).catch(() => {})
          }
          if (self.ringShellStart(path, false)) { done(); return }
          self.ringVideoPlay(path, (ok) => {
            if (!ok) { self.toastMsg('设备上没有可用的播放器'); if (self.previewKey === key) self.previewKey = ''; return }
            done()
          })
        }).catch(() => {})
      })
    },
    // 倒计时到点：响一遍选中的铃声（单次播放，播完自停）
    beepOnce() {
      const self = this
      this.ensureAudio().then(() => {
        self.ringPathOf(self.ringKey).then((path) => {
          if (!path) return
          if (self.ringShellStart(path, false)) return
          self.ringVideoPlay(path, () => {})
        }).catch(() => {})
      })
    },
    alarmCheck() {
      // 激活完成前不响铃不弹卡
      if (this.regState !== 'ok') return
      // 自愈：shell 请求不落定时 busy/pending 会永久滞留（响铃只出声不弹卡）。
      // poll 卡死 5s 复位；部署卡死 60s 复位并退回 JS 兜底路径。
      const nowMs = Date.now()
      if (this._alarmPollBusy && nowMs - (this._pollT0 || 0) > 5000) this._alarmPollBusy = false
      if (this._alarmDaemonPending && nowMs - (this._daemonT0 || 0) > 60000) {
        this._alarmDaemonPending = false
        this._alarmDaemonReady = false
      }
      if (this._alarmDaemonPending) return
      // trigger 轮询不看本会话 ready 位：守护是独立进程，上个会话起的照样响铃写 trigger
      this.checkExternalAlarm()
      if (this.alarmFiring) return
      const d = new Date()
      const key = pad2(d.getHours()) + ':' + pad2(d.getMinutes())
      const day = d.getFullYear() + '-' + (d.getMonth() + 1) + '-' + d.getDate()
      const epMin = Math.floor(Date.now() / 60000)
      let hit = null
      if (this._snoozeAt && epMin >= this._snoozeAt) {
        this._snoozeAt = 0
        hit = { t: key, on: true, snooze: true }
      } else if (this._firedKey !== key + '|' + day) {
        hit = this.alarms.find((a) => a.on && a.t === key) || null
      }
      if (!hit) return
      this._firedKey = key + '|' + day
      this.alarmFiring = hit
      this.syncAlarmCard()
      this.playRingLoop()
      // 响铃立刻拉前台：锁屏（含右侧关闭悬浮窗）马上可见，哪怕此前退到了后台
      this.sx(this.shT('command -v hal-screen >/dev/null 2>&1 && hal-screen on || true', 4))
      this.sx(this.shT(CLI + ' start ' + this.appid + ' index', 6))
      this.updateUpcard()
    },
    checkExternalAlarm() {
      // 未激活时不接外部闹钟
      if (this.regState !== 'ok') return
      if (this._alarmPollBusy || this.alarmFiring) return
      this._alarmPollBusy = true
      this._pollT0 = Date.now()
      const self = this
      const p = this.sx('if [ -f ' + this.WD() + '/alarm.trigger ]; then cat ' + this.WD() + '/alarm.trigger; cat ' + this.WD() + '/alarmd.started 2>/dev/null; rm -f ' + this.WD() + '/alarm.trigger; else echo NONE; fi')
      if (!p || !p.then) { this._alarmPollBusy = false; return }
      p.then((out) => {
        const rows = ('' + (out || '')).trim().split(/\r?\n/)
        const t = (rows[0] || '').trim()
        const started = parseInt(rows[1], 10)
        // 陈旧 trigger（很久前响过没消费的）静默丢弃：铃早被 60s 封顶停了，不当新铃弹卡
        if (t && t !== 'NONE' && started > 0 && Date.now() - started * 1000 > 120000) return
        if (t && t !== 'NONE') {
          self._externalAlarm = true
          self.alarmFiring = { t: t.substring(0, 5), on: true, external: true }
          // 守护在 trigger 时已拉前台；此处再保险拉一次（页面活着但被压后台的窗口期）
          self.sx(self.shT('command -v hal-screen >/dev/null 2>&1 && hal-screen on || true', 4))
          self.sx(self.shT(CLI + ' start ' + self.appid + ' index', 6))
          if (self._ringCap) clearTimeout(self._ringCap)
          const remain = started > 0 ? Math.max(0, Math.min(60000, (started + 60) * 1000 - Date.now())) : 60000
          self._ringCap = setTimeout(() => { if (self.alarmFiring && self.alarmFiring.external) self.stopAlarm() }, remain)
          // 声音探活：铃声由守护播放，播放器可能中途被杀。等 2.5s（ffmpeg 首次解码
          // wav 缓存后才写 pidfile）再探测，全没活着就由 JS 接管循环播放。
          const seq = self._ringSeq
          setTimeout(() => {
            if (!self.alarmFiring || !self.alarmFiring.external || self._ringSeq !== seq) return
            const d = self.WD()
            const probe = self.sx('d=' + d + '; alive=0; for f in "$d/ringplay.pid" "$d/alarmd.player" "$d/alarmd.player.supervisor"; do [ -f "$f" ] || continue; p=$(cat "$f" 2>/dev/null); case "$p" in ""|*[!0-9]*) ;; *) kill -0 "$p" 2>/dev/null && alive=1 ;; esac; done; [ "$alive" = "1" ] && echo ALIVE || echo DEAD')
            if (!probe || !probe.then) return
            probe.then((po) => {
              if (!self.alarmFiring || !self.alarmFiring.external || self._ringSeq !== seq) return
              if (('' + (po || '')).indexOf('ALIVE') < 0) self.playRingLoop()
            }).catch(() => {})
          }, 2500)
          self.updateUpcard()
          self.syncAlarmCard()
        }
      }).catch(() => {}).then(() => { self._alarmPollBusy = false })
    },
    stopAlarm() {
      const wasExternal = !!(this.alarmFiring && this.alarmFiring.external)
      const firedExternalTime = wasExternal ? this.alarmFiring.t : ''
      this.alarmFiring = null
      this.stopRingSound()
      this.syncAlarmCard()
      // 两条路径统一清理：trigger 留着会在下次巡检被当新铃重新弹卡；守护播放器也在放
      this.sx('rm -f ' + this.WD() + '/alarm.trigger; sh ' + this.WD() + '/alarmd.sh stopring')
      if (wasExternal) {
        this._externalAlarm = false
        const firedTime = firedExternalTime
        const externalIndex = this.alarms.findIndex((a) => a.t === firedTime && a.on)
        if (externalIndex >= 0) {
          this.alarms.splice(externalIndex, 1, { t: firedTime, on: false })
          this.saveConf()
        }
        return
      }
      // 一次性闹钟：响过就自动关，避免明天同时间重复吵
      if (this._snoozeAt) { this._snoozeAt = 0; this.updateUpcard(); return }
      const i = this.alarms.findIndex((a) => a.t === this._firedKey.split('|')[0])
      if (i >= 0 && this.alarms[i].on) {
        this.alarms[i] = { t: this.alarms[i].t, on: false }
        this.saveConf()
      }
      this.updateUpcard()
    },
    snoozeAlarm() {
      const wasExternal = !!(this.alarmFiring && this.alarmFiring.external)
      this._snoozeAt = Math.floor(Date.now() / 60000) + 5
      this.alarmFiring = null
      this.stopRingSound()
      this.syncAlarmCard()
      // 统一清理 trigger 与守护播放器（同 stopAlarm 的理由）
      this.sx('rm -f ' + this.WD() + '/alarm.trigger; sh ' + this.WD() + '/alarmd.sh stopring')
      if (wasExternal) {
        const epoch = Math.floor(Date.now() / 1000) + 300
        this.sx('echo ' + epoch + ' > ' + this.WD() + '/alarmd.snooze')
        this._snoozeAt = 0
      }
      this.toastMsg('5 分钟后再响')
      this.updateUpcard()
    },
    toggleAlarm(i) {
      const a = this.alarms[i]
      this.alarms.splice(i, 1, { t: a.t, on: !a.on })
      this.saveConf()
    },
    delAlarm(i) {
      this.alarms.splice(i, 1)
      this.saveConf()
    },
    addAlarm() {
      this.openWheel('alarm')
    },

    startAlarmLoop() {
      // 巡检只挂一次；onShow 复活（解锁退后台时 stopAll 会收掉 _almT，只靠 mounted 起不来）
      const self = this
      if (!self._almT) self._almT = setInterval(() => { try { self.alarmCheck() } catch (e2) {} }, 1000)
    },
    /* ---------- 响铃悬浮窗显隐：只在锁屏主界面出现，隐→显一律渐显 ---------- */
    syncAlarmCard() {
      // 面板开着 / 已解锁 / 退后台 都不弹悬浮窗；只有锁屏主界面才显示
      const vis = !!(this.alarmFiring && !this.anyPanelOpen && !this.done && !this._bg)
      if (vis && !this.alarmCardOn) {
        this.alarmCardOn = true
        this.a.alarm = 0
        this.tween('alarm', 1, 170)
      } else if (!vis && this.alarmCardOn) {
        this.alarmCardOn = false
        if (this._tw_alarm) { clearInterval(this._tw_alarm); this._tw_alarm = 0 }
        this.a.alarm = 0
      }
    },
    alarmCardStyle() {
      return Object.assign({}, this.st.alarmCard, { opacity: this.a.alarm })
    },

    /* ---------- 响铃前 5 分钟预告卡（右侧中部玻璃悬浮卡，仅主界面） ---------- */
    findUpcoming() {
      // 找"还差 1~5 分钟就要响"的最近一只已开启闹钟（正在响/已过点的不算）
      const d = new Date()
      const cur = d.getHours() * 60 + d.getMinutes()
      let best = null
      this.alarms.forEach((a, i) => {
        if (!a.on) return
        const m = /^(\d{1,2}):(\d{2})$/.exec(a.t)
        if (!m) return
        const am = Number(m[1]) * 60 + Number(m[2])
        const diff = am - cur
        if (diff <= 0 || diff > 5) return
        if (!best || diff < best.diff) best = { t: a.t, i: i, diff: diff }
      })
      return best
    },
    updateUpcard() {
      // 只在主界面出现：任一面板开着 / 正在响铃 / 已解锁 / 未激活 都不弹悬浮窗
      const want = this.regState === 'ok' && !this.done && !this.alarmFiring && !this.anyPanelOpen
      const u = want ? this.findUpcoming() : null
      const prevKey = this.upcard ? this.upcard.t + '#' + this.upcard.i : ''
      const newKey = u ? u.t + '#' + u.i : ''
      this.upcard = u
      if (!u) {
        // 条件不满足立即隐藏（面板打开的一瞬即被盖上，不留残影）
        if (prevKey) {
          if (this._tw_up) { clearInterval(this._tw_up); this._tw_up = 0 }
          this.a.up = 0
        }
        return
      }
      // 从无到有 / 换了目标闹钟才重放渐显（持续显示中的不重播，避免每秒闪一次）
      if (!prevKey || prevKey !== newKey) {
        this.a.up = 0
        this.tween('up', 1, 170)
      }
    },
    closeUpcoming() {
      // 关闭按钮：把这只即将响铃的闹钟直接关掉
      const u = this.upcard
      if (!u) return
      let t = ''
      if (u.i >= 0 && this.alarms[u.i] && this.alarms[u.i].on && this.alarms[u.i].t === u.t) {
        t = this.alarms[u.i].t
        this.alarms.splice(u.i, 1, { t: t, on: false })
        this.saveConf()
      }
      this.upcard = null
      if (this._tw_up) { clearInterval(this._tw_up); this._tw_up = 0 }
      this.a.up = 0
      if (t) this.toastMsg('已关闭 ' + t + ' 的闹钟')
    },
    upcardStyle() {
      return Object.assign({}, this.st.upcard, { opacity: this.a.up })
    },

    openWheel(mode) {
      this.wheelMode = mode
      const self = this
      Object.keys(this.whPos).forEach((k) => { self.whPos[k] = self.whClamp(k, Math.round(self.whPos[k])) })
      if (this.toolOpen) this._whFromTool = true
      this.cancelClose()
      this.setOpen = false
      this.wallOpen = false
      this.toolOpen = false
      this.ringOpen = false
      this.securityOpen = false
      this.sponsorOpen = false
      this.weatherOpen = false
      this.startFade()
      this.wheelOpen = true
      setTimeout(() => {
        if (!self.wheelOpen) return
        self.whColDefs().forEach((c) => { self.whScrollTo(c.k, self.whRound(c.k)) })
      }, 180)
      setTimeout(() => {
        if (!self.wheelOpen) return
        self.whColDefs().forEach((c) => { self.whScrollTo(c.k, self.whRound(c.k)) })
      }, 420)
    },
    // 取消 / X：收起滚轮（淡出后卸载），直接回锁屏
    closeWheel() {
      this.fadeOutClose(() => {
        this.wheelOpen = false
        this._whFromTool = false
      })
    },
    // 确定：回来源面板（闹钟列表/计时页）
    closeWheelToTool() {
      this.fadeOutClose(() => {
        this.wheelOpen = false
        if (this._whFromTool) {
          this._whFromTool = false
          this.startFade()
          this.toolOpen = true
        }
      })
    },
    whConfirm() {
      if (this.wheelMode === 'alarm') {
        const t = pad2(this.whRound('h')) + ':' + pad2(this.whRound('m'))
        if (t === '00:00') { this.toastMsg('不能设定 00:00'); return }
        if (this.alarms.some((a) => a.t === t)) { this.toastMsg('该时间已有闹钟'); return }
        this.alarms.push({ t: t, on: true })
        this.alarms.sort((x, y) => (x.t < y.t ? -1 : 1))
        this.saveConf()
        this.closeWheelToTool()
        this.toastMsg('闹钟已添加 ' + t)
        return
      }
      const total = this.whRound('cm') * 60 + this.whRound('cs')
      if (!total) { this.toastMsg('倒计时不能为 00:00'); return }
      this.cd.left = total
      this.cd.run = false
      this.stopTimer('cd')
      this.cdTxt = this.fmtCd(total)
      this.closeWheelToTool()
      this.toastMsg('倒计时 ' + this.cdTxt)
    },
    whColDefs() {
      return this.wheelMode === 'alarm'
        ? [{ k: 'h', max: WH_MAX.h }, { k: 'm', max: WH_MAX.m }]
        : [{ k: 'cm', max: WH_MAX.cm }, { k: 'cs', max: WH_MAX.cs }]
    },
    whClamp(k, v) { return Math.max(0, Math.min(WH_MAX[k], v)) },
    whRound(k) { return this.whClamp(k, Math.round(this.whPos[k])) },
    whPreview() {
      if (this.wheelMode === 'alarm') {
        return '选择闹钟时间 ' + pad2(this.whRound('h')) + ':' + pad2(this.whRound('m'))
      }
      return '选择倒计时 ' + pad2(this.whRound('cm')) + ':' + pad2(this.whRound('cs'))
    },
    whMax(k) { return WH_MAX[k] },
    whTxt(v) { return pad2(v) },
    whRowTxt(k, v) {
      const d = Math.abs(v - this.whPos[k])
      const base = { width: '100%', textAlign: 'center', lineHeight: WH_RH_S + 'px', height: WH_RH_S + 'px', lines: '1' }
      if (d < 0.5) { base.fontSize = '30px'; base.color = '#FFFFFF'; base.fontWeight = '500'; return base }
      if (d < 1.5) { base.fontSize = '24px'; base.color = 'rgba(255,255,255,0.78)'; return base }
      base.fontSize = '22px'
      base.color = 'rgba(255,255,255,0.42)'
      return base
    },
    whScroll(k, e) {
      const d = (e && e.data) || e || {}
      const off = d.contentOffset || d
      const y = typeof off.y === 'number' ? off.y : (typeof off.clientY === 'number' ? off.clientY : NaN)
      if (!isFinite(y)) return
      const pos = Math.max(0, Math.min(WH_MAX[k], y / WH_RH_S))
      if (Math.abs(pos - this.whPos[k]) > 0.01) {
        this.whPos[k] = pos
        this._whDragAt = Date.now()   // 拖动期间/刚结束：随后误触发的 click 不算选中
      }
      if (this._whSnapTo[k]) { clearTimeout(this._whSnapTo[k]); this._whSnapTo[k] = 0 }
      const v = Math.round(pos)
      if (Math.abs(pos - v) < 0.02) { this.whPos[k] = v; return }
      const self = this
      this._whSnapTo[k] = setTimeout(() => { self._whSnapTo[k] = 0; self.whSnap(k) }, 150)
    },
    whSnap(k) {
      const v = this.whRound(k)
      const drift = Math.abs(this.whPos[k] - v)
      this.whPos[k] = v
      if (drift > 0.05) this.whScrollTo(k, v)
    },
    whScrollTo(k, v) {
      let nm
      if (v <= 0) nm = 'wha_' + k + '_0'
      else if (v === 1) nm = 'wha_' + k + '_1'
      else nm = 'whr_' + k + '_' + (v - 2)
      const r = this.$refs[nm]
      const el = Array.isArray(r) ? r[0] : r
      if (!el) return
      try {
        const dom = this.$page && this.$page.$dom
        if (dom && typeof dom.scrollToElement === 'function') dom.scrollToElement(el, { offset: 0 })
      } catch (e) {}
    },
    whTap(k, v) {
      if (Date.now() - (this._whDragAt || 0) < 260) return   // 拖动松手后的 click 不算选中
      v = this.whClamp(k, v)
      this.whPos[k] = v
      this.whScrollTo(k, v)
    },

    toastMsg(m) {
      this.toast = m
      const self = this
      if (this._toast) clearTimeout(this._toast)
      this._toast = setTimeout(() => { self.toast = '' }, 1600)
    },

    /* ---------- 壁纸 ---------- */
    openWallPanel() {
      this.cancelClose()
      this.setOpen = false
      this.securityOpen = false
      this.sponsorOpen = false
      this.startFade()
      this.wallOpen = true
      this.scanPictures()
    },
    closeWallPanel() {
      this.fadeOutClose(() => { this.wallOpen = false })
    },
    setWall(kind, key, src, name) {
      if (this.wallSrc === src) {
        this.wallKey = key
        this.wallKind = kind
          this.saveConf()
        return
      }
      this.wallBotSrc = this.wallSrc
      this.wallKey = key
      this.wallKind = kind
      this.wallSrc = src
      this.a.wall = 0
      this.tween('wall', 1, 320)
      // 淡入完成后收拢为单图：常态只挂一张全屏图，省一份解码内存
      const self = this
      setTimeout(() => {
        if (self.wallSrc === src && self.wallBotSrc !== src) self.wallBotSrc = src
      }, 360)
      this.saveConf()
    },
    applyBuiltin(key) {
      const w = WALLS.find((x) => x.key === key)
      if (!w) return
      this.setWall('builtin', w.key, w.src, w.name)
      this.toastMsg('壁纸已更换  ' + w.name)
    },
    scanPictures() {
      const self = this
      if (!this.Shell) return
      this.sx('command -v ffmpeg >/dev/null 2>&1 && echo Y || echo N').then((out) => {
        self._ffmpeg = ('' + (out || '')).indexOf('Y') >= 0
        const p2 = self.sx('ls -1t ' + PICS + ' 2>/dev/null | head -16')
        if (!p2 || !p2.then) return
        p2.then((out2) => {
          const names = ('' + (out2 || '')).split('\n')
            .map((s) => s.trim())
            .filter((s) => /\.(jpe?g|png)$/i.test(s))
            .slice(0, 8)
          self.userPics = []
          if (!names.length) return
          self.sx('mkdir -p ' + CACHE)
          self._scanChain(names, 0)
        }).catch(() => {})
      }).catch(() => {})
    },
    _scanChain(names, i) {
      if (i >= names.length) return
      const self = this
      const name = names[i]
      const safe = name.replace(/[^A-Za-z0-9._-]/g, '_')
      const src = PICS + '/' + name
      const thumb = CACHE + '/t_' + safe
      const key = 'u:' + safe
      const done = (thumbPath) => {
        const entry = {
          key: key,
          name: name,
          src: src,
          thumb: thumbPath ? 'file://' + thumbPath : ''
        }
        // key 唯一性保护（同名列只收一次）
        if (!self.userPics.some((x) => x.key === key)) {
          self.userPics = self.userPics.concat([entry])
        }
        self._scanChain(names, i + 1)
      }
      if (!this._ffmpeg) { done(''); return }
      const TW = Math.floor((DEVICE.VW * 0.88 - 24 - 24) / 4 / 2) * 2
      const TH = Math.max(2, Math.floor(TW * DEVICE.VH / DEVICE.VW / 2) * 2)
      const cmd = '[ -f "' + thumb + '" ] && [ "' + thumb + '" -nt "' + src + '" ] && echo SKIP'
        + ' || ffmpeg -y -i "' + src + '" -vf "scale=' + TW + ':' + TH + ':force_original_aspect_ratio=increase,crop=' + TW + ':' + TH + '" -q:v 5 "' + thumb + '" </dev/null 2>/dev/null; echo RC=$?'
      const p = this.sx(cmd)
      if (!p || !p.then) { done(''); return }
      p.then(() => { done(thumb) }).catch(() => { done('') })
    },
    applyUserPhoto(p) {
      const self = this
      const safe = p.key.substring(2)
      const full = CACHE + '/f_' + safe
      const use = (path) => {
        self.wallKey = p.key
        self.wallKind = 'user'
        self.wallSrc = 'file://' + path
        self.saveConf()
        self.toastMsg('壁纸已更换')
        // 清掉其它整幅缓存，控制占用
        self.sx('cd ' + CACHE + ' 2>/dev/null; for f in f_*.jpg; do [ "$f" = "f_' + safe + '" ] || rm -f "$f" 2>/dev/null; done; true')
      }
      if (!this._ffmpeg) { use(p.src); return }
      const cmd = '[ -f "' + full + '" ] && [ "' + full + '" -nt "' + p.src + '" ] && echo SKIP'
        + ' || ffmpeg -y -i "' + p.src + '" -vf "scale=' + DEVICE.VW + ':' + DEVICE.VH + ':force_original_aspect_ratio=increase,crop=' + DEVICE.VW + ':' + DEVICE.VH + '" -q:v 5 "' + full + '" </dev/null 2>/dev/null; echo RC=$?'
      const q = this.sx(cmd)
      if (!q || !q.then) { use(p.src); return }
      q.then(() => { use(full) }).catch(() => { use(p.src) })
    },

    loadPrefs() {
      const self = this
      // 清理旧版遗留的定位 Key 文件
      this.sx('rm -f ' + this.WD() + '/amap.key 2>/dev/null')
      const p = this.sx('/bin/cat ' + this.WD() + '/os.conf' + ' 2>/dev/null')
      if (!p || !p.then) { this._prefsLoaded = true; this.markReady(); this.startWeather(true); return Promise.resolve(false) }
      return p.then((out) => {
        const txt = '' + (out || '')
        let wallPref = ''
        let wxLine = ''
        txt.split('\n').forEach((line) => {
          const i = line.indexOf('=')
          if (i <= 0) return
          const k = line.substring(0, i).trim()
          const v = line.substring(i + 1).trim()
          if (k === 'lock') self.lockOn = v === '1'
          if (k === 'pass') self.pass = (v === '' || v === '-') ? '' : v
          if (k === 'wall') wallPref = v
          if (k === 'wx') wxLine = v
          if (k === 'alarm') {
            self.alarms = (v === '-' ? '' : v).split('|').filter((x) => x)
              .map((x) => { const pp = x.split(':'); return { t: pp[0] + ':' + pp[1], on: pp[2] !== '0' } })
          }
          if (k === 'ring') {
            self.ringKey = (v === '-' ? '' : v) || 'r1'
            self.ringName = self.ringNameOf(self.ringKey)
          }
          // 旧版 wxc 行（手动城市）已废弃：天气一律自动定位，读到也忽略
        })
        if (!self.pass) self.lockOn = false
        self.hint = self.lockOn ? '上滑 · 输入密码' : '上滑解锁'
        const cachedWx = self.parseWxLine(wxLine)
        const cacheValid = !!(cachedWx && cachedWx.src === FREE_IP_WX_SRC && cachedWx.t > 0
          && Date.now() >= cachedWx.t && Date.now() - cachedWx.t < WX_CACHE_TTL)
        if (cachedWx && cachedWx.src === FREE_IP_WX_SRC && cachedWx.t > 0) {
          self._wxCache = cachedWx
          self.applyWxCache(cachedWx)
        } else {
          self._wxCache = null
          self._wxTs = 0
          self.wxArea = '等待免费网络定位…'
          self.wxState = 'idle'
        }
        self._prefsLoaded = true
        if (!cacheValid) self.startWeather(true)
        // 壁纸
        if (wallPref && wallPref !== 'b0') self.restoreWall(wallPref)
        self.markReady()
        return self.syncAlarmFiles().then(() => true)
      }).catch(() => {
        self._prefsLoaded = true
        self.markReady()
        self.startWeather(true)
        return self.syncAlarmFiles().then(() => false)
      })
    },
    markReady() {
      if (this._pt) { clearTimeout(this._pt); this._pt = 0 }
      this.prefsReady = true
    },
    parseWxLine(line) {
      if (!line || line === '-') return null
      const a = line.split(',')
      if (a.length < 10) return null
      const t = parseInt(a[0], 10) || 0
      const lat = parseFloat(a[1])
      const lon = parseFloat(a[2])
      if (isNaN(lat) || isNaN(lon)) return null
      if (a.length >= 13) {
        // v3 格式
        return {
          t: t, lat: lat, lon: lon, city: a[3] || '', key: a[4] || '', sid: a[5] || '',
          temp: a[6] || '--°',
          hi: a[7] || '-', lo: a[8] || '-', wind: a[9] || '-',
          icon: a[10] || '', desc: a[11] || '--', src: a[12] || ''
        }
      }
      if (a.length >= 12) {
        // v2 格式
        return {
          t: t, lat: lat, lon: lon, city: a[3] || '', key: a[4] || '', sid: a[5] || '',
          temp: a[6] || '--°',
          hi: a[7] || '-', lo: a[8] || '-', wind: a[9] || '-',
          icon: a[10] || '', desc: a[11] || '--', src: ''
        }
      }
      // 旧格式（WMO 码）
      return {
        t: t, lat: lat, lon: lon, city: a[3] || '', key: '', sid: '',
        temp: a[4] || '--°',
        hi: a[5] || '-', lo: a[6] || '-', wind: a[7] || '-',
        code: parseInt(a[8], 10) || 0,
        day: a[9] !== '0'
      }
    },
    restoreWall(pref) {
      if (pref.indexOf('u:') === 0) {
        const safe = pref.substring(2)
        const full = CACHE + '/f_' + safe
        const entry = this.userPics.find((x) => x.key === pref)
        const self = this
        const apply = (path) => {
          self.setWall('user', pref, 'file://' + path, '照片  ' + (safe.length > 8 ? safe.substring(0, 8) + '…' : safe))
        }
        const p = this.sx('[ -f "' + full + '" ] && echo Y || echo N')
        if (p && p.then) {
          p.then((out) => {
            if (('' + (out || '')).indexOf('Y') >= 0) apply(full)
            else if (entry) apply(entry.src)
          }).catch(() => {})
        }
      } else {
        const w = WALLS.find((x) => x.key === pref)
        if (w) {
          this.wallKey = w.key
          this.wallKind = 'builtin'
          this.wallSrc = w.src
        }
      }
    },
    copySponsorQr() {
      const self = this
      const rel = SPONSOR_QR
      const dst = this.WD() + '/sponsor-qr.png'
      const roots = ['/userdisk/secondary/miniapp/data/mini_app/pkg', '/userdata/miniapp/data/mini_app/pkg']
      let chain = Promise.resolve(null)
      roots.forEach((r) => ['a', 'b'].forEach((slot) => {
        chain = chain.then((found) => {
          if (found) return found
          const src = r + '/' + self.appid + '/' + slot + '/' + rel
          return new Promise((resolve) => {
            const q = self.sx('[ -f "' + src + '" ] && { mkdir -p ' + self.WD() + '; cp -f "' + src + '" "' + dst + '"; echo Y; } || echo N')
            if (!q || !q.then) { resolve(null); return }
            q.then((out) => resolve(('' + (out || '')).indexOf('Y') >= 0 ? true : null)).catch(() => resolve(null))
          })
        })
      }))
      return chain.then((ok) => { if (ok) self.sponsorQrSrc = 'file://' + dst; return ok })
    },

    buildRingPlay() {
      const dir = this.WD()
      return [
        '#!/bin/sh',
        'DIR="' + dir + '"',
        'STOP="$DIR/ringstop"',
        'PIDF="$DIR/ringplay.pid"',
        'CHILD="$DIR/ringplay.child"',
        'kill_pids(){ for f in "$PIDF" "$CHILD"; do [ -f "$f" ] || continue; p=$(cat "$f" 2>/dev/null); case "$p" in ""|*[!0-9]*) ;; *) kill "$p" 2>/dev/null ;; esac; done; }',
        'case "$1" in',
        '  stop)',
        '    : > "$STOP" 2>/dev/null; kill_pids',
        '    for c in aplay mp3play mp3player madplay mpg123; do command -v "$c" >/dev/null 2>&1 && killall "$c" 2>/dev/null; done',
        '    rm -f "$PIDF" "$CHILD"; exit 0 ;;',
        'esac',
        'FILE="$2"; MODE="$3"',
        '[ -n "$FILE" ] && [ -f "$FILE" ] || exit 1',
        'PLAY=""; ARG=""',
        '# ffmpeg 解码剪掉首尾无声',
        '# 设备 ffmpeg 缺滤镜时解码失败-W 为空-回退直放器路径，行为安全',
        'if command -v aplay >/dev/null 2>&1 && command -v ffmpeg >/dev/null 2>&1; then',
        '  W="$DIR/ringcache/$(echo "$FILE" | tr "/" "_").wav"',
        '  if [ ! -s "$W" ] || [ "$FILE" -nt "$W" ]; then',
        '    mkdir -p "$DIR/ringcache"',
        '    ffmpeg -y -i "$FILE" -vn -af "silenceremove=start_periods=1:start_duration=0.1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_duration=0.15:start_threshold=-45dB,areverse" -acodec pcm_s16le "$W" </dev/null >/dev/null 2>&1',
        '  fi',
        '  [ -s "$W" ] && { PLAY=aplay; ARG="$W"; }',
        'fi',
        'if [ -z "$PLAY" ]; then',
        '  for c in mp3play mp3player madplay mpg123; do',
        '    command -v "$c" >/dev/null 2>&1 && { PLAY="$c"; ARG="$FILE"; break; }',
        '  done',
        'fi',
        '[ -n "$PLAY" ] || exit 2',
        'kill_pids',
        'rm -f "$STOP"',
        'echo $$ > "$PIDF"',
        'end=$(( $(date +%s) + 60 ))',
        'while :; do',
        '  now=$(date +%s); [ "$now" -lt "$end" ] || break',
        '  "$PLAY" "$ARG" >/dev/null 2>&1 & child=$!',
        '  echo "$child" > "$CHILD"',
        '  while kill -0 "$child" 2>/dev/null; do',
        '    [ -f "$STOP" ] && { kill "$child" 2>/dev/null; break; }',
        '    now=$(date +%s); [ "$now" -lt "$end" ] || { kill "$child" 2>/dev/null; break; }',
        '    sleep 0.2',
        '  done',
        '  wait "$child" 2>/dev/null',
        '  [ -f "$STOP" ] && break',
        '  [ "$MODE" = "once" ] && break',
        '  i=0; while [ $i -lt 10 ]; do [ -f "$STOP" ] && break; sleep 0.1; i=$((i+1)); done',
        '  [ -f "$STOP" ] && break',
        'done',
        'rm -f "$PIDF" "$CHILD" "$STOP"',
        ''
      ].join('\n')
    },
    ensureRingPlay() {
      const dir = this.WD()
      const script = this.buildRingPlay()
      const cmd = 'mkdir -p ' + dir + '; cat > ' + dir + '/ringplay.sh.new << "X7RINGEOF"\n' + script + 'X7RINGEOF\n'
        + 'chmod 755 ' + dir + '/ringplay.sh.new && sh -n ' + dir + '/ringplay.sh.new && mv -f ' + dir + '/ringplay.sh.new ' + dir + '/ringplay.sh || { rm -f ' + dir + '/ringplay.sh.new; exit 0; }'
      return this.sx(cmd)
    },
    buildAlarmDaemon() {
      return [
        '#!/bin/sh',
        'DIR=' + WORKDIR,
        'CLI=' + CLI,
        'APPID=' + this.appid,
        'EN="$DIR/alarmd.enabled"',
        'PID="$DIR/alarmd.pid"',
        'AL="$DIR/alarms.txt"',
        'RING="$DIR/alarmd.ring"',
        'TR="$DIR/alarm.trigger"',
        'STOP="$DIR/alarmd.stop"',
        'SNOOZE="$DIR/alarmd.snooze"',
        'play_alarm() {',
        '  rm -f "$STOP"',
        '  ring=$(cat "$RING" 2>/dev/null)',
        '  [ -n "$ring" ] && [ -f "$ring" ] || return',
        '  if [ -x "$DIR/ringplay.sh" ]; then setsid sh "$DIR/ringplay.sh" start "$ring" loop >/dev/null 2>&1 & return; fi',
        '  player=""; for c in aplay mp3play mp3player madplay mpg123; do command -v "$c" >/dev/null 2>&1 && { player="$c"; break; }; done',
        '  [ -n "$player" ] || return',
        '  (',
        '    end=$(( $(date +%s) + 60 ))',
        '    while [ ! -f "$STOP" ] && [ -f "$EN" ]; do',
        '      now=$(date +%s); [ "$now" -lt "$end" ] || break',
        '      "$player" "$ring" >/dev/null 2>&1 & child=$!',
        '      echo "$child" > "$DIR/alarmd.player"',
        '      while kill -0 "$child" 2>/dev/null; do',
        '        [ -f "$STOP" ] && { kill "$child" 2>/dev/null; break; }',
        '        now=$(date +%s); [ "$now" -lt "$end" ] || { kill "$child" 2>/dev/null; break; }',
        '        sleep 0.2',
        '      done',
        '      wait "$child" 2>/dev/null',
        '      [ -f "$STOP" ] && break',
        '      i=0; while [ $i -lt 10 ]; do [ -f "$STOP" ] && break; sleep 0.1; i=$((i+1)); done',
        '      [ -f "$STOP" ] && break',
        '    done',
        '    rm -f "$DIR/alarmd.player" "$DIR/alarmd.player.supervisor"',
        '  ) &',
        '  echo $! > "$DIR/alarmd.player.supervisor"',
        '}',
        'trigger() {',
        '  stamp="$1"; label="$2"',
        '  printf "%s\n" "$label" > "$TR.tmp"; mv -f "$TR.tmp" "$TR"',
        '  date +%s > "$DIR/alarmd.started"',
        '  command -v hal-screen >/dev/null 2>&1 && hal-screen on >/dev/null 2>&1',
        '  play_alarm',
        '  [ -x "$CLI" ] && "$CLI" start "$APPID" index >/dev/null 2>&1',
        '}',
        'case "$1" in',
        '  start)',
        '    mkdir -p "$DIR"; touch "$EN"; rm -f "$STOP"',
        '    if [ -f "$PID" ] && kill -0 "$(cat "$PID" 2>/dev/null)" 2>/dev/null; then echo RUNNING; exit 0; fi',
        '    rm -f "$PID"; if command -v setsid >/dev/null 2>&1; then setsid sh "$0" watch </dev/null >>"$DIR/alarmd.log" 2>&1 & else sh "$0" watch </dev/null >>"$DIR/alarmd.log" 2>&1 & fi; echo $! > "$PID"',
        '    echo STARTED; exit 0 ;;',
        '  stopring) [ -x "$DIR/ringplay.sh" ] && sh "$DIR/ringplay.sh" stop >/dev/null 2>&1; touch "$STOP"; for f in "$DIR/alarmd.player" "$DIR/alarmd.player.supervisor"; do if [ -f "$f" ]; then p=$(cat "$f" 2>/dev/null); case "$p" in ""|*[!0-9]*) ;; *) kill "$p" 2>/dev/null ;; esac; fi; done; for c in aplay mp3play mp3player madplay mpg123; do command -v "$c" >/dev/null 2>&1 && killall "$c" 2>/dev/null; done; rm -f "$DIR/alarmd.player" "$DIR/alarmd.player.supervisor"; exit 0 ;;',
        '  stop) rm -f "$EN"; touch "$STOP"; [ -f "$PID" ] && kill "$(cat "$PID")" 2>/dev/null; rm -f "$PID"; exit 0 ;;',
        '  watch)',
        '    while [ -f "$EN" ]; do',
        '      now=$(date +%H:%M); day=$(date +%Y-%m-%d); epoch=$(date +%s)',
        '      snoozed=0; if [ -f "$SNOOZE" ]; then due=$(cat "$SNOOZE" 2>/dev/null); case "$due" in *[!0-9]*|"") due=0 ;; esac; if [ "$due" -gt 0 ] 2>/dev/null && [ "$epoch" -ge "$due" ]; then rm -f "$SNOOZE"; trigger "$now" "$now"; snoozed=1; fi; fi',
        '      if [ "$snoozed" = "0" ] && [ -f "$AL" ]; then while IFS="|" read -r t on; do',
        '        [ "$on" = "1" ] && [ "$t" = "$now" ] || continue',
        '        key="$day|$t"; grep -Fqx "$key" "$DIR/alarmd.fired" 2>/dev/null && continue',
        '        echo "$key" >> "$DIR/alarmd.fired"; trigger "$t" "$t"',
        '      done < "$AL"; fi',
        '      sleep 1',
        '    done',
        '    rm -f "$PID"; exit 0 ;;',
        '  *) echo "usage: $0 {start|stop|stopring|watch}"; exit 2 ;;',
        'esac'
      ].join('\n') + '\n'
    },
    buildWakeDaemon() {
      const dir = this.WD()
      return [
        '#!/bin/sh',
        'DIR="' + dir + '"',
        'CLI="' + CLI + '"',
        'PID="$DIR/lockwake.pid"',
        'LOG="$DIR/lockwake.log"',
        'BL="/sys/class/backlight/backlight/brightness"',
        'read_bl(){ b=; { read -r b <"$BL"; } 2>/dev/null; case "$b" in ""|*[!0-9]*) echo -1;; *) echo "$b";; esac; }',
        'alive(){ [ -f "$PID" ] || return 1; p=$(cat "$PID" 2>/dev/null); case "$p" in ""|*[!0-9]*) return 1;; esac; kill -0 "$p" 2>/dev/null; }',
        'start(){ mkdir -p "$DIR"; if alive; then echo RUNNING; return 0; fi; rm -f "$PID"; if command -v setsid >/dev/null 2>&1; then setsid sh "$0" watch </dev/null >>"$LOG" 2>&1 & else sh "$0" watch </dev/null >>"$LOG" 2>&1 & fi; echo $! >"$PID"; echo STARTED; }',
        'stop(){ if alive; then kill "$(cat "$PID")" 2>/dev/null; fi; rm -f "$PID"; }',
        'watch(){ prev=$(read_bl); while :; do cur=$(read_bl); state=$(cat "$DIR/state" 2>/dev/null);',
        '  # x7os.sh watch 活着时由它负责拉起（它知道状态机，唤醒不闪屏）；本守护只在主守护缺席时兜底。',
        '  if [ "$prev" = "0" ] && [ "$cur" -gt 0 ] 2>/dev/null && [ "$state" = "1" ] && [ ! -d "$DIR/watch.lock" ]; then',
        '    sleep 0.02; appid=$(cat "$DIR/selfid" 2>/dev/null); case "$appid" in ""|*[!0-9]*) appid=' + APPID_FALLBACK + ';; esac',
        '    "$CLI" start "$appid" index >/dev/null 2>&1; echo "$(date +%s) wake app=$appid brightness=$cur" >>"$LOG"; sleep 0.8; cur=$(read_bl)',
        '  fi; [ "$cur" -ge 0 ] 2>/dev/null && prev=$cur; sleep 0.08; done; }',
        'case "$1" in start) start;; stop) stop;; watch) watch;; *) echo "usage: $0 {start|stop|watch}"; exit 2;; esac'
      ].join('\n') + '\n'
    },
    ensureWakeDaemon() {
      if (IS_S7) return Promise.resolve(false)
      const self = this, dir = this.WD(), script = this.buildWakeDaemon()
      const write = 'mkdir -p ' + dir + '; cat > ' + dir + '/lockwake.sh.new << "X7LOCKWAKEEOF"\n' + script + 'X7LOCKWAKEEOF\nchmod 755 ' + dir + '/lockwake.sh.new && mv -f ' + dir + '/lockwake.sh.new ' + dir + '/lockwake.sh && sh -n ' + dir + '/lockwake.sh || exit 2; '
      const hook = this.hookProbe()
        + 'if [ -n "$hk" ]; then [ -f "$hk" ] || printf "#!/bin/sh\n" > "$hk"; '
        + 'if ! grep -q "X7-LOCK-WAKE" "$hk" 2>/dev/null; then cp -p "$hk" "$hk.pre-lockwake" 2>/dev/null; '
        + 'cat >> "$hk" << "X7LOCKWAKEHOOK"\n'
        + '# >>> X7-LOCK-WAKE: independent screen-wake relauncher >>>\n'
        + 'if [ -x ' + dir + '/lockwake.sh ]; then ' + dir + '/lockwake.sh start >/dev/null 2>&1; fi\n'
        + '# <<< X7-LOCK-WAKE <<<\n'
        + 'X7LOCKWAKEHOOK\n'
        + 'fi; chmod 755 "$hk"; echo WAKEHOOKED; else echo NOHOOK; fi'
      const p = this.sx(write + hook)
      if (!p || !p.then) return Promise.resolve(false)
      return p.then((out) => {
        const hooked = ('' + (out || '')).indexOf('WAKEHOOKED') >= 0
        return self.sx(dir + '/lockwake.sh start').then((started) => {
          const st = '' + (started || '')
          self._wakeDaemonReady = st.indexOf('STARTED') >= 0 || st.indexOf('RUNNING') >= 0
          return hooked && self._wakeDaemonReady
        })
      }).catch(() => false)
    },
    ensureAlarmDaemon() {
      if (IS_S7) { this._alarmDaemonPending = false; return Promise.resolve(false) }
      const self = this
      this._alarmDaemonPending = true
      this._daemonT0 = Date.now()
      const dir = this.WD()
      const script = this.buildAlarmDaemon()
      // 重部署不杀活铃：mv 原子覆写不影响旧进程，start 幂等（PID 活着就 RUNNING）
      const write = 'mkdir -p ' + dir + '; cat > ' + dir + '/alarmd.sh.new << "X7ALARMEOF"\n' + script + 'X7ALARMEOF\nchmod 755 ' + dir + '/alarmd.sh.new && mv -f ' + dir + '/alarmd.sh.new ' + dir + '/alarmd.sh && sh -n ' + dir + '/alarmd.sh || exit 2; '
      const hook = this.hookProbe()
        + 'if [ -n "$hk" ]; then mkdir -p "$(dirname "$hk")"; [ -f "$hk" ] || printf "#!/bin/sh\n" > "$hk"; '
        + 'if ! grep -q "X7-ALARM-D" "$hk" 2>/dev/null; then [ ! -f "$hk" ] || cp -p "$hk" "$hk.pre-alarmd" 2>/dev/null; '
        + 'cat >> "$hk" << "X7ALARMHOOK"\n'
        + '# >>> X7-ALARM-D: independent alarm service >>>\n'
        + 'if [ -x ' + dir + '/alarmd.sh ]; then ' + dir + '/alarmd.sh start >/dev/null 2>&1; fi\n'
        + '# <<< X7-ALARM-D <<<\n'
        + 'X7ALARMHOOK\n'
        + 'fi; chmod 755 "$hk"; echo HOOKED; else echo NOHOOK; fi'
      const p = this.sx(write + hook)
      if (!p || !p.then) { this._alarmDaemonPending = false; return Promise.resolve(false) }
      return p.then((out) => {
        const ok = ('' + (out || '')).indexOf('HOOKED') >= 0
        self._alarmHookReady = ok
        return self.syncAlarmFiles().then(() => {
          self.ensureRingPlay()
          return self.sx(dir + '/alarmd.sh start')
        }).then((started) => {
          const state = '' + (started || '')
          self._alarmDaemonReady = state.indexOf('STARTED') >= 0 || state.indexOf('RUNNING') >= 0
          self._alarmDaemonPending = false
          if (self._alarmDaemonReady) self.checkExternalAlarm()
          return self._alarmDaemonReady && ok
        }).catch(() => { self._alarmDaemonPending = false; return false })
      }).catch(() => { self._alarmDaemonPending = false; return false })
    },
    syncAlarmFiles() {
      const self = this
      const rows = this.alarms.filter((a) => /^([01]\d|2[0-3]):[0-5]\d$/.test(a.t)).map((a) => a.t + '|' + (a.on ? '1' : '0'))
      const alarmText = rows.length ? rows.join('\n') + '\n' : ''
      const dir = this.WD()
      // keepawake：有"开启中"的闹钟才让 x7os.sh 的 hourly 防 4 小时自动关机生效；一只都没有就撤掉
      const keep = rows.some((r) => r.indexOf('|1') >= 0)
      const keepCmd = keep
        ? 'touch ' + dir + '/keepawake; '
        : 'rm -f ' + dir + '/keepawake; '
      const write = 'mkdir -p ' + dir + '; cat > ' + dir + '/alarms.txt << "X7ALARMS"\n' + alarmText + 'X7ALARMS\n' + keepCmd
      return this.ringPathOf(this.ringKey).then((path) => {
        const ring = path || ''
        return self.sx(write + 'printf "%s\n" "' + ring.replace(/"/g, '') + '" > ' + dir + '/alarmd.ring')
      }).catch(() => self.sx(write))
    },
    saveConf() {
      const c = this._wxCache
      const clean = (x) => String(x === undefined || x === null ? '-' : x).replace(/[,;\n\r|]/g, '')
      const wxStr = c
        ? [c.t, c.lat, c.lon, clean(c.city), clean(c.key), clean(c.sid),
           clean(c.temp), clean(c.hi), clean(c.lo), clean(c.wind), clean(c.icon), clean(c.desc), clean(c.src)].join(',')
        : '-'
      const alarmStr = this.alarms.length
        ? this.alarms.map((a) => a.t.replace(':', ':') + ':' + (a.on ? '1' : '0')).join('|')
        : '-'
      const wxC = '-'
      const cmd = 'mkdir -p ' + this.WD() + '; printf "lock=%s\\npass=%s\\nwall=%s\\nwx=%s\\nalarm=%s\\nring=%s\\nwxc=%s\\n" '
        + '"' + (this.lockOn ? '1' : '0') + '" "' + (this.pass || '-') + '" "' + (this.wallKey || 'b0') + '" "' + wxStr + '"'
        + ' "' + alarmStr.replace(/"/g, '') + '" "' + (this.ringKey || 'r1').replace(/"/g, '') + '" "' + wxC + '"'
        + ' > ' + this.WD() + '/os.conf'
      this.sx(cmd)
      this.syncAlarmFiles()
      this.hint = this.lockOn ? '上滑 · 输入密码' : '上滑解锁'
    },

    /* ---------- 电量 ---------- */
    refreshSys() {
      const self = this
      const p = this.sx('/bin/cat /sys/class/power_supply/battery/capacity 2>/dev/null; echo ---; '
        + '/bin/cat /sys/class/power_supply/battery/status 2>/dev/null')
      if (!p || !p.then) return
      p.then((out) => {
        const parts = ('' + (out || '')).split('---')
        const cap = parseInt(('' + (parts[0] || '')).trim(), 10)
        if (!isNaN(cap)) self.bat = cap
        self.charging = ('' + (parts[1] || '')).indexOf('Charging') >= 0
        self.tickClock()
      }).catch(() => {})
    },

    buildScript() {
      const L = [
        '#!/bin/sh',
        '# 版本戳：ensureHook 用它判断设备上的脚本是不是当前这版',
        'X7OSVER=' + GUARD_VER,
        '# 锁屏守护：$DIR/state = 1 表示要显示锁屏，= 0 表示用户已解锁（不再拉起）',
        'APPID=' + this.appid,
        'VENDOR=' + VENDOR,
        'DIR=' + this.WD(),
        ...(IS_S7 ? [
          '# S7 系列固件可能没有 /userdisk/Favorite：注入目录不可写就按候选逐个探测',
          'if [ ! -d $DIR ] || [ ! -w $DIR ]; then for c in /userdisk/Favorite/OS /userdisk/.os /data/.x7os /tmp/.x7os; do mkdir -p $c 2>/dev/null; if [ -w $c ]; then DIR=$c; break; fi; done; fi',
        ] : []),
        'CLI=' + CLI,
        'SELFID=$DIR/selfid',
        '# selfid 运行时覆盖 APPID：只认 15~17 位数字且包真的存在',
        'PKGD=/userdisk/secondary/miniapp/data/mini_app/pkg',
        'if [ -s $SELFID ]; then a2=$(cat $SELFID); if echo "$a2" | grep -qE "^[0-9]{15,17}$"; then if [ ! -d $PKGD ] || [ -d $PKGD/$a2 ]; then APPID=$a2; fi; fi; fi',
        '# 包存在性检查（两个 pkg 根都查）：包没了绝不能让引擎以为 HOME 还是它',
        'has_pkg(){ for r in "$PKGD" /userdata/miniapp/data/mini_app/pkg; do for s in a b; do [ -s "$r/$APPID/$s/app.js.bin" ] && return 0; done; done;',
        '  # 目录在、入口文件不在 = 装了一半（升级被中断），同样不能让它当 HOME。',
        '  if [ -d "$PKGD/$APPID" ] || [ -d "/userdata/miniapp/data/mini_app/pkg/$APPID" ]; then return 1; fi;',
        '  if [ -d "$PKGD" ] || [ -d /userdata/miniapp/data/mini_app/pkg ]; then return 1; fi; return 0; }',
        'STATE=$DIR/state',
        'LOG=$DIR/boot.log',
        'LOCKDIR=$DIR/watch.lock',
        'HID=$DIR/hidden',
        'REG=$DIR/reg.txt',
        '# 激活门控：reg.txt=1 才算已激活；未激活不上锁、不抓按键、不抢 HOME，',
        '# 开机只把应用拉起来，页面自己显示激活页。reg.txt 缺失或损坏按未激活处理。',
        '# reg=1 还要求包目录里有 .x7dyn（卸载会连包目录一起删，',
        '# 卸载后残留的 reg=1 靠它拦下，重装后打开仍停在激活页）。',
        'has_dyn(){ [ -f "$PKGD/$APPID/.x7dyn" ] && return 0; [ -f "/userdata/miniapp/data/mini_app/pkg/$APPID/.x7dyn" ] && return 0; return 1; }',
        'regok(){ [ -f $REG ] && [ "$(cat $REG 2>/dev/null)" = "1" ] && has_dyn; }',
        'ONF=$DIR/on',
        'HB=$DIR/hb',
        'FAIL=$DIR/fail',
        'DB=/userdata/miniapp/data/mini_app/pkg/packages.json',
        'CRON=/var/spool/cron/crontabs/root',
        'ANIM=$DIR/bootanim',
        'RD=$DIR/ready',
        'SOFT=$DIR/softoff',
        'PWRW=$DIR/pw',
        'BAT=/sys/class/power_supply/battery',
        'capv(){ v=; { read -r v <$BAT/capacity; } 2>/dev/null; case "$v" in ""|*[!0-9]*) echo 100;; *) echo $v;; esac; }',
        'charging(){ v=; { read -r v <$BAT/status; } 2>/dev/null; case "$v" in Charging|Full) return 0;; esac; return 1; }',
        '# 关机闸门：/etc 只读、crontab 在 tmpfs，脚本没有可靠的常驻执行点；',
        '# 库里没有可用 HOME 就过夜，下次开机引擎找不到桌面 → 黑屏 → 用户强制断电循环。',
        '# 判据：库里没有任何 HOME，或 HOME 指向本应用但包已不在。',
        'gate(){ [ -f $DB ] || return 0;',
        '  if ! grep -q "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null || { grep -q "\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null && ! has_pkg; }; then',
        '    log "gate: db has no valid HOME -> restore vendor"; restore_home force;',
        '  fi; }',
        '# start_vendor：立即拉起厂商桌面（修库只管下次开机，当次黑屏要靠它）',
        'start_vendor(){ runT 8 $CLI start $VENDOR index >/dev/null 2>&1; log "start_vendor: desktop pulled up"; }',
        '# alive_vendor：厂商桌面是否在运行',
        'alive_vendor(){ runT 3 $CLI memoryApp 2>/dev/null | grep -q "App($VENDOR)"; }',
        '# HOME 分类就地翻回；写库一律 tmp + 校验 + mv 原子完成',
        'restore_home(){ [ -f $DB ] || return 0; [ "$1" = force ] || { [ -f $DIR/homeok ] && [ $DIR/homeok -nt $DB ] && return 0; };',
        '  cp $DB $DB.hbak 2>/dev/null;',
        '  sed -e "s/\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"[^\\"]*\\"/\\"appid\\":\\"$APPID\\",\\"b\\":false,\\"category\\":\\"\\"/" -e "s/\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"[^\\"]*\\"/\\"appid\\":\\"$VENDOR\\",\\"b\\":false,\\"category\\":\\"HOME\\"/" $DB > $DB.rtmp 2>/dev/null;',
        '  if [ -s $DB.rtmp ] && grep -q "\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB.rtmp && ! grep -q "\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB.rtmp; then',
        '    mv $DB.rtmp $DB && : > $DIR/homeok && log "restore_home: vendor home back"; return 0; fi;',
        '  rm -f $DB.rtmp;',
        '  if [ -f $DB.x7bak ] && grep -q "\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB.x7bak; then cp $DB.x7bak $DB && : > $DIR/homeok && log "restore_home: from snapshot"; return 0; fi;',
        '  log "restore_home: FAILED (db untouched)"; }',
        '# unreg：卸载退场。还原厂商 HOME、reg=0、state=0、释放按键、卸包装器、清状态标志、停 homed。',
        '# S99 钩子与引擎 PRE 块保留，reg=0 时它们只保证开机有桌面，不做接管。',
        'unreg(){ rm -f $ONF $HB; restore_home force; echo 0 >$STATE; echo 0 >$REG; ungrab_home; cap_on; busy_off; umount_wrap; umount_anim;',
        '  rm -f $DIR/nohome $DIR/giveups $DIR/rfail $DIR/fail $DIR/lastboot $DIR/pkggone $DIR/homeok $DIR/softoff;',
        '  pkill -f "x7os.sh homed" 2>/dev/null; rm -f $DIR/homed.pid; cron_del;',
        '  log "unreg: done (reg=0, hook kept as rescue)"; }',
        '# claim_home：把 HOME 分类要回来（引擎装/卸应用会重置分类，homed 每 5s 补一次）。',
        '# 周期补抢要求页面在引擎里活着（alive），页面不存在时抢了也起不来，反而成黑屏开机；',
        '# 显式接管（claim 子命令，页面自己发起）传 force 跳过该检查。',
        'claim_home(){ [ -f $DB ] || return 0; regok || return 0; [ -f $DIR/nohome ] && return 0; [ "$(cat $DIR/lastboot 2>/dev/null)" = "fail" ] && return 0; has_pkg || return 0; [ "$1" = "force" ] || alive || return 0;',
        '  grep -q "\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"" $DB 2>/dev/null || return 0;',
        '  grep -q "\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null && return 0;',
        '  # HOME 属于其他第三方应用时不抢（只让出厂商与自己的条目）',
        '  grep -q "\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null && ! grep -q "\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null && { log "claim_home: another app owns HOME -> yield"; return 0; };',
        '  n1=$(grep -o \'"category"\' $DB 2>/dev/null | wc -l); s1=$(wc -c <$DB 2>/dev/null);',
        '  sed -e "s/\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"[^\\"]*\\"/\\"appid\\":\\"$APPID\\",\\"b\\":false,\\"category\\":\\"HOME\\"/" -e "s/\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"[^\\"]*\\"/\\"appid\\":\\"$VENDOR\\",\\"b\\":false,\\"category\\":\\"X7VENDOR\\"/" $DB > $DB.ctmp 2>/dev/null;',
        '  if [ -s $DB.ctmp ] && [ "$(wc -c <$DB 2>/dev/null)" = "$s1" ] && grep -q "\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB.ctmp && ! grep -q "\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB.ctmp && [ "$(grep -o \'"category"\' $DB.ctmp 2>/dev/null | wc -l)" = "$n1" ]; then',
        '    mv $DB.ctmp $DB && log "claim_home: HOME category re-claimed (was reset)"; return 0; fi;',
        '  rm -f $DB.ctmp; log "claim_home: FAILED (db untouched)"; }',
        '# 节能：熄屏满 1 小时、电量>5%、没在充电 → 挂起 30 分钟（RTC 唤醒），不再空转轮询',
        '# 低电不再拆包装器：包装器自己是状态感知的，电量 ≤5% 会放行真关机',
        'eco(){ c=$(capv); if [ "$c" -le 5 ]; then log "eco: low battery $c -> wrapper will real-poweroff"; busy_off; return 0; fi; charging && { log "eco: skip charging"; return 0; }; log "eco: screen off 1h -> suspend 1800s"; echo +1800 > /sys/class/rtc/rtc0/wakealarm 2>/dev/null; sync; if [ -f /sys/power/state ]; then echo mem > /sys/power/state 2>/dev/null; fi; log "eco: resumed"; }',
        '# hourly：每 1h 模拟一次用户活动，按住系统"约 4 小时自动关机"计时器。',
        '# 只有用户设置过闹钟（JS 侧写的 keepawake 标志）才防关机，否则按时关机省电。',
        'hourly(){ if [ ! -f $DIR/keepawake ]; then date +%s >$DIR/lastpoke 2>/dev/null; return 0; fi; pid=$(pidof input-event-daemon 2>/dev/null); if [ -n "$pid" ]; then kill -USR1 $pid 2>/dev/null && log "hourly: SIGUSR1 [$pid]"; fi; if command -v hal-screen >/dev/null 2>&1; then /usr/bin/hal-screen on 2>/dev/null; sleep 0.1; /usr/bin/hal-screen off 2>/dev/null; log "hourly: screen blink 0.1s"; fi; date +%s >$DIR/lastpoke 2>/dev/null; on=$(screen_on); pre=$on; }',
        '# 假关机：包装器最顶上是关机闸门；之后只有锁定态（state=1 且 reg=1 且包在）',
        '# 才把关机换成"写标记+熄屏+挂起 30 分钟"，其余情况一律真关机。',
        '# 闸门独立于守护进程与页面：watch/homed 全被杀，关机路上库照样被修好。',
        'wrap_make(){ mkdir -p $PWRW; cat > $PWRW/system_power_off << "PWEOF"',
        '#!/bin/sh',
        '# X7OS 关机闸门：无 HOME（或 HOME 指向不存在的包）就原子还原厂商桌面；失败不动库',
        'X7DB=/userdata/miniapp/data/mini_app/pkg/packages.json',
        'X7A=' + this.appid,
        'if [ -s "$X7DB" ]; then',
        '  nok=0; grep -q \'"category"[ ]*:[ ]*"HOME"\' "$X7DB" 2>/dev/null || nok=1',
        '  if [ "$nok" = "0" ] && grep -q \'"appid"[ ]*:[ ]*"$X7A"[^}]*"category"[ ]*:[ ]*"HOME"\' "$X7DB" 2>/dev/null \\',
        '     && [ ! -s "/userdisk/secondary/miniapp/data/mini_app/pkg/$X7A/a/app.js.bin" ] \\',
        '     && [ ! -s "/userdisk/secondary/miniapp/data/mini_app/pkg/$X7A/b/app.js.bin" ] \\',
        '     && [ ! -s "/userdata/miniapp/data/mini_app/pkg/$X7A/a/app.js.bin" ] \\',
        '     && [ ! -s "/userdata/miniapp/data/mini_app/pkg/$X7A/b/app.js.bin" ]; then nok=1; fi',
        '  if [ "$nok" = "1" ]; then',
        '    sed -e \'s/"appid"[ ]*:[ ]*"8080222437664451"[^}]*"category"[ ]*:[ ]*"[^"]*"/"appid":"8080222437664451","b":false,"category":"HOME"/\' "$X7DB" > "$X7DB.gate" 2>/dev/null',
        '    if grep -q \'"appid"[ ]*:[ ]*"8080222437664451"[^}]*"category"[ ]*:[ ]*"HOME"\' "$X7DB.gate" 2>/dev/null; then mv -f "$X7DB.gate" "$X7DB"; sync; else rm -f "$X7DB.gate"; fi',
        '  fi',
        'fi',
        '# 库本身坏了（sed 补不回 HOME）→ 回滚 JS 接管前的快照（x7bak，有厂商 HOME 才用）',
        'if ! grep -q \'"category"[ ]*:[ ]*"HOME"\' "$X7DB" 2>/dev/null && [ -s "$X7DB.x7bak" ] \\',
        '   && grep -q \'"appid"[ ]*:[ ]*"8080222437664451"[^}]*"category"[ ]*:[ ]*"HOME"\' "$X7DB.x7bak" 2>/dev/null; then',
        '  cp "$X7DB.x7bak" "$X7DB"; sync',
        'fi',
        'W=' + this.WD(),
        'c=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)',
        'case "$c" in ""|*[!0-9]*) c=100;; esac',
        'st=""; [ -f "$W/state" ] && read -r st <"$W/state" 2>/dev/null',
        'rg=""; [ -f "$W/reg.txt" ] && read -r rg <"$W/reg.txt" 2>/dev/null',
        'pk=0; for s in a b; do for r in /userdisk/secondary/miniapp/data/mini_app/pkg /userdata/miniapp/data/mini_app/pkg; do [ -s "$r/$X7A/$s/app.js.bin" ] && pk=1; done; done',
        '# reg=1 需配合包目录里的 .x7dyn（防卸载后残留的 reg=1 误判）',
        'dy=0; for r in /userdisk/secondary/miniapp/data/mini_app/pkg /userdata/miniapp/data/mini_app/pkg; do [ -f "$r/$X7A/.x7dyn" ] && dy=1; done',
        '# 页面 90s 内没有心跳（fgw）= 页面已不在前台，state/reg 按残影处理，走真关机',
        'fw=0; [ -f "$W/fgw" ] && read -r fw <"$W/fgw" 2>/dev/null',
        'case "$fw" in ""|*[!0-9]*) fw=0;; esac',
        'now=$(date +%s)',
        'if [ "$c" -le 5 ] || [ "$rg" != "1" ] || [ "$st" != "1" ] || [ "$pk" != "1" ] || [ "$dy" != "1" ] || [ ! -f "$W/x7os.sh" ] || [ $((now - fw)) -ge 90 ]; then sync; poweroff; exit 0; fi',
        'echo fake-poweroff >> "$W/power.log"',
        'echo 1 > "$W/softoff"',
        '/usr/bin/hal-screen off 2>/dev/null',
        '/usr/bin/len_onoff.sh off 2>/dev/null',
        'echo +1800 > /sys/class/rtc/rtc0/wakealarm 2>/dev/null',
        'sync',
        'if [ -f /sys/power/state ]; then echo mem > /sys/power/state 2>/dev/null; fi',
        'exit 0',
        'PWEOF',
        'chmod 755 $PWRW/system_power_off; }',
        'mount_wrap(){ wrap_make; mount | grep -q "$PWRW/system_power_off" && return 0; mount --bind $PWRW/system_power_off /usr/bin/system_power_off 2>/dev/null && log "power wrapper bound" || log "power wrapper bind failed"; }',
        'umount_wrap(){ umount /usr/bin/system_power_off 2>/dev/null; }',
        '# /tmp/mp3playing 是自动关机脚本的忙标志：锁屏熄屏时挂上就不真关机，省电交给 eco()',
        'MB=$DIR/mybusy',
        'busy_on(){ if [ ! -f $MB ]; then [ -f /tmp/mp3playing ] || { : > /tmp/mp3playing; echo 1 > $MB; }; fi; }',
        'busy_off(){ if [ -f $MB ]; then rm -f /tmp/mp3playing $MB; fi; }',
        '# ---- 锁屏时用 EVIOCGRAB 掐掉 Home 键、旗标文件掐掉笔头扫词，解锁时释放 ----',
        'HOMEEV=/dev/input/event3',
        'CAPF=/tmp/.Capture_not_enable',
        'grab_home(){ command -v evtest >/dev/null 2>&1 || return 0; pidof evtest >/dev/null 2>&1 && return 0; setsid sh -c "exec evtest --grab $HOMEEV </dev/zero >/dev/null 2>&1" >/dev/null 2>&1 & };',
        'ungrab_home(){ killall evtest >/dev/null 2>&1; };',
        '# CaptureFrame 见到旗标文件就跳过扫描；引擎切前台会删它，所以要反复补',
        'cap_off(){ [ -f $CAPF ] || : > $CAPF; };',
        'cap_on(){ [ -f $CAPF ] && rm -f $CAPF; };',
        '# 开机钩子路径按固件探测，探测不到再用 X7 的默认值（见页面里的 hookProbe）',
        'hk=$(grep -ohE "/userdisk/[A-Za-z0-9_/.-]+[.]sh" /etc/init.d/S99_run_test_scripts 2>/dev/null | head -n 1)',
        '[ -n "$hk" ] || hk=$(grep -ohE "/userdisk/[A-Za-z0-9_/.-]+[.]sh" /etc/init.d/S* 2>/dev/null | head -n 1)',
        '[ -n "$hk" ] || hk=/userdisk/skip_re/skip_login.sh',
        'SKIP=$hk',
        '[ -x $CLI ] || CLI=$(command -v miniapp_cli 2>/dev/null || echo /usr/bin/miniapp_cli)',
        '# 所有外部命令必须有硬超时（miniapp_cli 可能卡在调试 socket 上永不返回）',
        'TMO=/bin/timeout',
        '[ -x $TMO ] || TMO=',
        'log(){ printf "%s up=%s %s\\n" "$(date +%H:%M:%S)" "$(cut -d" " -f1 /proc/uptime)" "$*" >>$LOG; }',
        '# runT <秒> <命令...>：没有 timeout 的固件退化为后台跑+到点 kill，绝不允许永不返回',
        'runT(){ s=$1; shift; if [ -n "$TMO" ]; then $TMO $s "$@"; else "$@" & p=$!; i=0; while [ $i -lt $((s*4)) ]; do kill -0 $p 2>/dev/null || break; sleep 0.25; i=$((i+1)); done; kill -9 $p 2>/dev/null; fi; }',
        ...(IS_S7 ? [
          'alive(){ runT 3 $CLI memoryApp 2>/dev/null | grep -q "App($APPID)"; }',
        ] : [
          'alive(){ pidof miniapp >/dev/null 2>&1 || return 1; runT 3 $CLI memoryApp 2>/dev/null | grep -q "App($APPID)"; }',
        ]),
        'start_os(){ has_pkg || { log "start: not installed(appid=$APPID) -> skip"; return 1; }; out=$(runT 8 $CLI start $APPID index 2>&1); case "$out" in *"not installed"*) log "start: engine says not installed -> restore vendor"; restore_home force; return 1;; esac; echo "$out" | grep -q \'"ret": 0\' || { log "start reject(appid=$APPID): $out"; return 1; }; i=0; while [ $i -lt 4 ]; do alive && { rm -f $DIR/rfail; return 0; }; i=$((i+1)); sleep 0.3; done; log "start no-alive(appid=$APPID): $out"; return 1; }',
        '# 唤醒只置 state + start_os，绝不碰背光；state=1 时 Home 键已被独占，锁屏不会被顶掉。',
        '# fgw（前台见证）由页面每 10s 刷新：st=1 但 fgw 过期 = 前台不是锁屏，唤醒后与运行期各核对一次。',
        'fg_stale(){ r=; { read -r r <$DIR/fgw; } 2>/dev/null; case "$r" in ""|*[!0-9]*) return 0;; esac; [ $(( $(date +%s) - r )) -gt 40 ]; }',
        '# 屏幕亮灭检测：快路径读背光节点，慢路径 hal-screen',
        ...(IS_S7 ? [
          '# S7 屏幕检测：背光节点路径各固件不同，用 glob；权威源依次 hal-screen → fb0/blank → 视为亮',
          'screen_fast(){ for bl in /sys/class/backlight/*/brightness /sys/class/leds/lcd-backlight/brightness; do b=; { read -r b <$bl; } 2>/dev/null; case "$b" in ""|*[!0-9]*) continue;; esac; if [ "$b" -gt 0 ]; then echo 1; return; fi; done; return 2; }',
          'screen_slow(){ if command -v hal-screen >/dev/null 2>&1; then runT 2 hal-screen state 2>/dev/null | grep -q "screen_state:0" && { echo 1; return 0; }; echo 0; return 0; fi; bl2=$(cat /sys/class/graphics/fb0/blank 2>/dev/null); case "$bl2" in "") echo 1;; 0) echo 1;; *) echo 0;; esac; }',
        ] : [
          'BL=/sys/class/backlight/backlight/brightness',
          'screen_fast(){ [ -f $BL ] || return 2; b=; { read -r b <$BL; } 2>/dev/null; case "$b" in ""|*[!0-9]*) return 2;; esac; if [ "$b" -gt 0 ]; then echo 1; else echo 0; fi; }',
          'screen_slow(){ runT 2 /usr/bin/hal-screen state 2>/dev/null | grep -q "screen_state:0" && { echo 1; return 0; }; echo 0; }',
        ]),
        'FAST=0',
        'screen_on(){ if [ "$FAST" = "1" ]; then r=$(screen_fast); case "$r" in 0|1) echo $r; return;; esac; fi; screen_slow; }',
        'mount_anim(){ [ -f $ANIM/logo.bmp ] || return 0; mount | grep -q youdao_startup_logo && return 0; mount --bind $ANIM/logo.bmp /etc/miniapp/resources/youdao_startup_logo.bmp && log "anim bound" || log "anim bind failed"; }',
        'umount_anim(){ umount /etc/miniapp/resources/youdao_startup_logo.bmp 2>/dev/null; umount /etc/miniapp/resources/boot_animation 2>/dev/null; }',
        'spawn_watch(){ [ -f $DIR/x7os.sh ] || { log "watch: script missing"; return 0; }; if [ -d $LOCKDIR ]; then wp=$(cat $LOCKDIR/pid 2>/dev/null); if [ -n "$wp" ] && kill -0 $wp 2>/dev/null; then return 0; fi; rm -rf $LOCKDIR; log "stale lock removed"; fi; setsid sh $DIR/x7os.sh watch >>$LOG 2>&1 & log "watch spawned"; }',
        'homed_start(){ [ -f $DIR/x7os.sh ] || return 0; if [ -f $DIR/homed.pid ]; then hp=$(cat $DIR/homed.pid 2>/dev/null); case "$hp" in ""|*[!0-9]*) ;; *) kill -0 $hp 2>/dev/null && return 0;; esac; fi; setsid sh $DIR/x7os.sh homed >>$LOG 2>&1 & log "homed spawned"; }',
        'homed_loop(){ echo $$ >$DIR/homed.pid; trap "rm -f $DIR/homed.pid" EXIT; log "homed start pid=$$"; w=0;',
        '  while :; do',
        '    # 未激活或包已不在 → 退出（库里没 HOME 先修一把；桌面由 watch 兜底）',
        '    if ! regok || ! has_pkg; then',
        '      if [ -f $DB ] && ! grep -q "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null; then restore_home force; fi;',
        '      has_pkg || start_vendor; log "homed: inactive -> exit"; exit 0;',
        '    fi;',
        '    if [ -f $DB ] && ! grep -q "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null; then',
        '      log "homed: db has NO home -> RESTORE vendor home + pull it up"; restore_home force; echo 0 >$STATE; start_vendor;',
        '    fi;',
        '    w=$((w+1)); if [ $((w % 5)) -eq 0 ]; then claim_home; fi;',
        '    if [ $((w % 30)) -eq 0 ]; then [ -d $LOCKDIR ] || spawn_watch; fi;',
        '    sleep 1;',
        '  done; }',
        '# respawn：重装后清掉旧守护进程与旧旗标再拉新守护（老代码会残留在内存里跑）',
        'respawn(){',
'  need=0; [ -f $DIR/pkggone ] && need=1;',
'  if [ -d $LOCKDIR ]; then wp=$(cat $LOCKDIR/pid 2>/dev/null); [ -n "$wp" ] && ! kill -0 $wp 2>/dev/null && need=1; else need=1; fi;',
'  hp=$(cat $DIR/homed.pid 2>/dev/null); if [ -n "$hp" ] && kill -0 $hp 2>/dev/null; then :; else need=1; fi;',
'  if [ "$need" = "1" ]; then',
'    log "respawn: reinstall reconcile (pkggone=$([ -f $DIR/pkggone ] && echo y || echo n) watch=$([ -d $LOCKDIR ] && echo on || echo off) homed=$([ -n "$hp" ] && kill -0 $hp 2>/dev/null && echo on || echo off))";',
'    wp=$(cat $LOCKDIR/pid 2>/dev/null); [ -n "$wp" ] && kill -9 $wp 2>/dev/null;',
'    [ -n "$hp" ] && kill -9 $hp 2>/dev/null;',
'    pkill -f "x7os.sh watch" 2>/dev/null; pkill -f "x7os.sh homed" 2>/dev/null;',
'    rm -f $DIR/pkggone $DIR/nohome $DIR/giveups $DIR/rfail $DIR/homed.pid; rm -rf $LOCKDIR;',
'  fi;',
'  spawn_watch; homed_start; log "respawn: watch/homed ensured (reconciled=$need)"; }',
'cron_add(){ [ -f $CRON ] || return 0; grep -q X7OS-GUARD $CRON && return 0; cp $CRON $CRON.bak.$(date +%s) 2>/dev/null; printf "%s\\n" "# X7OS-GUARD rescue" "* * * * * [ -f $ONF ] && sh $DIR/x7os.sh rescue >>$LOG 2>&1" >>$CRON; killall -HUP crond 2>/dev/null; log "cron added"; }',
        'cron_del(){ [ -f $CRON ] || return 0; grep -q X7OS-GUARD $CRON || return 0; sed -i "/X7OS-GUARD/d" $CRON; killall -HUP crond 2>/dev/null; }',
        '# PRE：开机自愈块 —— 装进引擎自己的 init 脚本（早于引擎读 packages.json 执行）。',
        '# 卸载/重装窗口期：系统只删/重加我们的条目，厂商桌面停留在降级分类 X7VENDOR，',
        '# 库里没有任何 HOME 分类 → 引擎开机等不到 HOME 应用 → 卡 LOGO。此块在引擎读库前把厂商还原成 HOME。',
        'pre_block(){ cat << \'PREEOF\'',
        '# >>> X7OS-PRE >>> (x7os.sh: 引擎读库前自愈 packages.json，无 HOME 时还原厂商桌面)',
        'X7DB=/userdata/miniapp/data/mini_app/pkg/packages.json',
        'if [ -s "$X7DB" ] && ! grep -q \'"category"[ ]*:[ ]*"HOME"\' "$X7DB" 2>/dev/null; then',
        '  sed -e \'s/"appid"[ ]*:[ ]*"' + VENDOR + '"[^}]*"category"[ ]*:[ ]*"[^"]*"/"appid":"' + VENDOR + '","b":false,"category":"HOME"/\' "$X7DB" > "$X7DB.pre" 2>/dev/null || true',
        '  if grep -q \'"appid"[ ]*:[ ]*"' + VENDOR + '"[^}]*"category"[ ]*:[ ]*"HOME"\' "$X7DB.pre" 2>/dev/null; then mv -f "$X7DB.pre" "$X7DB" 2>/dev/null || true; else rm -f "$X7DB.pre" 2>/dev/null || true; fi',
        'fi',
        'true',
        '# <<< X7OS-PRE <<<',
        'PREEOF',
        '}',
        'pre_clean(){ [ -f "$1" ] || return 0; sed -i \'/X7OS-PRE/,/X7OS-PRE/d\' "$1" 2>/dev/null; return 0; }',
        'pre_install(){',
        '  eng=$(grep -lE \'miniapp|CaptureFrame\' /etc/init.d/S* 2>/dev/null | sort | head -n 1)',
        '  tgt=""; [ -n "$eng" ] && [ -f "$eng" ] && [ -w "$eng" ] && grep -qIm1 . "$eng" 2>/dev/null && tgt=$eng',
        '  if [ -z "$tgt" ] && [ -w /etc/init.d/ ]; then tgt=/etc/init.d/S03x7lockpre.sh; printf \'#!/bin/sh\\n\' >$tgt 2>/dev/null || tgt=""; fi',
        '  [ -n "$tgt" ] || { log "pre_install: no target"; return 0; }',
        '  pre_clean "$tgt"',
        '  cp "$tgt" "$(dirname "$tgt")/.$(basename "$tgt").x7bak.$(date +%s)" 2>/dev/null',
        '  { head -n 1 "$tgt" 2>/dev/null; pre_block; tail -n +2 "$tgt" 2>/dev/null; } > "$tgt.pnew" 2>/dev/null || { rm -f "$tgt.pnew"; log "pre_install: write FAIL"; return 0; }',
        '  mv -f "$tgt.pnew" "$tgt" && chmod 755 "$tgt"',
        '  grep -q X7OS-PRE "$tgt" 2>/dev/null && log "pre_install: ok $tgt" || log "pre_install: FAIL $tgt"; }',
        '# rescue：watch 被卡死的命令拖住时，靠心跳把它判死并换一个新的（cron 每分钟跑一次）',
        'rescue(){ [ -f $ONF ] || exit 0; homed_start;',
        '  # 包没了：退场 + 拉厂商桌面（unreg 会清掉 ONF，cron 之后不再进来）',
        '  if ! has_pkg; then log "rescue: package gone -> unreg + vendor"; unreg; start_vendor; spawn_watch; exit 0; fi;',
        '  if [ -f $DIR/nohome ]; then restore_home force; start_vendor; spawn_watch; exit 0; fi;',
        '  st=$(cat $STATE 2>/dev/null); case "$st" in 0|1) ;; *) st=1;; esac; now=$(date +%s); wp=$(cat $LOCKDIR/pid 2>/dev/null); hb=$(cat $HB 2>/dev/null);',
        '  if [ -n "$wp" ] && kill -0 $wp 2>/dev/null; then if [ -n "$hb" ] && [ $((now - hb)) -gt 45 ]; then log "watch stale $((now - hb))s -> kill $wp"; kill -9 $wp 2>/dev/null; rm -rf $LOCKDIR; fi; fi;',
        '  [ "$st" = "1" ] || { spawn_watch; exit 0; };',
        '  if alive; then rm -f $DIR/rfail; spawn_watch; exit 0; fi;',
        '  rf=$(cat $DIR/rfail 2>/dev/null); case "$rf" in ""|*[!0-9]*) rf=0;; esac; rf=$((rf+1)); echo $rf >$DIR/rfail; log "rescue -> start (rfail=$rf)"; start_os; sleep 1; spawn_watch;',
        '  if [ $rf -ge 3 ]; then log "rescue: 3 fails -> vendor home"; restore_home force; ungrab_home; cap_on; busy_off; echo 0 >$STATE; start_vendor; fi; }',
        'watch(){ if [ -d $LOCKDIR ]; then wp=$(cat $LOCKDIR/pid 2>/dev/null); if [ -n "$wp" ] && kill -0 $wp 2>/dev/null; then exit 0; fi; rm -rf $LOCKDIR; fi; mkdir $LOCKDIR 2>/dev/null || exit 0; echo $$ >$LOCKDIR/pid; trap "rm -rf $LOCKDIR" EXIT; date +%s >$HB;',
        '  FAST=0; f=$(screen_fast); s=$(screen_slow); case "$f" in 0|1) FAST=1; SLP=0.02;; *) if [ -n "$f" ] && [ "$f" = "$s" ]; then FAST=1; SLP=0.02; else SLP=0.3; fi;; esac;',
        '  pre=$(screen_on); pst=""; [ -f $STATE ] && { read -r pst <$STATE; }; log "watch start pid=$$ pre=$pre st=$pst fast=$FAST f=$f s=$s appid=$APPID";',
        '  n=0; k=0; lst=0; off0=0; now=$(date +%s);',
        '  while :; do',
        '    # 未激活或包没了 → 退场一次后转保底模式：只在库里没 HOME 时修回厂商，',
        '    # 不接管、不抢位，常驻到关机。',
        '    if ! regok || ! has_pkg; then',
        '      if [ ! -f $DIR/pkggone ]; then',
        '        if regok; then log "watch: package gone -> unreg"; else log "watch: not active -> rescue mode"; fi;',
        '        unreg; : > $DIR/pkggone; has_pkg || start_vendor;',
        '      fi;',
        '      if [ -f $DB ] && ! grep -q "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null; then log "watch(rescue): no HOME in db -> repair"; restore_home force; fi;',
        '      k=$((k+1)); [ $((k % 12)) -eq 1 ] && { now=$(date +%s); echo $now >$HB; };',
        '      sleep 5; continue;',
        '    fi;',
        '    [ -f $DIR/pkggone ] && { log "package back"; rm -f $DIR/pkggone; };',
        '    if [ -f $DIR/nohome ]; then',
        '      # 已交还厂商：不抢前台不 grab，但保持运行',
        '      # state=0 + mount_wrap：交还态关机走真关机，闸门仍然在场',
        '      [ $((k % 60)) -eq 1 ] && restore_home;',
        '      ungrab_home; cap_on; busy_off; echo 0 >$STATE; mount_wrap;',
        '      k=$((k+1)); [ $((k % 12)) -eq 1 ] && { now=$(date +%s); echo $now >$HB; };',
        '      sleep 5; continue;',
        '    fi;',
        '    k=$((k+1)); if [ $((k % 10)) -eq 1 ]; then now=$(date +%s); echo $now >$HB; fi;',
        '    st=0; [ -f $STATE ] && { st=""; read -r st <$STATE; case "$st" in 0) st=0;; *) st=1;; esac; }; hid=0; [ -f $HID ] && { hid=""; read -r hid <$HID; case "$hid" in 1) hid=1;; *) hid=0;; esac; };',
        '    if [ "$st" = "1" ] && regok; then grab_home; cap_off; [ "$on" = "0" ] && busy_on; else ungrab_home; cap_on; busy_off; fi;',
        '    if [ "$FAST" = "1" ] && [ $((k % 10)) -ne 0 ]; then on=$(screen_fast); else on=$(screen_slow); fi;',
        '    if [ "$pre" = "1" ] && [ "$on" = "0" ]; then off0=$now;',
        '      if regok && [ "$st" != "1" ]; then echo 1 >$STATE; st=1; log "screen off -> arm lock"; start_os; lst=$now; sleep 1;',
        '      elif regok && ! alive; then log "screen off -> re-arm (dead)"; start_os; lst=$now; sleep 1; fi;',
        '    elif [ "$pre" = "0" ] && [ "$on" = "1" ]; then off0=0; stx=$(cat $STATE 2>/dev/null); if regok && [ "$stx" = "1" ]; then st=1; log "power wake -> lock"; start_os; lst=$now; sleep 1.2; [ "$(cat $STATE 2>/dev/null)" = "1" ] && fg_stale && { log "wake: fg witness stale -> relock again"; start_os; lst=$now; }; sleep 1; fi;',
        '    elif [ "$st" = "1" ]; then',
        '      if [ "$hid" = "1" ]; then echo 0 >$HID; log "hidden -> relock"; start_os; lst=$now; sleep 0.6;',
        '      elif [ "$on" = "0" ] && [ "$off0" -gt 0 ] && [ $((now - off0)) -ge 3600 ] && [ $((k % 40)) -eq 1 ]; then hourly; eco; off0=$(date +%s);',
        '      elif [ "$pst" != "1" ]; then log "state=1 -> start"; start_os; lst=$now; sleep 0.6;',
        '      elif [ "$on" = "0" ] && [ "$off0" -gt 0 ] && [ $((now - lst)) -ge 5 ] && ! alive; then log "locked+off -> re-arm (dead)"; start_os; lst=$now; sleep 0.6;',
        '      elif [ "$on" = "1" ] && [ $((now - lst)) -ge 6 ] && fg_stale; then log "fg witness stale -> relock"; start_os; lst=$now; sleep 0.6;',
        '      elif [ "$on" = "1" ] && [ $((now - lst)) -ge 4 ] && [ $((k % 5)) -eq 0 ] && ! alive; then n=$((n+1)); [ $((n % 20)) -eq 1 ] && log "relaunch #$n"; start_os; lst=$now; sleep 0.6; fi; fi;',
        '    if [ "$st" != "1" ] && [ "$on" = "0" ] && [ "$off0" -gt 0 ] && [ $((now - off0)) -ge 3600 ] && [ $((k % 40)) -eq 1 ]; then hourly; off0=$(date +%s); fi;',
        '    pst=$st; pre=$on; sleep $SLP; done; }',
        '# boot：连续拉不起就把桌面还给厂商（走 S99 钩子，不依赖页面能否渲染）',
        'give_up(){ echo 1 >$DIR/nohome; g=$(cat $DIR/giveups 2>/dev/null); case "$g" in ""|*[!0-9]*) g=0;; esac; echo $((g+1)) >$DIR/giveups; ungrab_home; cap_on; restore_home force; echo 0 >$STATE; runT 6 $CLI start $VENDOR index >/dev/null 2>&1; log "give up: vendor home (times=$((g+1)))"; }',
        '# boot 双模式：已激活（reg=1 且包在且库里有我们的条目）→ 接管开机：',
        '# 收回 HOME、上锁、拉锁屏、40s 就绪判定，就绪不了自动还桌面；',
        '# 未激活/包没了/库里没我们的条目/别的应用占着 HOME → 保底模式：',
        '# 只保证开机有桌面（修库+拉起并核实厂商桌面），不接管。',
        'boot(){ mkdir -p $DIR; mode=take;',
        '  if [ -f $DB ] && ! grep -q "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null; then log "boot: no HOME in db -> restore vendor first"; restore_home force; fi;',
        '  if [ -f $DB ] && grep -q "\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null && ! has_pkg; then log "boot: HOME is ours but pkg gone -> restore vendor"; restore_home force; fi;',
        '  if regok && has_pkg && grep -q "\\"appid\\"[ ]*:[ ]*\\"$APPID\\"" $DB 2>/dev/null; then :; else mode=rescue; fi;',
        '  if [ -f $DB ] && ! grep -q "\\"appid\\"[ ]*:[ ]*\\"$APPID\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null && ! grep -q "\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null && grep -q "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null; then mode=rescue; log "boot: another lockscreen owns HOME -> yield"; fi;',
        '  if [ "$mode" = "rescue" ]; then',
        '    log "boot: rescue mode (reg=$(cat $REG 2>/dev/null))";',
        '    # 包已不在而 reg=1 是卸载残留，这里补写 reg=0',
        '    if ! has_pkg && [ "$(cat $REG 2>/dev/null)" = "1" ]; then echo 0 >$REG; log "boot(rescue): pkg gone -> reg=0"; fi;',
        '    echo 0 >$STATE; echo 0 >$HID; ungrab_home; cap_on; busy_off;',
        '    if ! [ -f $DB ] || grep -q "\\"appid\\"[ ]*:[ ]*\\"$VENDOR\\"[^}]*\\"category\\"[ ]*:[ ]*\\"HOME\\"" $DB 2>/dev/null || ! grep -q "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null; then',
        '      start_vendor;',
        '      v=0; while [ $v -lt 6 ]; do sleep 3; alive_vendor && { log "boot(rescue): vendor desktop up"; break; }; v=$((v+1)); [ $((v % 2)) -eq 0 ] && start_vendor; done;',
        '      [ $v -ge 6 ] && log "boot(rescue): vendor NOT up after retries (db already fixed)";',
        '    fi;',
        '    spawn_watch; return 0;',
        '  fi;',
        '  date +%s >$DIR/boot_epoch; rm -f $RD;',
        '  echo 1 >$STATE; echo 0 >$HID; grab_home; cap_off; log "boot begin (takeover)"; mount_anim; mount_wrap; busy_on;',
        '  claim_home force;',
        '  spawn_watch; homed_start;',
        '  [ -f $DIR/nohome ] && { log "boot: nohome set -> vendor mode"; ungrab_home; cap_on; busy_off; restore_home force; echo fail >$DIR/lastboot; start_vendor; return 0; };',
        '  i=0; while [ $i -lt 30 ]; do if alive; then log "boot: alive try=$i"; break; fi; if start_os; then log "boot: start ok try=$i"; break; fi; i=$((i+1)); [ $((i % 10)) -eq 1 ] && log "boot retry $i"; sleep 0.5; done;',
        '  j=0; r=0; shown=0;',
        '  while [ $j -lt 80 ]; do r=""; { read -r r <$RD; } 2>/dev/null; case "$r" in ""|*[!0-9]*) r=0;; esac; [ "$r" -gt 0 ] && break;',
        '    if [ $j -ge 20 ] && [ "$shown" = "0" ]; then shown=1; log "boot: 10s no ready -> show vendor while waiting"; runT 6 $CLI start $VENDOR index >/dev/null 2>&1; fi;',
        '    j=$((j+1)); sleep 0.5; done;',
        '  if [ "$r" -gt 0 ]; then log "boot: page ready +$((j/2))s"; echo 0 >$FAIL; echo ok >$DIR/lastboot; else',
        '    f=$(cat $FAIL 2>/dev/null); case "$f" in ""|*[!0-9]*) f=0;; esac; f=$((f+1)); echo $f >$FAIL; echo fail >$DIR/lastboot; log "boot: page NOT ready in 40s fail#$f";',
        '    if [ $f -ge 2 ]; then give_up; else runT 6 $CLI start $VENDOR index >/dev/null 2>&1; log "boot: vendor shown as fallback"; fi; fi; log "boot end try=$i ready=$j"; }',
        '# install：激活注册。先清掉保底期残留的标志，写 reg=1 与 .x7dyn',
        '# （S99 钩子据此从保底切回接管），再装钩子/包装器/守护。',
        ...(IS_S7 ? [
          '# S7：三级探测都没找到钩子且 /etc/init.d 可写（Buildroot rcS 会跑 S*）→ 自建 S99x7lock.sh；都没有就如实报 FAIL nohook',
          'install(){ mkdir -p $DIR; touch $ONF; if [ -z "$hk" ] && [ -w /etc/init.d ]; then SKIP=/etc/init.d/S99x7lock.sh; printf "#!/bin/sh\\n" >$SKIP; fi; if [ -z "$SKIP" ]; then echo "FAIL nohook"; exit 0; fi; mkdir -p ${SKIP%/*} 2>/dev/null; rm -f $DIR/pkggone $DIR/nohome $DIR/giveups $DIR/rfail $DIR/fail $DIR/lastboot $DIR/homeok $DIR/softoff $HB; echo 1 >$REG; for r in "$PKGD" /userdata/miniapp/data/mini_app/pkg; do [ -d "$r/$APPID" ] && echo 1 > "$r/$APPID/.x7dyn" 2>/dev/null; done; log "install: witness written"; [ -f $SKIP ] || printf "#!/bin/sh\\n" >$SKIP; if ! grep -q X7OS-GUARD $SKIP 2>/dev/null; then cp $SKIP $SKIP.bak.$(date +%s) 2>/dev/null; printf "%s\\n" "# >>> X7OS-GUARD >>>" "if [ -f $DIR/x7os.sh ]; then sh $DIR/x7os.sh boot >>$LOG 2>&1 & fi" "# <<< X7OS-GUARD <<<" >>$SKIP; fi; chmod 755 $DIR/x7os.sh; chmod 755 $SKIP; echo 1 >$STATE; if grep -q X7OS-GUARD $SKIP && [ -x $SKIP ]; then echo "OK $SKIP"; else echo "FAIL $SKIP"; fi; mount_wrap; spawn_watch; homed_start; cron_add; pre_install; }',
        ] : [
        'install(){ mkdir -p $DIR; mkdir -p ${SKIP%/*} 2>/dev/null; rm -f $DIR/pkggone $DIR/nohome $DIR/giveups $DIR/rfail $DIR/fail $DIR/lastboot $DIR/homeok $DIR/softoff $HB; touch $ONF; echo 1 >$REG; for r in "$PKGD" /userdata/miniapp/data/mini_app/pkg; do [ -d "$r/$APPID" ] && echo 1 > "$r/$APPID/.x7dyn" 2>/dev/null; done; log "install: witness written"; [ -f $SKIP ] || printf "#!/bin/sh\\n" >$SKIP; if ! grep -q X7OS-GUARD $SKIP 2>/dev/null; then cp $SKIP $SKIP.bak.$(date +%s) 2>/dev/null; printf "%s\\n" "# >>> X7OS-GUARD >>>" "if [ -f $DIR/x7os.sh ]; then sh $DIR/x7os.sh boot >>$LOG 2>&1 & fi" "# <<< X7OS-GUARD <<<" >>$SKIP; fi; chmod 755 $DIR/x7os.sh; chmod 755 $SKIP; echo 1 >$STATE; if grep -q X7OS-GUARD $SKIP && [ -x $SKIP ]; then echo "OK $SKIP"; else echo "FAIL $SKIP"; fi; mount_wrap; spawn_watch; homed_start; cron_add; pre_install; }',
        ]),
        '# uninstall：退场（unreg）+ 拉起厂商桌面；S99 钩子与 PRE 块保留做开机保底。',
        'uninstall(){ unreg; start_vendor; echo OK; }',
        'case "$1" in',
        '  boot) boot;;',
        '  watch) watch;;',
        '  homed) homed_loop;;',
        '  claim) claim_home force;;',
        '  homestart) homed_start;;',
        '  rescue) rescue;;',
        '  install) install;;',
        '  uninstall) uninstall;;',
        '  preinstall) pre_install;;',
        '  respawn) respawn;;',
        '  start) start_os;;',
        '  anim) mount_anim;;',
        '  wrap) mount_wrap;;',
        '  unwrap) umount_wrap;;',
        '  eco) eco;;',
        '  hourly) hourly;;',
        '  grab) grab_home; cap_off;;',
        '  ungrab) ungrab_home; cap_on;;',
        '  unreg) unreg; start_vendor; spawn_watch;;',
        '# fix 一键自救：退场 + 厂商桌面 + 保底守护；之后要重新激活才有锁屏',
        '  fix) mkdir -p $DIR; unreg; start_vendor; spawn_watch; echo "FIXED home=$(grep -c "\\"category\\":[ ]*\\"HOME\\"" $DB 2>/dev/null)";;',
        '  state) echo "state=$(cat $STATE 2>/dev/null) reg=$(cat $REG 2>/dev/null) alive=$(alive && echo yes || echo no) watch=$([ -d $LOCKDIR ] && echo on || echo off)";;',
        '  *) echo "usage: x7os.sh boot|watch|claim|install|uninstall|unreg|preinstall|respawn|start|anim|grab|ungrab|wrap|unwrap|eco|hourly|fix|state";;',
        'esac'
      ]
      return L.join('\n') + '\n'
    },
    genAutostart(silent) {
      const self = this
      const body = this.buildScript()
      const cmd = 'mkdir -p ' + this.WD() + '/bootanim; cat > ' + this.WD() + '/x7os.sh.new << "X7OSEOF"\n' + body + 'X7OSEOF\nchmod 755 ' + this.WD() + '/x7os.sh.new\n'
        + 'mv ' + this.WD() + '/x7os.sh.new ' + this.WD() + '/x7os.sh\n'
        + 'sh ' + this.WD() + '/x7os.sh install 2>&1'
      const p = this.sx(cmd)
      if (!p || !p.then) return Promise.resolve(false)
      return p.then((out) => {
        const txt = '' + (out || '')
        const ok = txt.indexOf('OK ') >= 0
        if (ok) {
          self.saveConf()
          if (!silent) self.toastMsg('接管已开启')
        } else if (!silent) {
          self.toastMsg('接管失败')
        }
        return ok
      }).catch(() => {
        if (!silent) self.toastMsg('接管失败')
        return false
      })
    },

    onShow() {
      // 解锁交接未完成就被引擎拉回前台（厂商桌面没起来，引擎回了 HOME）：
      // 只补拉厂商桌面并保持解锁态，这里不做重上锁
      if (this._unlocked && !this._leftFg && this.regState === 'ok'
        && Date.now() - (this._unlockAt || 0) < 15000) {
        this._bg = false
        const W1 = this.WD()
        this.sx('mkdir -p ' + W1 + '; date +%s > ' + W1 + '/ready; date +%s > ' + W1 + '/fgw')
        this.sx(this.shT(CLI + ' start ' + VENDOR + ' index', 6))
        this.refreshSys()
        return
      }
      // 回前台先复位上一轮解锁留下的淡出/面板状态
      this.revive()
      const W0 = this.WD()
      this._bg = false
      const armSt = this.regState === 'ok' ? '; echo 1 > ' + W0 + '/state' : ''
      this.sx('mkdir -p ' + W0 + '; date +%s > ' + W0 + '/ready; date +%s > ' + W0 + '/fgw; rm -f ' + W0 + '/softoff' + armSt)
      // 作废 onHide 里未决的异步屏幕判断
      this._hseq = (this._hseq || 0) + 1
      if (this._unlocked && this.regState === 'ok') {
        this._unlocked = false
        this.done = false
        this.sx('echo 1 > ' + this.WD() + '/state')
      }
      if (!this.done) this.armLock()
      this.checkExternalAlarm()
      // 巡检复活（根因：解锁退后台 stopAll 收掉 _almT 后，回来若不重启，
      // 响铃时 alarmFiring 永远置不上 → 悬浮窗不弹，只能重进 app）
      this.startAlarmLoop()
      this.syncAlarmCard()
      this.applyPageHooks()
      this.startTick()
      this.startClock()
      this.refreshSys()
      this.done = false
      this.hidFlag = false
      this.startGuard()
      this.startMem()
      this.startWxTimer()
      if (this.lockOn && this.regState === 'ok') this.setCapOcr(true)
      if (this._bounce) { clearTimeout(this._bounce); this._bounce = 0 }
      // 回前台即布防；未激活不写 state（守护保持被动）
      if (this.regState === 'ok') this.sx('echo 1 > ' + this.WD() + '/state; echo 0 > ' + this.WD() + '/hidden')
      // 天气数据过期就静默补一次
      if (Date.now() - this._wxTs > WX_STALE) this.startWeather(true)
      // 自愈：脚本被改掉就补装（60s 限频）；未激活时绝不装钩子
      const now = Date.now()
      if (this.regState === 'ok' && (!this._hkAt || now - this._hkAt > 60000)) {
        this._hkAt = now
        this.ensureHook()
      }
      if (!this._hmAt || now - this._hmAt > 20000) {
        this._hmAt = now
        this.claimHome(true)
      }
    },
    onHide() {
      this._leftFg = true
      this._bg = true
      this.sx('rm -f ' + this.WD() + '/fgw')
      if (this.done) { this.stopAll(); return }
      const self = this
      const lockDelay = this.lockOn
      this.startGuard()
      // 退后台：停动画帧省 CPU，时钟/天气/内存看护照常
      if (this._tick) { clearInterval(this._tick); this._tick = 0 }
      if (this.regState === 'ok') this.sx('mkdir -p ' + this.WD() + '; echo 1 > ' + this.WD() + '/state')
      const seq = (this._hseq = (this._hseq || 0) + 1)
      this.screenAsleep().then((off) => {
        if (seq !== self._hseq) return
        if (off) { self.hidFlag = false; self.stopGuard(); return }
        if (self.done) return
        self.hidFlag = true
        self.sx('echo 1 > ' + this.WD() + '/hidden')
        if (self._bounce) clearTimeout(self._bounce)
        self._bounce = setTimeout(() => {
          if (self.done) return
          self.refront(30)
        }, lockDelay ? 40 : 400)
      })
    },
    onUnload() {
      this.stopAll()
    }
  }
}
</script>
