# 造梦西游2 · 十殿阎罗篇 Android 离线版

把 Flash 游戏《造梦西游2：十殿阎罗篇》移植为 Android 离线 APK。游戏本体、Ruffle 运行时、关卡资源、触屏按键和手柄桥接全部在 APK 内，不依赖外部文件。

- 安装包：`zmxy2-v1.0.1-gameplay-sync.apk`（同内容覆盖名：`zmxy2-offline.apk`）
- 大小：53,786,954 字节（约 51.3 MiB）
- SHA-256：`D1A75D88C0F72019A61A29B0986AAAEF9509C86552E9E7770B1844D9620B78C4`
- 包名：`com.zmxy2.offline`，版本 `1.0.1`（versionCode `2`）
- 最低 Android 8.0（API 26），目标 Android 14（API 34）
- 主 SWF：`apk/assets/game/main.swf`，2,292,908 字节，SHA-256 `1F579DE0C2CF1E179B24714D4176B0B334430B70962678645F85FA53A0E1AFFC`

> 许可说明：原创移植代码沿用工作区根目录 `LICENSE`（AGPL-3.0 + Commons Clause + 附加非商业条款，属 source-available，不是 OSI 开源软件）。《造梦西游2》原版 SWF、美术、音频、文字及商标权利归原权利人所有，本目录不构成对游戏资源的再授权；来源与文件哈希见 `resources/github/lhl1_dream-maker-jtw2-offline/SOURCE.json` 及工作区根目录 `THIRD_PARTY_NOTICES.md`。

## 安装与启动

1. 将 `zmxy2-offline.apk` 传到 Android 手机并安装（首次允许“未知来源”）。
2. 启动后，Android 首次会显示系统“全屏显示”提示，点 **Got it / 知道了**；之后不再出现。
3. 等待 Ruffle WASM 初始化并加载本地游戏资源。首次启动需要数秒到十几秒；之后直接离线游玩。
4. 若手机上同时安装了造梦西游 1，两者包名、存档目录、固定端口和按键配置均相互独立。

## 按键映射

### 屏幕按键

所有屏幕按键都画在游戏画面两侧的黑边里，不遮挡 940×590 游戏画面，支持多指同时按（左手方向 + 右手攻击/技能）。

| 位置 | 按钮 | 注入 Flash 键 |
|---|---|---|
| 左侧方向键 | `W` `A` `S` `D` | W / A / S / D |
| 右下主按键 | `攻` | `J` |
| 右下圆弧 | `跳` | `K` |
| 右下圆弧 | `技1` | `L` |
| 右下圆弧 | `技2` | `U` |
| 右下圆弧 | `技3` | `I` |
| 右下圆弧 | `技4` | `O` |
| 右下圆弧 | `无双` | `Space` |
| 右下圆弧（金色） | `法宝` | **`H`（新增）** |

说明：孙悟空可在技能窗看到 `WJ`、`DDJ`、`U`、`I`、`O` 五种技能；其中 `W+J` 和 `DD+J` 可用屏幕上的 `W`/`D`/`攻` 组合完成，`U/I/O` 对应 `技2/技3/技4`。唐僧与猪八戒的第 1 技能使用 `L`（`技1`）。

右上角 Android 覆盖按钮：

- **按键**：显示 / 隐藏虚拟按键；
- **单人 / 双人**：切换 1P / 2P 屏幕键位；
- **编辑**：拖动任意按钮、用滑杆缩放整套按键、保存或重置。布局按屏幕比例保存在 `zmxy2_controls`，版本升级时会因 `LAYOUT_VERSION` 变化自动回到新默认布局。
- **一念神魔·开/关**：开启/关闭英雄攻击 ×11 与 100% 吸血；状态跨重启保存。

### 手柄（1P / 2P 通用）

| 手柄键 | 动作 | 注入 Flash 键 |
|---|---|---|
| 十字键 / 左摇杆 | 移动 | P1: WASD；P2: 方向键 |
| `A` | 跳跃 | `K` / 小键盘 `2` |
| `B` (Xbox) / `○` (PS) | 攻击 | `J` / 小键盘 `1` |
| `X` (Xbox) / `□` (PS) | 技1 | `L` / 小键盘 `3` |
| `Y` (Xbox) / `△` (PS) | 技2 | `U` / 小键盘 `4` |
| `LB` | 技3 | `I` / 小键盘 `5` |
| `RB` | 技4 | `O` / 小键盘 `6` |
| `LT` | 无双 | `Space` / 小键盘 `0` |
| **`RT`** | **法宝** | **`H` / 小键盘 `7`（新增）** |
| `START` / `ESC` | 暂停菜单 | `Esc` |
| `SELECT` / `BACK` | 背包 | `C` |
| `L3`（左摇杆按下） | 技能窗 | `V` |
| `R3`（右摇杆按下） | 法宝栏 | `B`（Android 端扩展） |

