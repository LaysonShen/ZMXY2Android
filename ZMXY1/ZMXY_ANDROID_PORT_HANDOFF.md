# 造梦西游 1：浏览器 Flash 到 Android 离线 APK 移植总结

> 本文件是交接文档，不是原始游戏资源说明。新会话应先读完本文件，再动工程。

## 1. 当前基线

- Git 仓库根目录：`C:\Users\puxif\Desktop\zmxy`；项目目录：`C:\Users\puxif\Desktop\zmxy\ZMXY1`
- Android 包名：`com.zmxy.offline`
- 当前版本：`1.0.14`，versionCode `15`
- `minSdk 26`，`targetSdk 34`
- 当前成品：`zmxy-v1.0.14-combo-shenmo.apk`（并覆盖 `zmxy-offline.apk`）
- APK SHA-256：`CCC7DFF7A6E414C27169F5F30ED74DA97D5C55CEDAAF637C19B9A6FBF8CD6D31`
- 当前主 SWF：`apk/assets/game/main.swf`
- 当前背包 SWF：`apk/assets/game/backpack_v2.swf`
- 主 SWF SHA-256：`2F7FE8292060732B5038D7D8A2B9F375CA838FF25729C99BBE31034212F71933`
- 背包 SWF SHA-256：`ED97984892FBDB6B0AA46C2BCE66975265F2F52C2A770D1E7481D74C00208455`
- 远程为 `git@github.com:LaysonShen/ZMXY2Android.git`。

### 1.1 许可与第三方来源

- 本项目原创移植代码采用 AGPL-3.0 + Commons Clause + 附加非商业条款，完整条款见仓库根目录 `LICENSE`。
- 该许可禁止商业使用，并要求衍生作品和网络部署继续使用同一许可；项目属于 source-available，不是 OSI 开源软件。
- Ruffle 0.8.0 Web 版来源：<https://github.com/ruffle-rs/ruffle>，上游许可为 MIT OR Apache-2.0。
- FFDec 来源：<https://github.com/jindrapetrik/jpexs-decompiler>，上游许可为 GPL-3.0。
- 原游戏《造梦西游 1》（七魔王篇 V1.6）来自 4399 小游戏平台；SWF、美术、音频、文字和商标权利归原权利人所有。
- 完整第三方文件清单、许可副本和权利边界见仓库根目录 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

最终安装包应同时保留版本化文件名和 `zmxy-offline.apk` 覆盖名。

## 2. 总体方案

1. 保留原始 Flash 游戏本体和子 SWF：
   - `main.swf`
   - `Role.swf`
   - `Monster_v1.swf`
   - `Monster2_v4.swf`
   - `Monster3_v3.swf`
   - `OtherMat_v5.swf`
   - `backpack_v2.swf`
   - `Music.swf`
2. 把 Ruffle Web 版放入 `apk/assets/ruffle/`，由 WebView 加载。
3. APK 内启动一个绑定 `127.0.0.1:46123` 的本地 HTTP 服务 `AssetServer`，从 APK assets 提供 HTML、JS、WASM 和 SWF。
4. 固定端口很重要：Ruffle 的 `SharedObject` 存在浏览器 `localStorage` 中，而 localStorage 按 origin（协议+主机+端口）隔离。端口改变会导致读不到旧存档。
5. Android 层负责：
   - 全屏横屏 WebView
   - 触屏虚拟按键和多点触控
   - 手柄事件转换
   - 手柄/按键注入 Ruffle
6. 游戏层负责：
   - 原游戏战斗逻辑
   - 背包装备、信息面板、一键出售
   - 本地存档、自动保存
   - Boss 掉落

## 3. Android 工程结构

```text
apk/
  AndroidManifest.xml
  assets/
    player.html
    game/*.swf
    ruffle/ruffle.js
    ruffle/*.wasm
  src/com/zmxy/offline/
    MainActivity.java       WebView、生命周期、输入分发
    AssetServer.java        本地静态资源服务器
    ControlsView.java       触屏按键、布局编辑、多点触控
    KeyMap.java             Flash 键位描述
    GamepadBridge.java      Android 手柄 -> KeyMap
```

