# 造梦西游2：Flash → Android 离线 APK 移植交接

> 新会话先读完本文件和 `README.md`，再改工程。项目目录：`C:\Users\puxif\Desktop\zmxy\zmxy2`。

## 1. 当前基线

- 工作区根：`C:\Users\puxif\Desktop\zmxy`（Git 仓库根）
- 项目根：`C:\Users\puxif\Desktop\zmxy\zmxy2`
- 包名：`com.zmxy2.offline`
- 版本：`1.0.1`，versionCode `2`；`minSdk 26`，`targetSdk 34`
- 最终 APK：`zmxy2-v1.0.1-gameplay-sync.apk`（覆盖名 `zmxy2-offline.apk`）
- 大小：`53,786,954` 字节
- APK SHA-256：`D1A75D88C0F72019A61A29B0986AAAEF9509C86552E9E7770B1844D9620B78C4`
- 主 SWF：`apk/assets/game/main.swf`（构建源 `build/swf/main_patched.swf`）
- 主 SWF 大小：`2,292,908` 字节
- 主 SWF SHA-256：`1F579DE0C2CF1E179B24714D4176B0B334430B70962678645F85FA53A0E1AFFC`
- 签名：`build/zmxy2.keystore`，alias `zmxy2`，store/key 口令 `zmxy2_1234`，v2/v3 签名
- 固定本地端口：`46124`（与 ZMXY1 的 `46123` 分离）

### 1.1 资源来源

- 原始资源仓库：`https://github.com/lhl1/dream-maker-jtw2-offline`
- 固定 commit：`fed8182b829c1dc87fc45f57ca97e54e3ef5b762`
- 本地副本：`resources/github/lhl1_dream-maker-jtw2-offline/Data/`（24 个 SWF + README/项目总结/启动脚本）
- 机器可读来源与全文件 SHA-256：`resources/github/lhl1_dream-maker-jtw2-offline/SOURCE.json`
- 关键基线：`Data/_start_.swf`（2,287,205 字节，SHA-256 `83AF9460CA8D16364CD5811D3BCD8E3D4CFE64BA0EEC0295A7761107FA9A8AB6`）。该版本已经是把 `GMain` 存档服务改为 `SharedObject` 本地存档的离线修正版（`zm2_core.swf` 则是需要 127.0.0.1:8766 Socket 桥接的 Windows 版，**不要使用**）。
- 许可：原创移植代码沿用根目录 `LICENSE`；原游戏 SWF/美术/音频/商标不因本项目许可而重新授权。不要删除 `THIRD_PARTY_NOTICES.md` 与资源来源说明。

## 2. 目录结构

```text
zmxy2/
  README.md                         安装、操作、构建说明
  ZMXY2_ANDROID_PORT_HANDOFF.md     本文件
  build_apk.ps1                     APK 全流程构建
  tools/cleanup_temp.ps1            清理 avdhome/work/apk-run 等临时文件
  apk/
    AndroidManifest.xml
    res/values/{colors,strings,styles}.xml
    res/layout/activity_main.xml
    res/mipmap/ic_launcher.png
    assets/player.html
    assets/ruffle/{ruffle.js,*.wasm}
    assets/game/main.swf            补丁后的 _start_.swf
    assets/game/*.swf               21 个原版外部/关卡/资源 SWF
    src/com/zmxy2/offline/
      MainActivity.java
      AssetServer.java
      ControlsView.java
      KeyMap.java
      GamepadBridge.java
  swf/
    build_swf.ps1                    FFDec 替换 11 个类 + PCode 补丁 GMain/BaseMonster + 恢复元数据
    src/config/Config.as
    src/export/hero/{Role1,Role2,Role2Shadow,Role3}.as
    src/base/BaseMonster.as
    src/export/SelectPLace.as
    src/export/RoleInfo.as
    src/my/MainGame.as
    src/export/pack/{ShowObj,AttributeCon,BackPack}.as
    pcode/GMain_saveProcess_nullfix.pcode
    pcode/BaseMonster_{fallEquip,dropAura}.pcode
    tools/{FindBody,InspectBody,RestoreBodyMetadata}.java
  resources/github/lhl1_dream-maker-jtw2-offline/
    Data/*.swf                      原版下载资源（含不打包的 _start_/zm2_core/v25928）
    SOURCE.json
  build/
    swf/main_patched.swf
    zmxy2.keystore
    zmxy2.apk
  docs/
    screenshots/
    verification/
  zmxy2-offline.apk
  zmxy2-v1.0.1-gameplay-sync.apk
```

## 3. 总体方案