- 触发器同时兼容 `KEYCODE_BUTTON_L2/R2`、`AXIS_LTRIGGER/RTRIGGER`、`AXIS_BRAKE/GAS`，阈值 `0.60`。
- 摇杆死区 `0.32`；支持双手柄（先插入 = 1P，第二个 = 2P）与热插拔。
- 适配器把 Xbox 的 `A/B/X/Y` 视作位置键；PS 手柄的 `×/○/□/△` 分别对应相同位置。

### 实体键盘（P1）

`A/D/W/S` 移动，`J` 攻击，`K` 跳跃，`L/U/I/O` 技能，`Space` 无双，**`H` 法宝**，`C` 背包，`V` 技能窗，`B` 法宝栏，`Esc` 暂停。手机返回键等同 `Esc`。

## 存档

- 使用 Ruffle `SharedObject`（本地 WebView `localStorage`），对象名 `DreamWork_XYCS`，origin 固定为 `http://127.0.0.1:46124`。
- 新游戏进入大地图时自动保存到槽位 0；通关清场时自动保存；继续游戏读取的槽位（0–5）在之后自动保存时写回同一槽位。
- 大地图“保存游戏”仍可手动保存：新游戏的槽位已在首次进图时设为 0，手动保存直接覆盖当前槽位；冷却时间由原版 30 秒调整为 1 秒。
- 继续游戏对话框显示标题（角色名）与时间；槽位 7 仍用于猪八戒解锁标记。
- 不要修改固定端口 46124，也不要允许 `AssetServer` 回退到临时端口，否则原 WebView origin 变化会读不到旧存档。
- 卸载应用或在系统设置中“清除数据”会删除本地存档。

## Android 端功能修改

参考 `ZMXY1/ZMXY_ANDROID_PORT_HANDOFF.md` 的移植经验，本版本完成：

1. **离线化**：Ruffle 0.8.0 Web 运行时 + 本地 `AssetServer`（仅绑定 `127.0.0.1:46124`）+ WebView 离线请求拦截；所有 22 个 SWF（主 SWF + 21 个资源/关卡 SWF）在 APK 内。
2. **自动存档 / 快速手动存档**：见上节。
3. **H 键完整映射**：`H` 是原版“法宝”使用键，映射到金色“法宝”屏幕键、手柄 `RT`、手柄扳机轴及键盘 `H`，不是重命名技能键。
4. **B 键扩展**：为 `RoleInfo._keyboardUp` 增加 `B → fbClick(null)`，用于打开法宝栏；手柄 `R3` 与实体键盘 `B` 可直接使用。
5. **背包单信息面板**：`ShowObj` 使用静态 `activeOwner`，切换/移出物品时先关闭旧 `AttributeCon`，避免半透明面板叠加。
6. **中文粗体修复**：`AttributeCon` 的所有动态字段统一使用 `_sans`、`bold=true`、`embedFonts=false`，避免 Ruffle canvas 字体渲染器出现中文不显示；面板固定宽 340、正文区 300，空简介不再占位。
7. **一键出售**：背包右上角“一键出售”按钮（Flash 坐标 636,48）打开“粗糙 / 普通 / 优秀”菜单；只出售 `player.zblist` 中对应品质且不在 `curarray`（已装备）中的装备；品质值缺失/为 0 时回退为 粗糙 10、普通 20、优秀 40；同步累加 `lhValue` 与 `myscore` 并刷新面板。精良及以上、已装备物品不会被出售。
8. **触屏进关修复**：Ruffle 对地图里的 `MovieClip` 关卡入口不合成触摸 `CLICK`，`SelectPLace` 增加 `stage.MOUSE_UP` 兜底：对已解锁关卡按按钮实际 `getBounds` 做命中检测并进入关卡。该修复已用 Android 模拟器 `adb input tap` 实测。
9. **一念神魔开关**：右上控制层新增“一念神魔·开/关”，状态保存在 `zmxy2_settings.shenmo_enabled`；通过 Ruffle `ExternalInterface` 与 `config.Config` 双向同步。开启后所有英雄（含影分身与法宝伤害）攻击倍率 ×11，`MonsterIsBeat` 事件按本次伤害 100% 吸血并受最大生命值限制。
10. **掉落增强（同步 ZMXY1）**：`BaseMonster.fallEquip` 让 Boss 击杀必定进入装备掉落流程，普通怪装备概率倍率由 `1.5` 提高到 `3.0`；Boss 缺少 `fallList` 时使用 ZMXY2 装备名回退表，平等王特殊装备 `gzyj` 也必定掉落。`dropAura` 将红色灵魂数量由 `2~4` 提高到 `6~10`，蓝/白灵魂分档数量同步为 `6 / 4 / 2`。这两项通过方法级 PCode 补丁，不整类替换 `BaseMonster`。