关键 Java 文件：

- `MainActivity.java`：WebView、全屏、返回键=Esc、刷新率、输入事件转 JS。
- `ControlsView.java`：WASD、攻/跳、技1..技5、无双，布局保存到 SharedPreferences。
- `KeyMap.java`：P1/P2 的 DOM key/code/location。
- `GamepadBridge.java`：手柄按键、十字键、左摇杆、扳机轴和双玩家分配。
- `AssetServer.java`：只监听 `127.0.0.1`，优先端口 `46123`。

## 4. Ruffle/WebView 设置

`apk/assets/player.html` 的核心设置：

```js
deviceFontRenderer: "canvas",
logLevel: "error",
scale: "showAll",
letterbox: "on",
contextMenu: "off",
backgroundExecutionMode: "main-thread",
allowScriptAccess: true,
```

必须保留：

- `DOM storage`：`MainActivity` 中 `setDomStorageEnabled(true)`。
- 固定 origin：`AssetServer` 使用 `46123`。
- `touch-action: none` 和横屏布局。
- 画布上限 `MAX_CANVAS_PIXELS = 1600000`，避免高分辨率 WebView 把 Android 渲染线程压死。
- 不要重新添加 `webView.setLayerType(View.LAYER_TYPE_HARDWARE, null)`；该设置曾导致第二场景严重卡顿/ANR。
- 不要把调试状态层重新加回 `player.html`。最终界面已删除左上角状态层、右下角日志层、点击坐标打印和日志镜像。
- `allowScriptAccess` 必须为 `true`，否则 Ruffle 默认禁用 `ExternalInterface`，Android 的“一念神魔”开关无法写入 SWF。

### CJK 字体坑

本地测试确认：Ruffle `canvas` 字体渲染器对 `bold=false` 的中文字符会出现“只显示数字、英文，中文消失”的现象。

装备详情中的动态文本必须使用：

```as3
format.font = "_sans";
format.bold = true;
field.embedFonts = false;
```

不要用非粗体动态 `TextField` 显示装备 key 或中文 value。

## 5. 存档

### 5.1 SharedObject

`storage/MemoryClass.as` 使用：

```as3
SharedObject.getLocal("DreamWork_XYCS")
```

保存时：

- 按角色槽位写入 `save0`、`save1`、`save2`。
- 同时保留旧 `saveData` 兼容旧存档。
- 写入后调用 `flush()`。
- `lastSaveOk` 用于 UI 判断成功/失败。

槽位规则：

- `save0`：唐僧单人
- `save1`：孙悟空单人
- `save2`：双人

读取时必须同时检查：

- 内存 `storageN`
- `so.data["saveN"]`
- 旧 `so.data.saveData`

### 5.2 自动保存

两层保存：

1. `MainGame.__levelClear()`：每一场 `LevelClear` 后、销毁战斗场景前保存。
2. `SelectPLace.added()`：地图场景真正进入舞台时立即保存，并在自动解锁章节逻辑修改 `curBigStage/curBigLevel` 之前执行。

第二层显示：

```text
保存成功
```

实现位置：

- `build/final_main_scripts/scripts/my/MainGame.as`
- `build/final_main_scripts/scripts/export/SelectPLace.as`

### 5.3 地图保存按钮

地图上的“保存游戏”按钮同时保留：

- SimpleButton `CLICK`
- SimpleButton `MOUSE_DOWN`
- 舞台 `MOUSE_DOWN` 坐标兜底
- 舞台 `MOUSE_UP` 坐标兜底
- 700ms 防重复保存

保存按钮必须保持 `enabled=true`、`mouseEnabled=true`、`visible=true`。成功后显示“存档成功”，失败显示“存档失败”。

## 6. 按键映射

