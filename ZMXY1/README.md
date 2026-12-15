# 造梦西游 · 离线版（Android APK）

> 新会话先读完整交接文档：[ZMXY_ANDROID_PORT_HANDOFF.md](ZMXY_ANDROID_PORT_HANDOFF.md)。

把 2011 年的 Flash 页游《造梦西游 1》（七魔王篇 V1.6）打包成一个**完全离线**的安卓安装包。
游戏本体、Ruffle 运行时、触控层都在 APK 内，不联网、不依赖任何外部文件。

> **许可与来源：** 本项目原创移植代码采用 AGPL-3.0 + Commons Clause + 附加非商业条款，属于 source-available，不是 OSI 开源软件。完整条款见仓库根目录 [`LICENSE`](../LICENSE)。Ruffle、FFDec、《造梦西游 1》原始 SWF/美术/音频及其他第三方内容的来源与权利说明见 [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md)。第三方内容不会被本项目许可证重新授权。

- 安装包：`zmxy-offline.apk`（约 29.9 MB）
- 包名：`com.zmxy.offline`
- 最低 Android 8.0（API 26），目标 Android 14（API 34）

---

## 安装

1. 把 `zmxy-offline.apk` 拷到手机，用文件管理器点开安装（首次需允许“未知来源”）。
2. 打开应用，等十几秒让 Ruffle 的 WASM 运行时初始化（黑屏几秒是正常的）。
3. 直接玩。**不需要联网**。

首次启动 Android 会弹一次“全屏显示”确认框，点“知道了”即可（之后不再出现）。

---

## 操作

### 默认布局（已按王者荣耀风格排布）

所有按键都放在**画面两侧的黑色区域**里，不遮挡游戏画面。

| 位置 | 按键 | 对应游戏内 |
|---|---|---|
| 左下 | `W` `A` `S` `D` | 上 / 左 / 下 / 右 |
| 右下 | `攻` | 攻击（J） |
| 右下圆弧 | `跳` `技1` `技2` `技3` `技4` `无双` | 跳（K）、技能（L U I O）、无双爆气（空格） |
| 右上竖排 | `按键` | 显示 / 隐藏虚拟按键 |
| 右上竖排 | `单人` / `双人` | 切换 1P / 2P 键位 |
| 右上竖排 | `一念神魔·开/关` | 开启后角色伤害加成 1000%（11 倍），并获得 100% 吸血 |
| 右上竖排 | `编辑` | 进入键位编辑模式 |

> 左右两组按键都画在**两侧黑色 letterbox** 里，不遮挡游戏画面。
> “一念神魔”开关状态保存在 `SharedPreferences`，关闭时完全恢复原始伤害和回血逻辑。

### 多点触控

可以同时按多个键：例如**左手按住 `D` 不放、右手点 `攻`**，角色会边跑边打。
每个手指独立跟踪，互相不干扰。

### 键位设置（编辑模式）

点右上角的 `编辑`：

- **拖动任意按钮**即可改变它的位置（松手自动保存）；
- 中间的**滑杆**调整整套按键的大小；
- `保存` 立即写入；`重置` 恢复默认布局；
- `完成` 退出编辑模式。

位置按屏幕比例保存，换手机 / 换分辨率都会自动适配。

### 手柄

- 插上手柄即可用，**支持双手柄**：第一个插入的手柄控制 1P，第二个控制 2P。
- 映射：十字键 / 左摇杆 = 移动，`A`/`B` = 跳跃，`X` = 攻击，`Y`/`LB`/`RB`/`LT`/`RT` = 各技能，
  `START`/`ESC` = 暂停菜单，`SELECT` = 背包，`L3`/`R3` = 技能窗。
- 热插拔有效（游戏中插拔会自动重新分配 1P / 2P）。

### 游戏内菜单快捷键

- **手机返回键** = `Esc` 打开 / 关闭暂停菜单
- `C` 背包（也可点 HUD 的背包图标）
- `V` 技能窗（也可点 HUD 的技能图标）
- 点 HUD 的设置图标 = 暂停菜单
- 无双爆气：能量槽攒满（100）后点「无双」（= 空格）

---

## 存档

- 游戏内存档在 **浏览器 localStorage**（键 `127.0.0.1/game/main.swf/DreamWork_XYSS`），
  卸载应用会清空；