1. `_start_.swf` 作为游戏主 SWF，经 FFDec 替换 11 个 AS3 类（含玩法配置/英雄/背包/地图）并做 3 个方法体 PCode 补丁（`GMain.saveProcess`、`BaseMonster.fallEquip`、`BaseMonster.dropAura`），复制为 `apk/assets/game/main.swf`。
2. 复制 ZMXY1 的 Ruffle 0.8.0 Web 运行时到 `apk/assets/ruffle/`；`player.html` 使用 `scale: "showAll"`、`letterbox: "on"`、`deviceFontRenderer: "canvas"`、`backgroundExecutionMode: "main-thread"`、`preferredRenderer: null`、`MAX_CANVAS_PIXELS = 1600000` 的缩放容器。
3. `AssetServer` 只监听 `127.0.0.1:46124`，从 APK assets 提供 HTML/JS/WASM/SWF。**严格固定端口，不回退临时端口**，因为 Ruffle 的 `SharedObject` 存在 WebView `localStorage`，按 origin 隔离。
4. `MainActivity` 承载全屏横屏 WebView，启用 DOM storage、沉浸式全屏、最高刷新率、返回键→Esc、离线请求拦截；`asset server` 生命周期与 Activity 绑定。
5. `ControlsView` 负责屏幕多点触控按钮；`GamepadBridge` 负责标准手柄/双玩家/模拟轴/扳机；所有输入通过 `window.zmxyKey(type,key,code,location)` 注入 Ruffle 键盘事件。
6. SWF 层保留原版核心逻辑，并做离线存档、自动存档、B 键法宝栏、单信息面板、中文粗体、一键出售、触屏进关兜底、一念神魔（英雄攻击 ×11 + 100% 吸血）以及同步自 ZMXY1 的 Boss 必掉装备、小怪灵魂/掉落增益。

## 4. 原版资源与加载器要点

`Aloader.doDecrypt()` 先加载 5 个主库（全部为正常标准 CWS，直接 `loadBytes`）：

- `OtherMat_v10.swf`：主菜单、地图、界面等
- `Role_v6.swf`：角色
- `Music.swf`：音乐
- `Common_v7.swf`：公共对象/特效
- `backpack_v5.swf`：背包资源

关卡/扩展文件由 `Aloader.loadByName(name)` 加载：

- 第一关 `1_v6.swf`，第五关 `5_v7.swf`，其余 `2.swf`～`11.swf`，猪八戒扩展 `Pig9.swf`（并引用 `Pig8` 类）。
- **这些文件是头部混淆版**，`loadCompleteHandler()` 固定执行 `bytes[300..324] + bytes[0..299] + bytes[325..end]` 再 `Loader.loadBytes`。因此 `apk/assets/game/` 中的 `1_v6.swf`、`2.swf`…`11.swf`、`5_v7.swf`、`Pig8.swf`、`Pig9.swf` 必须保持下载原样，**不要预先解密或旋转**，否则运行时会二次旋转损坏（`IOError #2124`）。
- `Common_v6.swf`、历史名 `1.swf`、`5.swf` 作为兼容备用一并打包（21 个外部 SWF）；`_start_.swf`、`v25928.swf`、`zm2_core.swf` 只保留在 `resources`，不进 APK。
- 所有外部 SWF 相对主 SWF 路径加载，主 SWF 在 `game/main.swf` 时相对 URL 解析为 `http://127.0.0.1:46124/game/<name>.swf`。

## 5. SWF 修改明细

补丁源文件在 `swf/src/`，由 `swf/build_swf.ps1` 用 FFDec `-replace` 编译进主 SWF：

### 5.1 `export.SelectPLace`（自动存档 + 触屏进关兜底）

- `added()` 末尾：若 `gc.hero1 != null`，把 `saveId < 0` 归零后调用 `doSaveGame()` —— 大地图真正进入舞台时立即自动保存。
- `doSaveGame()`：`saveId < 0` 强制为 0；`saveIntervelCount` 由 30 改为 1（即 1 秒保存冷却）。
- `stageTouchFallback(param1:MouseEvent)`：在 `stage.MOUSE_UP` 时把所有已解锁关卡节点按 `getBounds(this)`（外扩 10px）做命中测试，命中则复刻 `onSelected` 逻辑。原因是 Ruffle 0.8.0 触摸事件对地图内 `MovieClip` 关卡节点不会合成 `CLICK`（主菜单 `SimpleButton` 正常，存档按钮正常）；该兜底只在已解锁关卡上生效，并在 `removed()` 移除舞台监听。

### 5.2 `my.MainGame`（清场自动存档）

- `doSaveGame()` 在调用 `gc.memory.setStorage(gc.saveId)` 前把 `saveId < 0` 归零，避免首次通关时弹出槽位选择阻塞自动保存。

### 5.3 `export.RoleInfo`（B 键法宝栏扩展）