### 6.1 游戏原始键位

单人 P1：

- 移动：`A/D/W/S`
- 攻击：`J`
- 跳跃：`K`
- 技能：`L/U/I/O`
- 无双：`Space`
- 背包：`C`
- 技能窗：`V`
- 菜单：`Esc`

双人 P2 使用方向键和数字键盘一套映射，具体定义看 `KeyMap.java`。

### 6.2 自定义技能键

游戏通过 `KeyBoardControl.castActiveSkillByIndex` 把技能键映射到五个技能槽。当前 `KeyMap` 使用：

- P1 技1..技5：`G/H/N/P/Q`
- P2 技1..技5：`B/E/F/M/R`

不要重新把技能键绑定到 `normalHit()`；技2 应调用 `Role1.doSkill2()` 或对应奔跑攻击。

### 6.3 手柄八键

1P/2P 统一使用标准手柄映射：

| 手柄键 | 动作 |
|---|---|
| `A` | 跳跃 |
| `B` | 攻击 |
| `X` | 技1 |
| `Y` | 技2 |
| `LB` | 技3 |
| `RB` | 技4 |
| `LT` | 技5 |
| `RT` | 无双 |

方向由十字键和左摇杆控制；`START/ESC` 为菜单，`SELECT` 为背包，`L3/R3` 为技能窗。

触发器要同时支持：

- `KEYCODE_BUTTON_L2/R2`
- `AXIS_LTRIGGER` / `AXIS_RTRIGGER`
- `AXIS_BRAKE` / `AXIS_GAS`

当前 `GamepadBridge` 支持双手柄、热插拔和左右摇杆死区 `0.32`。修改映射后应运行反射检查或实际手柄测试。

### 6.4 JavaScript 键盘注入

Ruffle 通过 `KeyboardEvent.key` 和 `KeyboardEvent.location` 推 Flash 键码。`code` 只用于配对 keydown/keyup。

注入入口：

```js
window.zmxyKey(type, key, code, location)
```

Android 不得只发送 Android keycode，必须让 `KeyMap.Key` 生成一致的 DOM key/code/location。

## 7. 触屏界面

- 全部按键放在游戏左右黑边，不覆盖 940x590 的游戏画面。
- 触屏按键由 `ControlsView` 绘制，不使用普通 Android Button。
- 必须支持多点触控：左手方向、右手攻击/技能可以同时按。
- `ControlsView.onTouchEvent` 只消费落在按键命中区的 pointer，其他触摸必须放给 WebView，否则游戏画面和背包会点不到。
- 编辑模式支持拖动按钮和调整整体大小，布局按屏幕比例保存到 SharedPreferences。
- 右上角“按键/单人/双人/一念神魔/编辑”是 Android 覆盖层，不是 Flash 内部 HUD。

### 7.1 一念神魔

- Android 按钮：`MainActivity.buildShenmoButton()`，显示“一念神魔·开/关”，状态写入 `zmxy_settings` 的 `shenmo_enabled`。
- JS 桥接：`player.html` 的 `window.zmxyShenmo(enabled)` 使用 `document.getElementById("ruffle-player").ruffle().callExternalInterface("zmxySetShenmo", enabled)`；不要直接对 DOM 元素调用 `callExternalInterface`。
- SWF 注册：`GMain.setupShenmoBridge()` 注册 `zmxySetShenmo` callback，并通过 `zmxyGetShenmo` 拉取 JS 当前状态，兼容页面先加载而 SWF 后初始化的顺序。
- 伤害：`Config.shenmoScalePower()` 在开关打开时把英雄原始攻击力乘 11；`Role1`、`Role2`、`Role2Shadow` 的 `getRealPower()` 都必须调用它。
- 吸血：`GMain.onMonsterIsBeat()` 监听现有 `MonsterIsBeat` 事件，按本次伤害为攻击者 `cureHp()` 回血，自动受最大生命值上限约束。
- 不要为了实现该功能整类替换 `BaseMonster`；该类的 Boss 掉落 `fallEquip` 依赖方法体 p-code 和恢复后的元数据。