- 世界地图上的“保存游戏”按钮会把进度写入存档；
- 主菜单选“继续游戏”读取进度（支持单人 / 双人两种存档位）。

---

## 技术原理

1. **游戏本体**：原始 `main.swf`（Flash 34，940×590@30fps）+ 7 个子 SWF
   （`Role.swf`、`Monster_v1/v2/v3.swf`、`OtherMat_v5.swf`、`backpack_v2.swf`、`Music.swf`）。
2. **运行时**：Ruffle 0.8.0 的 **Web 版**（`ruffle.js` + 两个 WASM），跑在 `WebView` 里。
   选 Web 版是因为安卓端 Ruffle 源码需要 Rust + NDK 才能构建（本机不具备），
   而 Web 版功能完整、且便于注入输入。
3. **资源服务**：APK 内一个只绑 `127.0.0.1` 的 HTTP 服务器（固定端口 46123），
   从 `assets` 提供 SWF / JS / WASM。用固定端口是为了让 localStorage 存档跨启动保留。
4. **输入注入**：Android 的 `KeyEvent` / `MotionEvent` → `evaluateJavascript("zmxyKey(...)")`
   → 在 Ruffle 容器上派发 `KeyboardEvent`。
   Ruffle 的 Flash 键码由 `event.key` + `event.location` 决定，因此：
   `"a"`→65、`"d"`→68、`"j"`→74、`"k"`→75、`" "`→32、`"ArrowLeft"`→37，
   小键盘 1~6/0 需要 `key:"1".."6"/"0"` 且 `location:3` → Flash 97~102 / 96。
5. **画质**：Ruffle `quality: "best"`，画布按屏幕 DPR 满分辨率光栅化（2400×1080 屏即 2400×1080）。
   矢量部分无限清晰；位图素材受限于 2011 年的原始分辨率。
6. **刷新率**：`preferredDisplayModeId` 取设备支持的最高模式（120Hz 屏会跑 120Hz）。
   游戏逻辑仍是 30fps（SWF 头部写死，且帧 = 逻辑帧），所以画面更新率上限是 30fps，
   高刷主要改善系统 UI 与触控跟手度。
7. **黑边**：Ruffle `letterbox: "on"`，画面按比例缩放，两侧留黑边，按键放在黑边上。

### 对游戏脚本做的修改（离线化 + 可玩性）

原始游戏依赖 4399 的网页接口，直接离线跑会卡死。以下改动都只动 ActionScript，不动物理素材：

| 文件 | 改动 | 原因 |
|---|---|---|
| `GMain.as` | 自举 `playNum/gameMode/logInfo/usernameHash`，替代 5 个永不触发的 4399 stage 事件 | 离线启动 |
| `storage/MemoryClass.as` | `setStorage()` 由 `FileReference.save` 改为写 SharedObject；`getStorage()` 从 SharedObject 回填；`judgeSave()` 支持存档 | 存档离线可用 |
| `export/GameMenu.as` | “继续游戏”由文件浏览改为读 SharedObject；存档槽改用**存档里的** `playNum`（原来误用全局 `playNum`，恒为 0 → 槽位选错） | 读档正确 |
| `export/huodong/NightYears.as` | `setStorage(gc.saveId)`（未定义字段）→ `setStorage()` | 消除报错 |
| `export/RoleInfo.as` | `Esc` 切换暂停菜单；`setClick()` 给 `SetMenu` 命名（否则 `getChildByName` 取不到，菜单会层层堆叠） | 暂停菜单可开关 |
| `export/setmenu/SetMenu.as` | 补 `btn_x` 的 CLICK 绑定（原代码里这个按钮没绑事件，点红 X 无效） | 关闭按钮可用 |
| `export/SelectPLace.as` | 世界地图加点击兜底（原关卡按钮被未命名背景对象遮挡，点不到） | 能进关卡 |
| ~~`base/BaseMonster.as`~~ | **已回退**：掉落相关的所有改动（掉宝率、灵气球数量、血/蓝瓶概率、同屏上限）全部恢复为原始数值 | 实测无改善，按用户要求恢复原状 |
| `my/KeyBoardControl.as` + `base/BaseHero.as` | 记录四个方向键的按下状态，并在 `stepOther()` 里做**卡死看门狗**：若角色仍在“奔跑”但对应方向键已松开，则清零 `doubleCount` 并 `setStatic()` | 修复方向键 keyup 丢失导致的永久奔跑 + 攻击失效 |
| `export/hero/Role1.as` | 新增 `doSkill2()`（校验 `isstudyskill[1]` 后调用 `runAttack()`），并让 `castActiveSkillByIndex(1)` 改调它 | `技2` 原来映射到 `normalHit()`，5 个技能键只有 4 个真放技能 |