- `_keyboardUp` 原本只处理 `C(67)`→背包、`V(86)`→技能窗；新增 `B(66)` 分支调用 `fbClick(null)`（未装备法宝时提示“您还未装备法宝”，已装备则打开法宝界面）。
- 原版 `KeyBoardControl` 只监听 `KeyboardEvent`，而 `RoleInfo` 监听 `KeyboardEvent` 上游的 `keyboard_up` CommonEvent，因此 `B` 与手柄 `R3` 能触发。`C/V/B` 均在 `eventManger` 层处理，不受 `isStopGame` 拦截。

### 5.4 `export.pack.ShowObj`（唯一信息面板）

- 新增静态 `activeOwner:ShowObj`。
- 显示新 `AttributeCon` 前先调用旧 owner 的 `pulbiremoved()`；`removed()` 也清理自身面板；`pulbiremoved()` 同时清空静态引用。
- 保持 `PackThings.setTxtVisible` 原有行为。

### 5.5 `export.pack.AttributeCon`（中文粗体 + 固定面板）

- 保留 ZMXY2 全部属性字段（生命/魔法/攻击/防御/暴击/闪避/回血/回魔/吸血/魔抗/重击，等级/成长率/五行等）。
- 所有动态 `TextFormat`：`font = "_sans"`、`bold = true`；所有动态 `TextField`：`embedFonts = false`、`mouseEnabled = false`；避免 Ruffle canvas 字体渲染器非粗体中文消失。
- 面板固定宽 340、高 `max(86, info.height + 22)`；简介宽 300、wordWrap 多行、空简介直接跳过；标题/属性/简介/价值全部粗体。
- `mouseEnabled=false; mouseChildren=false;` 让面板不抢物品图标的 roll over/out。

### 5.6 `export.pack.BackPack`（一键出售）

- 保留原版装备/道具/时装三页与赠送/装备/出售交互，新增：
  - `sellButton`：“一键出售”按钮，`x=636, y=48`，130×32，`mouseChildren=false`，金色箭头；
  - `sellMenu`：三行菜单，“粗糙 / 普通 / 优秀”，`x=636, y=82`，每行 28px；
  - `sellByQuality()`：遍历 `owner`（优先 `hero.getPlayer()`）的 `zblist`，仅匹配归一化空格后的品质，跳过 `curarray` 中已装备对象；`Number(item.value)` 非正/NaN 时回退 `粗糙=10、普通=20、优秀=40`；累加后 `AUtils.clone(owner.protectedObject)` 再写回 `lhValue` 与 `myscore`，调用 `refreshBackPack(null)`、`setInfoTxt()`，Toasts 通过 `gc.ts.setTxt()` + `addChild`；
  - `removed()` / `close()` / `selectType()` 会清理菜单；`bringSellUiToFront()` 保证按钮/菜单在重绘后仍位于最上层。
- **不出售精良、史诗、传说**；不修改原版 `PackThings` 的单件出售和赠送逻辑。

### 5.7 `GMain.saveProcess` PCode 补丁（必须保留方法级）

- 问题：自动保存成功后 `SAVE_SET` 处理会调用 `GMain.serviceHold.getList()`，随后 `SAVE_LIST` 处理器在 `gc.saveInter == null`（没有打开存档界面）时调用 `this.gc.saveInter.setIndex(...)` 抛 `TypeError #1009`（被外壳 catch 成 `[SAVE_PROCESS_GLOBAL_ERR]`）。
- 解决：`swf/pcode/GMain_saveProcess_nullfix.pcode` 只在原 PCode 的 `ofs026f` 标签后插入：
  `getlocal0; getproperty gc; getproperty saveInter; pushnull; ifeq ofs0290`
  使分支等价于 `if(this.gc.saveInter != null && param1.ret != null)`。
- **绝不能整类替换 `GMain`**：FFDec 重编译整个 `GMain` 会破坏 `getServerTime/getList/saveData` 里原有匿名 Timer 闭包，Ruffle 运行时报 `VerifyError #1031: Scope depth is unbalanced`。当前 build 脚本先替换 11 个普通类，再重新查询当前 `GMain.saveProcess` body index（本基线为 2313），`-replace ... GMain pcode <bodyIndex>` 后由 `RestoreBodyMetadata` 从 `base_classes.swf` 恢复 name_index/flags/ret/param_types/optional/paramNames/body traits。异常表偏移由 PCode 导入器按标签重算（当前 `start=39,end=839,target=843`），**恢复工具故意不覆盖 exceptions**。
- `swf/tools/InspectBody` 必须确认：`name=4491 flags=2 traits=4 exceptions=1`；`GMain.as` 反编译中不能出现 `IllegalOperationError`。