## 更新记录

### v1.0.1（versionCode 2）

- 新增 Android“一念神魔·开/关”开关：状态持久化，经 Ruffle `ExternalInterface` 与 SWF 同步；开启后英雄攻击倍率 ×11，并按本次伤害 100% 吸血。
- 同步 ZMXY1 掉落改动：Boss 击杀必掉装备，平等王专属 `gzyj` 必掉；普通怪装备概率倍率由 `1.5` 提高到 `3.0`。
- 小怪红色灵魂基础数量由 `2~4` 提高到 `6~10`，蓝色/白色灵魂高档数量同步为 `6 / 4 / 2`。
- 保持固定端口 `46124`、原包名与签名密钥不变，可覆盖安装并继续读取既有本地存档。
- 重新构建并验证 `zmxy2-v1.0.1-gameplay-sync.apk`；静态校验与一念神魔桥接/战斗回归记录见 `docs/verification/`。

## 构建

在 `C:\Users\puxif\Desktop\zmxy` 下执行：

```powershell
# 仅重建 SWF（使用 ZMXY1 的 FFDec 与 playerglobal.swc）
& .\zmxy2\swf\build_swf.ps1

# 重建 APK（默认复用 build\swf\main_patched.swf）
& .\zmxy2\build_apk.ps1

# 从干净状态全量重建 SWF + APK
& .\zmxy2\build_apk.ps1 -RebuildSwf

# 清理模拟器/测试/中间产物，只保留可交付内容
& .\zmxy2\tools\cleanup_temp.ps1
```

构建工具：JDK、Android SDK `build-tools\34.0.0`、`platforms\android-34\android.jar`、FFDec 15.0.0（`ZMXY1\ffdec`）、`ZMXY1\flashlib\playerglobal.swc`。签名密钥为 `build\zmxy2.keystore`（alias `zmxy2`，口令 `zmxy2_1234`）；同包名升级必须保留该 keystore。

## 验证

- 静态验证记录：`docs/verification/static-verification.txt`（`aapt2 dump badging`、`apksigner verify --verbose --print-certs`、`zipalign -c -p 4` 全部通过；v2/v3 签名有效）。
- 玩法同步回归：`docs/verification/desktop-shenmo-bridge.log` 验证一念神魔开关往返握手（`1 → 0`）与零运行错误，`desktop-shenmo-combat.log` 验证开启状态下进入战斗、移动与攻击无 AVM/JS 错误。
- 手柄映射日志：`docs/verification/android-gamepad-mapping.log`（`adb shell input gamepad keyevent` 逐键注入并核对 `sendKey`）。
- 截图：`docs/screenshots/`，包括主菜单、地图/自动存档、战斗与屏幕按键、一键出售、继续游戏对话框、触摸进关。
- 已在 Android 14 x86_64 模拟器（2400×1080，dpi 420，`-gpu host`）完成：新游戏 → 单人 → 孙悟空 → 地图自动保存 → 触屏进第一关 → 屏幕按键移动/攻击/跳跃/无双/法宝 → `C` 背包 → 一键出售菜单 → 杀进程后继续游戏读档。
- **模拟器渲染注意**：`-gpu swiftshader_indirect` 的软件 GL 只有 256 个顶点 uniform 向量，Ruffle 默认 `wgpu-webgl` 会报错；`preferredRenderer: "webgl"` 旧渲染器在 SwiftShader 上会出现几何撕裂，`"canvas"` 极慢。因此模拟器请用 `-gpu host`；APK 保持与 ZMXY1 相同的 `preferredRenderer: null`（自动选择 `wgpu-webgl`），真实手机需在目标机型确认 GPU 能力。