---

## 已知限制

- **帧率上限 30fps**：SWF 头部写死 30fps，且帧与逻辑耦合。强行提速会变成快放。
- **位图素材清晰度**：2011 年的贴图按 940×590 制作，放大只插值。想更清晰只能 AI 超分重制素材（未做）。
- **双人同屏**：需要两套手柄或触屏（1P 在左下、2P 在右下）。
- **横屏**：应用锁定为横屏。
- **音频**：使用 Ruffle 的 WebAudio，个别音效在模拟器上可能缺失。

---

## 文件结构

```
apk/
  AndroidManifest.xml
  assets/
    player.html              # Ruffle 容器页（含 zmxyKey 注入函数）
    game/main.swf            # 打补丁后的主 SWF
    game/*.swf               # 7 个子 SWF
    ruffle/ruffle.js         # Ruffle 0.8.0 Web 版
    ruffle/*.wasm            # 两个 WASM（MVP / 扩展）
  src/com/zmxy/offline/
    MainActivity.java        # 宿主 Activity（WebView + 顶栏 + 高刷 + 沉浸）
    ControlsView.java        # 虚拟按键（可编辑布局、多点触控）
    KeyMap.java              # 键位映射表
    GamepadBridge.java       # 手柄 → 键位（支持双手柄、热插拔）
    AssetServer.java         # 回环 HTTP 服务器（127.0.0.1:46123）
```

构建脚本：`build_apk.ps1`（aapt2 + javac + d8 + zipalign + apksigner，无需 Gradle/NDK）。

---

## 更新记录

### 本次（v10）

- **一键出售 ComboBox**：背包“一键出售”改为可展开的四档 ComboBox，提供“粗糙 / 普通 / 优秀 / 精良”四个选项；点选哪一档就出售背包内对应品质的未装备物品并结算灵魂，已装备物品不会被误卖。
- **一念神魔开关**：Android 右上控制层在“按键 / 单人 / 编辑”之间新增“一念神魔·开/关”；开启后角色所有英雄攻击获得 1000% 伤害加成（原伤害 ×11），造成伤害时回复等量生命（100% 吸血，最高不超过生命上限）。开关通过 Ruffle `ExternalInterface` 与 SWF 双向同步。
- **Ruffle 桥接修正**：`player.html` 显式开启 `allowScriptAccess`，并通过 `element.ruffle().callExternalInterface(...)` 调用 SWF 回调，保证 WebView 中的开关切换生效。
- **构建路径修正**：仓库迁移到 `ZMXY1` 后，`build_apk.ps1` 改用 `$PSScriptRoot`，可从任意工作目录正确构建当前工程。

### 本次（v9）

- **灵魂结算修正**：一键出售现在使用英雄实际持有的 `User` 结算，先转数值再累加，
  并在资源 `value` 为 0 时按品质回退为 10/20/40，避免出售后灵魂不增长。
- **地图保存交互补强**：保存按钮监听鼠标按下、抬起和舞台坐标兜底，保存有 700ms 防重复，
  并显示“存档成功/失败”浮动提示。
- **返回地图自动保存**：`SelectPLace.added` 在地图真正进入舞台时立即调用本地存档，
  并在解锁逻辑修改进度前完成保存，随后显示“保存成功”。
- **一键出售**：背包新增“一键出售”按钮，只出售背包内粗糙、普通、优秀装备，
  按装备价值累加灵魂和积分，已装备物品与精良以上装备不受影响。
- **Boss 必掉装备**：`BaseMonster.fallEquip()` 的判定改为 Boss 直接进入掉落流程，
  普通怪仍保持原概率。
- **章节自动保存 + 主动保存**：每次 `LevelClear` 自动写入本地存档；
  世界地图保存按钮增加 `MOUSE_UP` 区域兜底、重复点击保护和始终可用状态。
- **装备介绍条件显示**：只有资源提供非空 `instruction` 时才显示“介绍：”，
  空简介不再显示“介绍（无）”。

### 本次（v8）