### 5.8 玩法同步：一念神魔与掉落增强

- **一念神魔**：
  - Android 右上按钮为“一念神魔·开/关”，状态保存到 `zmxy2_settings.shenmo_enabled`；`MainActivity.applyShenmoState()` 调用页面 `window.zmxyShenmo(on)`，页面通过 `ruffle-player.ruffle().callExternalInterface("zmxySetShenmo", on)` 下发。
  - SWF 桥接放在 `config.Config`（不要再整类替换 `GMain`）：`setupShenmoBridge()` 注册 `zmxySetShenmo`，并通过 `zmxyGetShenmo` 主动拉取初始状态，因此 Android 先应用、SWF 后初始化的顺序也能同步。
  - 伤害倍率：`Config.shenmoScalePower()` 在开启时返回 `int(value * 11)`；`Role1`、`Role2`、`Role2Shadow`、`Role3` 的 `getRealPower()` 内所有攻击返回（含法宝、技能和影分身）统一经过该函数。调试用的 `isYourFather=999999` 快速返回保持原值。
  - 吸血：`Config.onMonsterIsBeat()` 监听已有 `MonsterIsBeat` 事件，按事件中的伤害值为攻击英雄 `cureHp()` 回血，并由 `getSHHP()` 限制最大生命值。
- **Boss 必掉装备**：`BaseMonster.fallEquip` 改为 `isBoss || 普通随机`；普通怪概率倍率由 `1.5` 提高到 `3.0`。Boss `fallList` 为空时，用 `tsyj/tsyp/tsgl/lcld/lczh/xhxh/dslj/lcgy/zzyj/mzyj/gzyj` 中能查到的 ZMXY2 装备回退填充；平等王 `Monster77` 的专属 `gzyj` 分支也改为必定掉落。
- **小怪灵魂与掉落增益**：`BaseMonster.dropAura` 的红色灵魂基础数量由 `2~4` 改为 `6~10`；蓝色和白色 aura 的高档数量由 `3/2/1` 改为 `6/4/2`；绿/蓝掉落概率与药品逻辑保持原版。
- **PCode 约束**：以上只替换 `BaseMonster` 两个方法体。`fallEquip`/`dropAura` 仍通过 `FindBody` 查询当前 body index（本基线为 `1947`/`1935`），导入后用 `RestoreBodyMetadata` 从 `base_classes.swf` 恢复元数据。不要整类替换 `BaseMonster`，其原类含 Tween `onComplete` 闭包。

## 6. 存档

- `_start_.swf` 的 `GMain` 使用 `SharedObject.getLocal("DreamWork_XYCS")`；槽位键 `slot_0`…`slot_7`，标题/时间元数据 `slot_N_title`、`slot_N_time`、`slot_N_datetime`、`slot_meta_N`。
- 0–5 为 6 个角色存档槽，6/7 为系统/多开/八戒旗帜槽；继续游戏列表只显示 title 不是 `"other"` 的槽。
- `SelectPLace.added()` 首次进图自动保存：`saveId<0 → 0`，因此新游戏自动占槽 0 并显示“存档成功”；继续游戏读到槽 N 后自动保存回 N。
- 手动“保存游戏”仍走原 `SaveInter` 逻辑；由于首次进图后 `saveId` 已是具体槽位，手动保存直接覆盖同一槽，不再弹选择框。
- `GMain.getServerTime()` 改用本机 `new Date()`，离线可用；`sendPlayerLv()` 等 4399 活动请求被 `MainActivity.shouldInterceptRequest` 拦截成离线 404，不会访问外网。
- origin 固定 `http://127.0.0.1:46124`，SharedObject 实际 `localStorage` key 为 `127.0.0.1/game/main.swf/DreamWork_XYCS`。

## 7. 输入与按键映射

### 7.1 原版 Flash 输入表（`my.KeyBoardControl`）

- P1 移动：左 `A(65)` / 右 `D(68)`，上 `W(87)` / 下 `S(83)`（`player1KeyArray=[83,74,75,87]` = 下/攻/跳/上）。
- P1 技能槽数组：`[L(76), U(85), I(73), O(79), Space(32), H(72)]`。
  - `sendSkill(0..3)` → `showSkillL/U/I/O`；`sendSkill(4)` → 无双；`sendSkill(5)` → `showSkillFaBao()`，即 **H = 法宝**。
  - 孙悟空：`L` 空实现（升龙斩=`W+J`、火炎突击=`DD+J`），`U/I/O` 对应 `strike7/9/10`（烈焰闪/烈焰风暴/火魔斩）；唐僧、猪八戒使用 `L` 槽。