## 8. 背包信息页

### 8.1 必须同时修改两份类

游戏实际打开背包时使用主 `main.swf` 内嵌的 `export.pack.*` 类，不是独立 `backpack_v2.swf` 的类。

因此每次修改以下类都必须同步替换两份 SWF：

- `export.pack.BackPack`
- `export.pack.PackThings`
- `export.pack.ShowObj`
- `export.pack.AttributeCon`

否则会出现“代码改了但实机没变化”的假修复。

当前 source-of-truth：

- `build/current_backpack_scripts/scripts/export/pack/*.as`

### 8.2 单窗口规则

打开任意装备信息前：

1. 删除当前 `BackPack` 根节点下所有旧的 `AttributeCon`。
2. 删除当前 `ShowObj` 自己的旧面板。
3. 再创建新面板。

`ShowObj` 使用静态 `activePanel` 并扫描 `BackPack` 子节点，避免多个半透明面板叠加遮挡文本。

### 8.3 交互

- 短按/鼠标移入：显示详情。
- 长按 500ms：显示“装备/赠送/出售”菜单。
- 长按后的松手点击不能再显示详情，也不能把菜单立即关闭。
- 装备详情和菜单挂到 `BackPack` 根节点，避免被物品格裁剪。
- 菜单和面板位置靠近物品格，但不能越出 940x590 的游戏区域。

### 8.4 文本布局

`AttributeCon` 当前规则：

- 面板固定宽 `PANEL_WIDTH = 340`。
- 文本区固定宽 `TEXT_WIDTH = 300`。
- `品质：粗糙`、`类型：武器 · 战士`、`攻击力：4` 使用单行 `key：value`。
- 所有动态中文字段 `bold=true`。
- 装备介绍使用独立多行区域，自动换行、自动增加面板高度。
- 资源 `instruction` 为空时完全不显示“介绍：”，不要显示“介绍（无）”。
- 装备数据仍来自 `MyEquipObj` 自带字段：
  `ename / quality / etype / user / ehp / emp / eatt / edef / ecrit / emiss / eahp / eamp / instruction / value`。

## 9. 一键出售

位置：`BackPack.createSellCombo()` / `createSellMenu()` / `sellQualitySelected()` / `sellByQuality()`。

规则：

- 背包右下角是“一键出售 ▼”ComboBox，展开后提供 `粗糙`、`普通`、`优秀`、`精良` 四个选项。
- 点选某一品质后，只出售背包 `zblist` 中该品质的装备，并立即刷新背包和人物信息。
- 不出售已装备的 `curarray`。
- 菜单向上展开，避免超出 940x590 的游戏区域。
- 资源 `value` 为 0 时回退为：粗糙 10、普通 20、优秀 40、精良 80。
- 使用 `this.hero.getPlayer()` 作为实际 `User` 所有者，而不是只信背包里的 `this.player` 引用。
- 先 `Number(lhValue)`，再累加，避免字符串拼接或 `undefined/NaN`。
- 同步更新 `lhValue` 和 `myscore`，然后刷新背包列表和人物信息。

ComboBox 是程序化 `Sprite` + 粗体 `TextField`，不是外部贴图资产；修改 `export.pack.BackPack` 时必须同时替换 `main.swf` 和 `backpack_v2.swf`。

## 10. 掉落和 Boss

`BaseMonster.fallEquip()` 的历史问题：

- 旧版 `fallEquip` 是 `Math.random() <= probability * 3`。
- 目标规则是 Boss 直接进入掉落流程，普通怪保持原概率。
- 当前补丁的语义是：`if (!isBoss)` 走随机逻辑，Boss 直接跳到掉落块。

关键注意事项：

1. 不要整类替换 `base.BaseMonster`。
2. `fallEquip` 必须保留：
   - 方法名 `base:BaseMonster:fallEquip`
   - `name_index=3283`
   - `flags=2`（`NEED_ACTIVATION`）
   - 10 个 body traits（slot 1..10）