- **手柄八键映射补齐**：`A=跳`、`B=攻`、`X=技1`、`Y=技2`、
  `LB=技3`、`RB=技4`、`LT=技5`、`RT=无双`，1P/2P 使用同一套逻辑。
- **移除界面调试层**：删除 `player.html` 左上角状态信息和右下角日志浮层，
  同时移除点击坐标打印、日志镜像和多余调试监听。

### 本次（v7）

- **背包详情与长按菜单**：详情面板和装备/赠送/出售菜单改挂到 `BackPack` 根节点，
  避免被物品格裁剪；短按/鼠标移入显示资源自带详情，按住 500ms 显示操作菜单，
  长按后的松手点击不会再误关菜单。
- **修正实际运行路径**：游戏打开背包时调用的是主 `main.swf` 内嵌的
  `export.pack.*` 类，不是单独加载的 `backpack_v2.swf`；现在两个 SWF 中的同名类已同步替换。
- **装备详情单窗口**：每次查看装备前先移除背包内所有旧的 `AttributeCon`，再创建当前装备的信息窗口，
  避免多个半透明面板叠在一起遮住 key、value 和介绍。
- **中文字体修正**：本地 Ruffle 可视化验证确认 `canvas` 字体渲染器不会绘制非粗体中文；
  装备详情所有 key/value 和介绍改为粗体设备字体后，中文标签、数值和说明均正常显示。
- **装备详情文本**：`AttributeCon` 使用固定文本宽度和 `canvas` 设备字体渲染，
  修复中文名称、属性、简介和“价值/灵魂”文本缺省或只显示数字的问题；
  品质、类型和属性改为同一行的“key：value”布局，介绍使用独立的多行文本区域。
- **本地存档**：`MemoryClass` 按角色槽位写入 `SharedObject`（`save0/save1/save2`），
  同时保留旧 `saveData` 兼容；主菜单会从本地存档判断“继续游戏”，不再只检查内存槽位。
- **保存提示**：保存按钮会写入并 `flush()` 本地存档，成功/失败分别显示“存档成功/存档失败”。

### 本次（v6）

- **提高装备与灵魂掉落**：`BaseMonster.fallEquip()` 的装备掉落概率倍率由 `1.25` 提高到 `3.0`；
  红色灵魂基础数量由 `2~4` 提高到 `6~10`。
- 同时恢复 `fallEquip` 的 `NEED_ACTIVATION` 方法标志，避免替换方法后 AVM2 报
  `OP_newactivation used in method without NEED_ACTIVATION flag`。
- 并恢复 `fallEquip` 原有的局部槽位 traits（slot 1~10），避免 AVM2 报
  `Slot 8 exceeds slotCount=0`。
- **背包详情文本**：移除额外生成的通用简介，改为继续使用装备对象自带的
  `instruction`、属性数值、品质、类型和价值；修正 `AttributeCon` 中文本换行高度计算顺序，
  避免资源里的简介文本被裁成空高。
- **装备操作**：`PackThings` 现在会沿父级查找真实 `BackPack`，不再只依赖固定两层嵌套；
  `BackPack.equip()` 增加槽位、角色和物品校验，修复武器/防具装备按钮失效的问题。
- **背包装备触摸交互**：短按装备图标显示原有属性/简介面板；按住 500ms 才显示装备、赠送、出售选单。
  根节点的空白点击不再把短按刚显示的详情面板立即关闭。
- **蓝/橙灵魂数量**：蓝灵魂和橙灵魂的分档数量均由 `3/2/1` 提高到 `6/4/2`。

### 本次（v5）

- **修复第一关第二场卡死（`BaseMonster.selectTarget`）**：主 SWF 里该方法的反编译结果是
  `IllegalOperationError("Not decompiled due to error")` 占位抛错。第二场怪物 AI 每帧调用
  `selectTarget()` 时触发 `enterFrame` 异常，整帧逻辑随之中断，表现为角色无法控制、卡在画面中。
  已把该方法恢复为原始选目标逻辑（优先 `assignTarget()`，再检查 `hero1` / `hero2` 的距离和视野）。
- 已用 FFDec 只替换 `base.BaseMonster` 的 `selectTarget` 方法体（method body `1592`），
  不再整类重编译；反编译核验新的 p-code 中不再包含
  `IllegalOperationError("Not decompiled due to error")`，`myIntelligence()` 与 `destroy()` 保持原字节码不变。