- P2：方向键 + 小键盘 `1=攻、2=跳、3..6=技1..4、0=无双、7=法宝`。
- 系统键由 `RoleInfo._keyboardUp` 处理：`C` 背包、`V` 技能窗、新增 `B` 法宝栏。

### 7.2 `KeyMap.java`

DOM `key`/`code`/`location` 必须与 Ruffle 表一致：

- P1：`a/KeyA`、`d/KeyD`、`w/KeyW`、`s/KeyS`、`j/KeyJ`、`k/KeyK`、`l/KeyL`、`u/KeyU`、`i/KeyI`、`o/KeyO`、`" "/Space`、`h/KeyH`。
- P2：Arrow*；`"1"/Numpad1`…`"7"/Numpad7`、`"0"/Numpad0`，`location=3`。
- 系统：`Escape`、`c/KeyC`、`v/KeyV`、`b/KeyB`、`Enter`、`Backspace`。

### 7.3 屏幕 `ControlsView.java`

- 左侧：`W/A/S/D` 四键（P1 注入 W/A/S/D，P2 注入方向键）。
- 右侧：`攻` 大按钮 + 7 个 15° 圆弧按钮：`跳(K)、技1(L)、技2(U)、技3(I)、技4(O)、无双(Space)、法宝(H)`；`法宝` 按钮使用 `overlay_fabao` 棕金底色/金字，与普通按钮区分。
- 与 ZMXY1 相同的黑边几何计算（940×590 舞台 showAll，按钮只落在左右 blackX 列内）；`LAYOUT_VERSION=3`，默认 `visible=true`；`releaseAllKeys()` 供 `onPause` 清理按下状态。
- 多点触控：每个 pointerId 独立映射；命中按钮/控制区才消费，其余触摸放行给 WebView（游戏内菜单/背包可点）。
- 右上覆盖栏：`按键`（显示/隐藏）、`单人/双人`、`编辑` + 编辑面板（大小滑杆、保存、重置）。SharedPreferences 文件名 `zmxy2_controls`。

### 7.4 手柄 `GamepadBridge.java`

1P/2P 同一张位置映射表（`mapKey`）：

| Android KeyEvent | Flash 目标 |
|---|---|
| `DPAD_LEFT/RIGHT/UP/DOWN` | P1 左右 WASD / P2 方向键 |
| `BUTTON_A` | 跳 `K` / Numpad2 |
| `BUTTON_B` | 攻 `J` / Numpad1 |
| `BUTTON_X` | 技1 `L` / Numpad3 |
| `BUTTON_Y` | 技2 `U` / Numpad4 |
| `BUTTON_L1` | 技3 `I` / Numpad5 |
| `BUTTON_R1` | 技4 `O` / Numpad6 |
| `BUTTON_L2` | 无双 `Space` / Numpad0 |
| `BUTTON_R2` | **法宝 `H` / Numpad7** |
| `BUTTON_START` / `ESCAPE` | 菜单 Esc |
| `BUTTON_SELECT` | 背包 `C` |
| `BUTTON_THUMBL` | 技能窗 `V` |
| `BUTTON_THUMBR` | 法宝栏 `B`（Android 端扩展） |

- 轴：`AXIS_HAT_X/Y` + 左摇杆 `AXIS_X/Y`（死区 `0.32`）。
- 扳机轴：`max(AXIS_LTRIGGER, AXIS_BRAKE)` → 无双；`max(AXIS_RTRIGGER, AXIS_GAS)` → **法宝(H)**；阈值 `0.60`。按钮 L2/R2 与轴事件共同进入 `pressed` Set 去重。
- 热插拔：`InputManager` 监听 + `scanGamepads()`；移除手柄/暂停时逐个发送 keyup，避免卡键；双手柄前两个分别 1P/2P；虚拟 `deviceId<0`（adb 注入）自动分配空槽。
- 硬件键盘映射在 `mapKeyboardKey(0, keyCode)`，`MainActivity.dispatchKeyEvent` 对非手柄来源走该映射；`adb shell input keyboard keyevent KEYCODE_C/H/...` 可用于回归。

## 8. Android 层要点

- `MainActivity`：
  - 全屏沉浸式、sensorLandscape、cutout short edges、最高刷新率；
  - WebView：`setJavaScriptEnabled(true)`、`setDomStorageEnabled(true)`、`setDatabaseEnabled(true)`、`setMediaPlaybackRequiresUserGesture(false)`、`setAllowFileAccess(false)`、`setAllowContentAccess(false)`、`setCacheMode(LOAD_DEFAULT)`；**不要加 `webView.setLayerType(View.LAYER_TYPE_HARDWARE, null)`**（ZMXY1 已验证会 ANR）。
  - `WebViewClient.shouldInterceptRequest`：对非 `127.0.0.1`/`localhost` 请求返回离线 404，阻止 SWF 里可选 4399 请求访问外网；`onPageFinished` 调 `zmxyDebug()` 记录 canvas/DPR 几何。
  - 返回键在 `dispatchKeyEvent` 中映射为 `KeyMap.MENU`（Esc）并消费；`onBackPressed` 只在游戏未消费时退出。
  - `onPause` 释放 gamepad 与屏幕按键；`onDestroy` 停止 WebView 和 `AssetServer`。
