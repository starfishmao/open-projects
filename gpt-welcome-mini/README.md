# GPT Welcome Mini

**简体中文** · [English](README.en.md)

为 macOS 上的 ChatGPT 桌面客户端制作的极简开屏动画。用原来的 Dock 图标打开应用，六瓣曲线从窗口中心旋转展开。加载时，图标轻轻呼吸。主界面就绪后，六边形向外扩展，露出你正在使用的窗口。

![浅色与深色动画，底层内容为示意图](Assets/preview.gif)

[下载 1.2.0 · Apple Silicon](https://github.com/starfishmao/open-projects/raw/refs/heads/main/gpt-welcome-mini/Downloads/GPT-Welcome-Mini-1.2.0-arm64.zip) · [校验值](Downloads/SHA256SUMS) · [English](README.en.md)

[安装](#安装) · [设置与预览](#设置与预览) · [动画时序](#动画时序) · [常见问题](#常见问题) · [本地构建](#本地构建) · [卸载与升级](#卸载与升级)

## 安装

**先确认兼容性。** 当前下载包适用于 Apple 芯片 Mac（arm64），需要 macOS 14 或更新版本。Intel Mac 尚未验证。助手同时检查应用路径 `/Applications/ChatGPT.app` 和标识符 `com.openai.codex`。如果不确定，在终端运行以下命令。预期两行输出分别为 `arm64` 和 `com.openai.codex`。

```sh
uname -m
plutil -extract CFBundleIdentifier raw -o - /Applications/ChatGPT.app/Contents/Info.plist
```

1. 下载页首的 **GPT-Welcome-Mini-1.2.0-arm64.zip**。如需核对文件，在下载目录运行 `shasum -a 256 GPT-Welcome-Mini-1.2.0-arm64.zip`，与[发布的校验值](Downloads/SHA256SUMS)逐位比对。
2. 解压并保留整个文件夹。安装脚本需要同目录的 `GPT Welcome Mini.app`。如果装过旧版 Bloom，请先用旧版卸载工具移除它，并停用其他开屏助手。
3. 双击 **Install.command**。脚本会验证签名和应用标识，将助手复制到 `~/Applications/GPT Welcome Mini.app`，再注册当前用户的后台启动项。看到「安装完成」后即可关闭终端。若 macOS 提示审核后台项目，请在系统设置中确认。
4. 打开 ChatGPT，按 **⌘Q** 完全退出，然后从 Dock 重新打开并保持窗口在前台。看到图标在窗口中央展开、随后露出主页，就说明自动播放已生效。

> 下载包采用本地临时签名，未经 Apple 公证。若 macOS 阻止打开，建议先审阅源码，再按[本地构建](#本地构建)操作。无需关闭系统安全保护。

## 设置与预览

按 **⌘空格** 搜索并打开 **GPT Welcome Mini**。点击「保存并预览」会打开或激活 ChatGPT，在实际窗口上播放。上方 GIF 用三条横线代替窗口内容，实际使用时能看到原来的页面。

| 设置 | 默认值 | 何时调整 |
| --- | --- | --- |
| 自动播放开屏动画 | 开启 | 想暂时停用时关闭，仍可手动预览 |
| 等待主界面时播放呼吸动画 | 开启 | 关闭后全程约 1.5 秒，不读取启动日志，慢启动时可能看见客户端原有开屏 |
| 呼吸强度 | 明显 | 图标变化难以察觉时选「更强」，想减少动感时选「轻微」 |
| 外观 | 跟随 macOS | 如果 ChatGPT 单独设置了主题，请手动选择浅色或深色 |

**想看清呼吸效果？** 开启等待后再预览。预览固定展示两个完整周期，默认约 5.5 秒。正常启动时，助手收到就绪信号就会准备退场，因此可能看不到完整的一次呼吸。

| 强度 | 一个周期 | 图标直径约值 | 最低不透明度 |
| --- | ---: | --- | ---: |
| 轻微 | 2.65 秒 | 44 → 42 → 44 点 | 70% |
| 明显 | 2.00 秒 | 44 → 37 → 44 点 | 48% |
| 更强 | 1.85 秒 | 44 → 34 → 44 点 | 35% |

## 动画时序

Mini 指的是画面的克制。浅色用白底黑线，深色用深灰底（`#181818`）白线。等待时只有图标本身的大小和明暗发生变化。

1. **展开 · 0–0.755 秒**　六瓣曲线从中心旋转展开，停在约 44 点的原生开屏尺寸。
2. **停顿与等待 · 从 0.755 秒开始**　图标至少停留到第 0.92 秒。如果客户端还在加载，呼吸会持续到退场条件满足。等待期间单击即可跳过。
3. **退场 · 约 0.58 秒**　图标再旋转 150°，约 80 毫秒后中心六边形开始透出窗口。线宽按放大倍数的平方根增长，例如放大 16 倍时线宽只变为 4 倍。

### 如何判断主界面已就绪

助手通过 macOS 的应用通知识别新进程，最多用 12 秒寻找前台可见窗口。开始播放后，自适应模式会在本机的 `~/Library/Logs/com.openai.codex` 中，按进程号和文件创建时间匹配本次启动的主进程日志。以下时间从识别到主窗口事件时算起。

| 主窗口事件 | 距离开始退场 |
| --- | --- |
| `desktop_startup_splash_v1` 或 `app_start` 成功 | 无额外延迟 |
| `desktop_startup_readiness_v1` 成功 | 约 0.16 秒 |
| `app routes mounted` | 约 1.2 秒，给页面留出绘制时间 |

多个信号取最早的退场时间，仍保留开头的 0.92 秒。若一直没有匹配信号，播放约 30 秒后开始退场。助手无法缩短 ChatGPT 自身的加载时间，也无法据此判断网络、CPU 或内存是否是瓶颈。

**隐私。** 助手根据窗口位置和尺寸绘制覆盖层，不截屏、不改写 ChatGPT、不需要 API 密钥。日志仅在本次自适应启动期间读取，助手不保存或上传日志内容。手动预览使用模拟等待。

## 常见问题

| 现象 | 可以这样检查 |
| --- | --- |
| 预览正常，点击 Dock 却没动画 | 检查「自动播放开屏动画」。关闭窗口后应用可能仍在运行，请用 ⌘Q 退出再打开。同一进程重新激活不会重播。 |
| 连预览也没有 | 核对安装路径和标识符。将 ChatGPT 主窗口放大到至少 430 × 340 点，保持在前台再试。切到其他应用或隐藏窗口会中止播放。 |
| 每次都要等近 30 秒 | 客户端更新可能改变日志格式。单击跳过，或关闭等待改用固定时长。 |
| 动画结束后仍能看到原开屏 | 确认等待已开启。就绪事件只反映客户端启动进度，不能保证页面内容已全部显示。 |
| 安装提示已有应用或启动项 | 先运行原版本的卸载脚本。安装器会保留同名文件并停止安装。 |

如需检查后台项，在终端运行以下只读命令。找到 `state = running` 表示助手正在运行。若找不到服务，请检查安装是否完成，以及系统是否允许该后台项。

```sh
launchctl print "gui/$(id -u)/io.github.starfishmao.gptwelcomemini"
```

[反馈问题](https://github.com/starfishmao/open-projects/issues)时请注明 GPT Welcome Mini、macOS 和 ChatGPT 的版本、能否手动预览，以及完全退出后的复现步骤。请勿附上完整日志或私人对话。

## 本地构建

需要 Git 和 Xcode Command Line Tools。尚未安装时可运行 `xcode-select --install`。在终端中执行以下命令，仅测试和构建，不注册后台项。

```sh
git clone --depth 1 https://github.com/starfishmao/open-projects.git
cd open-projects/gpt-welcome-mini
bash Scripts/test.sh
bash Scripts/build.sh
```

测试覆盖深浅色、三档呼吸、快慢启动和模拟日志分段写入。构建脚本使用当前架构编译 Swift 源码、生成图标、签名并验证 `build/GPT Welcome Mini.app`。确认要安装时，在同一目录执行 `bash Install.command`，脚本会从源码重新构建并注册助手。

修改动画可从 [Art.swift](Sources/Art.swift) 开始。等待逻辑和呼吸参数见 [Readiness.swift](Sources/Readiness.swift)，窗口跟踪和设置界面见 [Host.swift](Sources/Host.swift)。

## 卸载与升级

双击下载包内的 **Uninstall.command**，输入 `Y` 并回车。脚本停止后台项，把助手和 `~/Library/LaunchAgents/io.github.starfishmao.gptwelcomemini.plist` 移到废纸篓。偏好设置会保留，ChatGPT 和聊天数据不受影响。升级时先卸载旧版，再运行新版安装脚本。

## 项目说明

GPT Welcome Mini 是独立开发的社区项目，与 OpenAI、Apple 或 GPT Welcome 项目没有隶属关系。设计灵感来自 OpenAI 的品牌动画。代码采用仓库的 [MIT 许可证](../LICENSE)。ChatGPT、Codex 及相关标志归 OpenAI 所有，代码许可证不授予品牌授权。再分发前请查阅 [OpenAI 品牌指引](https://openai.com/brand/)。