- 同时把 `selectTarget` 的 `maxstack` 从 `2` 修正为 `3`，避免 Ruffle AVM2 验证阶段出现
  `VerifyError #1023: Stack overflow occurred`。
- **手柄跳跃修正**：`A` 键原先被映射为“上”，现在 `A`/`B` 都映射到跳跃；方向仍由十字键和左摇杆负责。

### 本次（v4）

- **修复「第二个场景卡死」（真因）**：卡死不是游戏逻辑错乱，而是安卓主线程被
  `android.graphics.HardwareRenderer.nSyncAndDrawFrame` 堵死（单次 2–5 秒）。
  触发点是 `MainActivity` 给 WebView 设置了 `LAYER_TYPE_HARDWARE`——在本来就已经硬件加速的
  WebView 上再套一层全屏图层，渲染线程被压垮后主线程饿死：角色定住、所有按键失效、
  怪物不再攻击，最后弹「应用无响应」。已移除该行。1080×2400 的真机同理。
- **给 Ruffle 画布加分辨率上限**：Ruffle 会把画布开成「元素尺寸 × devicePixelRatio」，
  在 2400×1080 的屏上就是 240 万像素。`player.html` 现在把播放器放进一个按
  `MAX_CANVAS_PIXELS = 1600000` 缩放的容器（再用 CSS transform 放大回全屏），
  画布缓冲变小、显示尺寸不变；1080p 屏上不会触发，更高分辨率的屏才生效。
- **修复 `delete global[this];` 抛异常（真凶）**：游戏源码里有 5 处 AVM1 遗留写法
  `delete global[this];`（`base/BaseMonster`、`base/BaseBullet`、`base/BaseHero`、
  `export/cure/SmallHP`、`my/FallEquipObj`）。AVM2 没有 `global` 这个变量，
  Ruffle 每次执行到就抛 `ReferenceError: Variable global is not defined`，
  把怪物死亡、掉落物回收的收尾流程打断（logcat 里表现为 `error dispatching event "enterFrame"`，
  怪物不再攻击、角色卡住）。这 5 处已全部删除。

- **技能映射补齐**：孙悟空 5 个主动技能里，第 2 个（奔跑攻击）原本只在「奔跑中按普攻」时触发，
  而 `技2` 映射到的是 `normalHit()`。现在 `技1..技5` 与 `技能1..技能5` 一一对应。
- **掉落修复重新生效**：`base/BaseMonster.as` 的 `fallList` 离线补表 + `my/FallEquipObj.as` 的
  `fall_<fillName>` 取值已重新打进主 SWF（上一版曾按用户要求回退，本次为修「只掉灵魂不掉装备」重新启用）。


### 本次（v3）

- **掉落相关改动全部回退**：`base/BaseMonster.as` / `base/BaseAura.as` 已恢复为原始代码
  （掉宝率 `probability * 1.25`、红灵气球 2~4 个、绿/蓝/白档 4%/8%/12%、血瓶蓝瓶 50%，
  没有同屏上限）。已用原始源码重新编译并反编译比对，掉落区代码与原始文件**逐字一致**。
- 上一版加的卡死看门狗（`KeyBoardControl` + `BaseHero`）**保留**，它与掉落无关。
- 关于「卡死」：掉落量下调并没有解决问题，所以已按你的要求恢复原状。
  如果还卡，下一步建议从**渲染负载**入手（见下条限制），而不是改掉落逻辑。

### 上一版（v2）

- **返回键 = Esc**：手机返回键现在打开 / 关闭暂停菜单。
- **无双爆气映射**：右下弧上第 6 键标签改为「无双」，映射空格（Flash 32）；能量槽满 100 后生效。
- **触屏 HUD 可点**：修复了虚拟按键把圆环中心也当成命中区、从而吞掉游戏点击的问题；
  现在设置 / 背包 / 技能图标都能直接点。
- **暂停菜单可正常开关**：补 `SetMenu` 命名与 `btn_x` 绑定。
- **卡死看门狗**：修复方向键 keyup 丢失导致的“角色永久奔跑且攻击失效”。
- **读档槽位修正**：`GameMenu.onComplete` 改用存档内的 `playNum`。
- **按键全部移入两侧黑边**：顶栏竖排在右上黑边，WASD 在左下黑边，攻/跳/技1..技4/无双在右下黑边，不遮挡画面。
- **键位编辑器**：可拖动按钮、调大小、保存 / 重置，位置按屏幕比例记忆。