- `AssetServer`：
  - `PREFERRED_PORT=46124`；用 `ServerSocket.setReuseAddress(true)` + `bind(127.0.0.1:46124)`，**失败直接报错，不回退临时端口**。
  - MIME 必须含 `application/wasm`、`application/x-shockwave-flash`；`Cache-Control: no-cache`；按 64KB 缓冲读 assets；最多 16KB 请求行。
- `player.html`：
  - `window.zmxyKey(type,key,code,location)` 派发 `KeyboardEvent` 到 `#ruffle-container`；
  - Ruffle 配置：`autoplay:"on"`, `logLevel:"error"`, `base:"game/"`, `publicPath:"ruffle/"`, `quality:"high"`, `scale:"showAll"`, `letterbox:"on"`, `allowNetworking:"all"`, `gamepadButtonMapping:{}`（禁用 Ruffle 内置手柄，由 Android 桥接管）, `backgroundExecutionMode:"main-thread"`, `preferredRenderer:null`, `deviceFontRenderer:"canvas"`；
  - `MAX_CANVAS_PIXELS=1600000`：按 `devicePixelRatio` 计算缩放，缩小 `ruffle-box` 逻辑尺寸再 CSS `transform` 放大回全屏；避免高 DPI 画布（如 2400×1080）压垮渲染线程；
  - 不含 ZMXY1 的 `zmxyShenmo` 逻辑，不含状态/日志 DOM 层。

## 9. 构建与校验

### 9.1 SWF 构建

`swf/build_swf.ps1` 顺序执行：

1. 用 `javac` 编译 `swf/tools` 三个 FFDec API 工具；
2. 以 `resources/.../Data/_start_.swf` 为输入，依次 FFDec `-replace`：
   `config.Config` → `export.hero.Role1/Role2/Role2Shadow/Role3` → `export.SelectPLace` → `my.MainGame` → `export.RoleInfo` → `export.pack.ShowObj/AttributeCon/BackPack`；
3. `FindBody GMain saveProcess base_classes.swf` 查询当前 body index，并以 PCode 替换 `GMain_saveProcess_nullfix.pcode`；
4. `RestoreBodyMetadata` 恢复 `GMain.saveProcess` 的 MethodInfo 与 body traits；
5. 分别查询并替换 `BaseMonster.fallEquip`、`BaseMonster.dropAura` 的方法体，再用 `base_classes.swf` 恢复各自元数据；
6. 输出 `build/swf/main_patched.swf`。

依赖：`..\ZMXY1\ffdec\ffdec.jar`（及 `lib`）、`..\ZMXY1\flashlib\playerglobal.swc`、JDK `javac/java`。

### 9.2 APK 构建

`build_apk.ps1`：

- `-RebuildSwf` 可选；否则复用 `build/swf/main_patched.swf`；复制为 `apk/assets/game/main.swf`；
- 在唯一临时目录 `build/apk-run-<timestamp>-<pid>/` 下执行：`aapt2 compile` → `aapt2 link`（生成 R.java）→ `javac`（35 个 class）→ `d8` → 手写 ZIP（`classes.dex` + `assets/**`）→ `zipalign -f -p 4` → `apksigner`（v2/v3）；
- 输出 `build/zmxy2.apk`，复制为 `zmxy2-v1.0.1-gameplay-sync.apk` 与 `zmxy2-offline.apk`；
- 目前无 Gradle 工程，纯 Android SDK 工具链；`compileSdk` 为 `C:\Android\Sdk\platforms\android-34\android.jar`。
- APK 固定 53,786,954 字节（资源未压缩大小取决于 ZIP 元数据；最终以 `Get-FileHash` 为准）。

### 9.3 静态校验（已通过）

见 `docs/verification/static-verification.txt`：

- `aapt2 dump badging`：`package='com.zmxy2.offline' versionCode='2' versionName='1.0.1' sdkVersion='26' targetSdkVersion='34' application-label='造梦西游2' launchable-activity='com.zmxy2.offline.MainActivity'`
- `apksigner verify --verbose --print-certs`：Verifies；v2=true，v3=true；Signer DN `CN=ZMXY2 Offline, OU=Game, O=ZMXY2, L=NA, ST=NA, C=CN`
- `zipalign -c -p 4`：exit 0
- APK entries 含 `AndroidManifest.xml`、`resources.arsc`、`classes.dex`、`assets/player.html`、`assets/game/main.swf`、21 个外部 SWF、2 个 Ruffle WASM。