3. 直接导入 pcode 会把方法名、flags 和 body traits 清零；必须导入后恢复元数据。
4. 方法体索引会随之前替换类而变化，不能硬编码旧值。历史上曾出现 `1592/1605/1617`，后续又出现 `1498/1479`，必须以当前 SWF 查询为准。

当前可复用工具：

- `build/tools/FindBody.java`：通过 FFDec API 查 `base.BaseMonster` 的 `fallEquip` body index。
- `build/tools/InspectBody.java`：检查 body index、method name_index、flags、traits 数。
- `build/tools/RestoreFallEquipBody.java`：从原始未损坏 SWF 恢复方法名、flags、参数类型和 body traits。
- `build/patch_drop_pcode/fallEquip_boss_symbolic_current.pcode`：Boss 条件 pcode。

推荐流程：

1. 从当前 `main.swf` 导出 XML/获取 body index。
2. 用 FFDec `-replace ... base.BaseMonster fallEquip_boss_symbolic_current.pcode <bodyIndex>`。
3. 用 `RestoreFallEquipBody` 从同一工程未导入 pcode 的主 SWF 恢复元数据。
4. 用 `InspectBody` 确认 `name=3283 flags=2 traits=10`。
5. 反编译 `fallEquip`，确认 Boss 分支进入掉落块，普通怪仍有随机分支。

不要把“导入 pcode 后能保存”当成成功；必须检查方法元数据和运行时的 AVM2 错误。

## 11. FFDec 操作

FFDec 路径：`C:\Users\puxif\Desktop\zmxy\ZMXY1\ffdec\ffdec.jar`

### 11.1 替换一个 AS3 类

```powershell
java -Xmx3072m -Djna.nosys=true -jar ffdec\ffdec.jar -timeout 300 `
  -config "playerLibLocation=flashlib\playerglobal.swc" `
  -replace input.swf output.swf export.pack.AttributeCon `
  build\current_backpack_scripts\scripts\export\pack\AttributeCon.as
```

每次替换后都要用 FFDec 重新导出类或源码，检查没有 `IllegalOperationError` / `Not decompiled due to error`。

### 11.2 PCode 方法体

```powershell
java -Xmx3072m -Djna.nosys=true -jar ffdec\ffdec.jar -timeout 300 `
  -replace input.swf output.swf base.BaseMonster `
  build\patch_drop_pcode\fallEquip_boss_symbolic_current.pcode <bodyIndex>
```

PCode 方法体索引可从 FFDec API 的 `ABC.findMethodBodyByName("base.BaseMonster", "fallEquip")` 得到。不要用旧文档中的固定数字。

### 11.3 编译/运行 body 工具

```powershell
$javac=(Get-Command javac.exe).Source
$java=(Get-Command java.exe).Source
$cp='ffdec\ffdec.jar;ffdec\lib\*'
& $javac -encoding UTF-8 -classpath $cp -d build\tools build\tools\FindBody.java
& $java -classpath "build\tools;$cp" FindBody build\main_sell_final.swf
```

## 12. 构建 APK

构建脚本：`build_apk.ps1`，脚本通过 `$PSScriptRoot` 定位 `ZMXY1`，可在任意当前目录调用。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File build_apk.ps1
```

脚本流程：

1. `aapt2` 编译/链接资源
2. `javac` 编译 Android 源码
3. `d8` 生成 `classes.dex`
4. 将 `classes.dex` 和 `apk/assets` 打包
5. `zipalign`
6. `apksigner` 签名

修改 Android manifest 版本号后再构建：

- `versionCode` 必须递增。
- `versionName` 用于确认用户安装的是新版。
- 当前签名为项目自签名，升级安装必须使用同一个 keystore。

## 13. 验证清单

构建后至少执行：

