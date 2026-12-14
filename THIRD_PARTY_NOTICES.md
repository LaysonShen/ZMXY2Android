# 第三方组件与素材来源

本文件记录 ZMXY2Android 仓库中使用的第三方组件、工具和游戏素材来源。除非明确注明，本项目在根目录 [`LICENSE`](LICENSE) 中提供的许可只适用于本项目作者原创的移植代码、脚本、文档和补丁，不适用于下列第三方内容。

## 1. Ruffle

- 名称：Ruffle Flash Player Emulator
- 使用版本：0.8.0 Web 版（仓库内 `ZMXY1/apk/assets/ruffle/`）
- 上游仓库：<https://github.com/ruffle-rs/ruffle>
- 官方站点：<https://ruffle.rs/>
- 上游许可：MIT License 或 Apache License 2.0，二选一
- 仓库内相关文件：
  - `ZMXY1/apk/assets/ruffle/ruffle.js`
  - `ZMXY1/apk/assets/ruffle/ruffle_web_bg.QDRSAAAZ.wasm`
  - `ZMXY1/apk/assets/ruffle/ruffle_web-wasm_mvp_bg.UMWKJ7EM.wasm`
- 许可副本：`LICENSES/RUFFLE-LICENSE.md`

Ruffle 通过 WebView 提供 SWF 运行时。本项目对 Ruffle 的使用不改变 Ruffle 自身的 MIT/Apache-2.0 授权；Ruffle 内含的其他第三方依赖以 Ruffle 上游发布的许可和声明为准。

## 2. FFDec / JPEXS Free Flash Decompiler

- 名称：JPEXS Free Flash Decompiler（FFDec）
- 用途：反编译、检查、替换 AS3 类和方法体、回编译 SWF
- 上游仓库：<https://github.com/jindrapetrik/jpexs-decompiler>
- 上游许可：GNU General Public License v3.0（GPL-3.0）
- 仓库内相关文件：`ZMXY1/ffdec/` 及 `ZMXY1/build/tools/` 中调用 FFDec API 的工具
- 许可副本：`LICENSES/FFDEC-GPL-3.0.txt`

FFDec 是开发与构建工具。其 JAR、库文件和源代码适用 FFDec 自身及其中各依赖库的许可证。若重新分发 FFDec 二进制，应同时遵守 GPL-3.0 的源代码提供义务；本项目根许可证不会把 FFDec 重新授权为非商业许可。

## 3. 《造梦西游 1》游戏与素材

- 游戏名称：《造梦西游 1》（七魔王篇 V1.6）
- 原始发行平台：4399 小游戏，<https://www.4399.com/>
- 仓库内相关文件：`ZMXY1/apk/assets/game/` 下的 SWF，以及反编译、补丁和构建过程中产生的游戏代码、文字、图像、音频和其他衍生内容
- 主要文件：
  - `main.swf`
  - `Role.swf`
  - `Monster_v1.swf`
  - `Monster2_v4.swf`
  - `Monster3_v3.swf`
  - `OtherMat_v5.swf`
  - `backpack_v2.swf`
  - `Music.swf`

这些游戏文件、角色、美术、音乐、音效、文字、商标和其他内容的著作权及邻接权归原开发者和权利人所有。本仓库不声称拥有这些内容，也不通过本项目许可证授予复制、发行、改编、公开传播或商业使用许可。仓库中的离线封装、兼容性补丁和移植代码仅用于技术研究；公开分发或商业使用前，应由使用者自行取得原权利人的许可。

## 4. GreenSock / TweenLite / TweenMax

- 名称：GreenSock AS3 Tweening Platform
- 上游站点：<https://greensock.com/>
- 仓库内相关位置：反编译源码中的 `com/greensock/`，例如：
  - `ZMXY1/build/final_main_scripts/scripts/com/greensock/`
  - `ZMXY1/build/current_backpack_scripts/scripts/com/greensock/`
  - `ZMXY1/export_main/scripts/com/greensock/`
  - `ZMXY1/pt2/scripts/com/greensock/`

这些文件来自原 SWF 的反编译结果，并非本项目原创。其授权按 GreenSock 对应版本的许可和原游戏权利人的授权处理；本项目不重新授权这些代码。

## 5. Adobe Flash Player playerglobal.swc

- 文件：`ZMXY1/flashlib/playerglobal.swc`
- 用途：AS3 编译时提供 Flash Player API 定义
- 权利说明：Adobe Flash Player SDK/playerglobal 内容适用 Adobe 的原始许可，本项目不重新授权该文件。

## 6. 其他第三方 JAR 与工具

`ZMXY1/ffdec/lib/` 中包含 FFDec 分发所带的第三方 JAR。Android 构建脚本还会调用 Android SDK 的 `aapt2`、`d8`、`zipalign`、`apksigner` 和 JDK 工具；这些工具不因本项目许可证而改变授权。具体版本和许可应以其上游分发文件为准。

## 7. 权利处理

本项目对第三方来源的标注用于保留归属和技术溯源，不代表已取得额外授权。如果某个文件的权利人认为仓库中的使用不合适，应首先移除或替换该文件，不应把本项目的非商业许可视为对第三方素材的再授权。