## 10. 验证记录

- 浏览器/桌面 Ruffle（Chromium + Playwright）：
  - 主菜单 → 单人 → 孙悟空 → 大地图 → 第一关 `1_v6.swf` 全部加载；
  - 进入地图即写入 `SharedObject`（`DreamWork_XYCS`，1460 字节），重载后继续游戏读回槽 0；
  - `C/V/B/H` 注入、背包“一键出售”菜单及空库存提示、鼠标与触摸点击进关（触摸兜底修复前失败、修复后成功）均验证。
- Android 14 x86_64 模拟器（2400×1080，420 dpi，WHPX，emulator `-gpu host`）：
  - 渲染器 `wgpu-webgl`；主菜单/新游戏/角色选择/地图/第一关正常；无 App FATAL/ANR；
  - 进入地图自动保存，`force-stop` 后重开 → “继续游戏”显示槽 1“孙悟空”与时间 → 读档回地图；
  - 屏幕按键：`D` 使角色右移、`攻`/`跳`/`无双`/`法宝(H)` 日志逐键对应 `zmxyKey("keydown","d/j/k/ /h",...)`；金色法宝按钮正常显示；
  - `adb shell input gamepad keyevent` 逐键验证手柄映射（见 `docs/verification/android-gamepad-mapping.log`）：SELECT→C，A→K，B→J，X→L，Y→U，L1→I，R1→O，L2→Space，R2→H，THUMBL→V，THUMBR→B；
  - 硬件 `KEYCODE_C` 打开背包；迁移后的 `一键出售` 按钮与“粗糙/普通/优秀”菜单在 Android 上显示并可点开；
  - **触摸进关**：`adb input tap` 触摸地图 `s1_1` 的兜底修复后成功加载第一关（`docs/screenshots/android-06-touch-enter-stage.png`）。
- 玩法同步桌面回归：`verify_shenmo_bridge.js` 验证 `zmxyShenmo(true/false)` 经 Ruffle `ExternalInterface` 往返握手为 `1 → 0` 且零 console/page 错误；`desktop-shenmo-combat.log` 记录开启状态进入第一关的导航/移动/攻击流程零错误。
- 说明：手柄轴扳机（`AXIS_RTRIGGER` 等）与真实蓝牙手柄尚未做物理设备测试；代码路径与按钮 L2/R2 已覆盖，仍应在目标真机手柄上补一次轴扳机与双人测试。

## 11. 已知坑与注意事项

1. **不要整类替换 `GMain`**：Timer 闭包会触发 `VerifyError #1031`；`saveProcess` 必须用 PCode + 元数据恢复。每次改完前导类后重新 `FindBody`，body index 会变化（本基线为 `2313`）；`BaseMonster.fallEquip/dropAura` 同样由 `FindBody` 动态查询（本基线为 `1947/1935`）。
2. **不要恢复 `GMain` 里的 `SAVE_LIST` 空指针**：没有打开保存/读取界面时 `gc.saveInter` 为 null，必须保持 `saveInter != null` 守卫，否则日志出现 `#1009`。
3. **不要解码关卡 SWF**：`1_v6/2..11/5_v7/Pig8/Pig9` 必须保持下载原样，`Aloader` 会自行旋转 300..324 字节；主库 CWS 则保持标准格式。
4. **不要改固定端口 46124，不要允许回退临时端口**：否则 `localStorage` origin 变化导致旧存档消失；与 ZMXY1 的 46123 也隔离。
5. **不要加 `setLayerType(View.LAYER_TYPE_HARDWARE, null)`**：WebView 已硬件加速，再套层会导致渲染线程饿死/ANR（ZMXY1 教训）。
6. **不要设 `preferredRenderer:"webgl"` 或 `"canvas"` 作为默认**：SwiftShader 上 legacy webgl 几何撕裂、canvas 极慢；`preferredRenderer:null`（wgpu-webgl）需要 GL 顶点 uniform 向量 >256，模拟器请使用 `-gpu host`（SwiftShader 仅 256，会报 `GL_MAX_VERTEX_UNIFORM_VECTORS`）。真机应复测目标 GPU。
7. **Ruffle 触摸对地图 `MovieClip` 入口不合成 CLICK**：已由 `SelectPLace.stageTouchFallback` 修复；以后若删除该监听，触摸进关会重新失效（主菜单/存档按钮正常，容易误判为“坐标不对”）。
8. **`SelectPLace` 自动存档与 `MainGame` 清场自动存档依赖 `saveId>=0`**：不要恢复 `setStorage(-1)` 弹槽位选择路径，否则新游戏进图会弹对话框而不是自动保存。
9. **`AttributeCon` 动态中文必须粗体且 `embedFonts=false`**：否则 Ruffle canvas 字体渲染器可能只显示数字/英文；面板 `mouseEnabled=false` 防止抢 rollover。
10. **一键出售品质匹配要归一化空格**：原版数据里有“普 通”等带空格文本；只处理 `粗糙/普通/优秀`，不要用宽泛 `indexOf("精")` 等逻辑误卖高品质。
11. **`R3 → B` 是 Android 端扩展**：原版 Flash 只有 H 使用法宝与 HUD 法宝图标；`B` 分支通过 `RoleInfo.fbClick(null)` 实现，必须保留 `RoleInfo` 补丁。
12. **不要整类替换 `BaseMonster`**：原类含 Tween `onComplete` 闭包，且 Boss 掉落/灵魂数量依赖方法体元数据；只改 `swf/src/base/BaseMonster.as` 后重新生成方法级 PCode，或至少保留 `RestoreBodyMetadata` 流程。
13. **`work/` 与 `avdhome/` 是临时目录**：已加入 `zmxy2/.gitignore`；最终回收前可用 `tools/cleanup_temp.ps1`，该脚本会做绝对路径边界检查，只删 `zmxy2` 内部明确目录。
14. **真机待办**：本机模拟器已回归，但目标 Android 手机的实际 FPS/触控尺寸、蓝牙手柄轴扳机、双人联机操作、全部关卡/Boss 掉落仍建议在真机做最终验收；Ruffle 首次启动在纯软件模拟器上很慢，不等于真机耗时。