```powershell
& 'C:\Android\Sdk\build-tools\34.0.0\aapt2.exe' dump badging zmxy.apk
& 'C:\Android\Sdk\build-tools\34.0.0\apksigner.bat' verify --verbose zmxy.apk
& 'C:\Android\Sdk\build-tools\34.0.0\zipalign.exe' -c 4 zmxy.apk
```

真机验收：

- 冷启动 10 秒内看到 Ruffle SWF。
- 第一场可移动、攻击、跳跃、技能、无双。
- 第一场结束能到地图。
- 到地图自动出现“保存成功”。
- 地图“保存游戏”点击有提示。
- 杀进程重开，继续游戏能读回进度。
- 背包详情短按显示资源文本，长按 500ms 显示操作菜单。
- 切换装备时只剩一个信息面板。
- 打开背包能看到“一键出售 ▼”，展开后有“粗糙 / 普通 / 优秀 / 精良”四项。
- 点选对应品质后只卖出该品质未装备物品并增加总灵魂；已装备物品不受影响。
- 点击右上角“一念神魔·开/关”后，JS 与 SWF 握手值分别为 `1/0`，开关状态可跨重启保存。
- 开启“一念神魔”后英雄攻击为原伤害 11 倍，造成伤害时按伤害值回血且不超过生命上限。
- 手柄 A/B/X/Y/LB/RB/LT/RT 分别对应跳/攻/技1/技2/技3/技4/技5/无双。
- Boss 击杀有装备掉落；普通怪不应被误改成必然掉落。

## 14. 已知坑

1. **只改 `backpack_v2.swf` 不会改变实机背包**：主 `main.swf` 也有同名类。
2. **整类替换 `BaseMonster` 会破坏方法元数据**：只做方法体级 pcode 补丁，并恢复元数据。
3. **`canvas` 非粗体中文不可见**：装备详情动态中文必须粗体。
4. **多个信息面板会叠加**：显示新面板前清理 BackPack 根节点下所有旧 `AttributeCon`。
5. **pcode import 会清除方法名/flags/traits**：必须用恢复工具复制原元数据。
6. **不要用临时端口做最终存档版本**：固定 `46123`；端口变化会导致旧 localStorage 读不到。
7. **不要重新启用 WebView 额外硬件层**：会导致高分辨率设备卡顿/ANR。
8. **不要重新打开状态/日志 DOM 层**：最终 UI 已清理。
9. **Ruffle 的 ExternalInterface 默认关闭**：`player.html` 必须保留 `allowScriptAccess: true`，并通过 `element.ruffle().callExternalInterface(...)` 调用 SWF callback。
10. **一念神魔不要改 `BaseMonster` 类**：伤害倍率放在英雄 `getRealPower()`，吸血监听 `MonsterIsBeat`，避免破坏 Boss 掉落 p-code 元数据。

## 15. 新会话最短执行路径

如果要从当前基线继续修改：

1. 阅读本文件和 `README.md`。
2. 确认 `apk/AndroidManifest.xml` 版本号。
3. 修改 source：
   - Android：`apk/src/com/zmxy/offline/`
   - 背包：`build/current_backpack_scripts/scripts/export/pack/`
   - 主游戏：`build/final_main_scripts/scripts/`
4. 先用 FFDec 替换到临时 SWF，再反编译验证。
5. 将最终 SWF 复制到 `apk/assets/game/`。
6. 递增 `versionCode/versionName`，运行 `build_apk.ps1`。
7. 做签名、zipalign、类和真机检查。
8. 保存版本化 APK 和 SHA-256，同时覆盖 `zmxy-offline.apk`。

如果要从原始网页 Flash 重新开始：

1. 先完成原始 SWF 加载和 Ruffle 本地资源服务。
2. 再实现触控和手柄注入。
3. 再处理存档 origin 和 SharedObject。
4. 最后处理背包、装备详情、按键和掉落类补丁。
5. 每次修改类都检查“实际加载是哪一份 SWF”，避免再次只改了副本。
