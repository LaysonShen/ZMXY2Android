# ZMXY2Android

本项目包含《造梦西游》系列浏览器 Flash 版本到 Android 离线 APK 的移植工程：

- [`ZMXY1`](ZMXY1/)：《造梦西游 1》（七魔王篇 V1.6），包名 `com.zmxy.offline`。
- [`zmxy2`](zmxy2/)：《造梦西游 2：十殿阎罗篇》，包名 `com.zmxy2.offline`；含完整的 H（法宝）屏幕键与手柄 RT 映射、自动存档、一键出售、触摸进关修复、一念神魔开关、Boss 必掉装备与小怪灵魂掉落增益。成品为 `zmxy2/zmxy2-offline.apk`（版本化名 `zmxy2-v1.0.1-gameplay-sync.apk`）。

当前 zmxy2 发布版本为 `1.0.1`（versionCode `2`），APK SHA-256：`D1A75D88C0F72019A61A29B0986AAAEF9509C86552E9E7770B1844D9620B78C4`；详细安装、按键、存档、构建与验证记录见 [`zmxy2/README.md`](zmxy2/README.md)。

安装、操作、构建和交接说明见：

- [`ZMXY1/README.md`](ZMXY1/README.md)
- [`ZMXY1/ZMXY_ANDROID_PORT_HANDOFF.md`](ZMXY1/ZMXY_ANDROID_PORT_HANDOFF.md)
- [`zmxy2/README.md`](zmxy2/README.md)
- [`zmxy2/ZMXY2_ANDROID_PORT_HANDOFF.md`](zmxy2/ZMXY2_ANDROID_PORT_HANDOFF.md)
- [`zmxy2/resources/github/lhl1_dream-maker-jtw2-offline/SOURCE.json`](zmxy2/resources/github/lhl1_dream-maker-jtw2-offline/SOURCE.json)

## 许可证状态

本项目原创的移植代码、Android 封装代码、构建脚本和文档采用“强传染、非商业”的源代码可见许可：

- GNU Affero General Public License v3.0（AGPL-3.0）
- Commons Clause License Condition v1.0
- ZMXY2Android Additional Non-Commercial Terms 1.0

完整条款见 [`LICENSE`](LICENSE)，AGPL-3.0 全文见 [`LICENSES/AGPL-3.0.txt`](LICENSES/AGPL-3.0.txt)。

由于许可禁止商业使用，本项目属于 **source-available** 项目，不是 OSI 定义下的开源软件。任何商业使用都必须先取得相应权利人的单独书面授权。

## 第三方来源

Ruffle、FFDec、原游戏 SWF、GreenSock 代码及其他第三方内容的权利不因本项目许可证而改变。来源、文件和许可说明见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

特别注意：仓库中包含的《造梦西游 1》SWF、美术、音频、文字和其他游戏资源，其著作权仍归原权利人所有。本项目许可证不授予这些资源的复制、发行、改编或商业使用许可；如需公开分发或商用，应自行取得原权利人授权。