## 12. 新会话最短执行路径

1. 读 `README.md`、本文件、`docs/verification/static-verification.txt`、`resources/.../SOURCE.json`。
2. 修改目标：
   - Android：`apk/src/com/zmxy2/offline/`
   - 页面：`apk/assets/player.html`
   - SWF：`swf/src/...`、`swf/pcode/...`
   - 资源配置：`apk/res/values/`、`apk/AndroidManifest.xml`
3. 改 SWF 时先改 `swf/src`，执行 `& .\zmxy2\swf\build_swf.ps1`，用 FFDec 导出相关类/反编译确认无 `IllegalOperationError`；必要时用 `InspectBody` 检查 `GMain.saveProcess` 元数据。
4. 执行 `& .\zmxy2\build_apk.ps1`；修改 manifest 版本时 versionCode 必须递增并保留同一 keystore，否则不能覆盖安装。
5. 静态校验（aapt2 / apksigner / zipalign），必要时用桌面 Playwright 做 Ruffle 触摸/键盘回归；Android 模拟器用 `-gpu host` + 独立项目 AVD（不要动用户自己的 `emulator-5554`/`zmxy_test`）。
6. 重新生成 `static-verification.txt`、更新 README 哈希与 APK 文件名，执行 `tools/cleanup_temp.ps1`，保留版本化 APK 与 `zmxy2-offline.apk`。

## 13. 与 ZMXY1 的差异清单

| 项目 | ZMXY1 | ZMXY2（本目录） |
|---|---|---|
| 主 SWF | `apk/assets/game/main.swf`（改自 ZMXY1 主 SWF） | `apk/assets/game/main.swf`（`_start_.swf` + 11 类/3 方法 PCode 补丁） |
| 固定端口 | `46123` | `46124` |
| 包名 | `com.zmxy.offline` | `com.zmxy2.offline` |
| 屏幕按键 | 攻、跳、技1..技5、无双 | 攻、跳、技1..技4、无双、**法宝（H）** |
| 手柄 | A跳/B攻/X技1/Y技2/LB技3/RB技4/LT技5/RT无双 | A跳/B攻/X技1/Y技2/LB技3/RB技4/LT无双/**RT法宝(H)**；L3=V，R3=B |
| 背包 | 单面板 + 一键出售（按品质菜单） | 同思路，新增 `粗糙/普通/优秀` 三档一键出售；保留 ZMXY2 法宝/时装/道具页 |
| 自动保存 | 地图/清场；固定保存槽 | 同思路；保存槽 `saveId<0→0`，手动冷却 30→1 秒 |
| 玩法增强 | 一念神魔、Boss 必掉、灵魂/掉落提升 | 已同步：一念神魔、Boss 必掉、普通怪掉落倍率与灵魂数量提升 |
| 资源 | ZMXY1 原版 SWF 集 | GitHub `lhl1/dream-maker-jtw2-offline` 的 ZMXY2 原版 SWF 集（21 个外部 SWF） |
