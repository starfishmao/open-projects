# Welcome Mini

**简体中文** · [English](README.en.md)

为 macOS 上的 ChatGPT 桌面客户端制作的极简开屏动画。用原来的 Dock 图标打开应用，六瓣曲线从窗口中心旋转展开。加载时，图标轻轻呼吸。主界面就绪后，六边形向外扩展，露出你正在使用的窗口。

![浅色与深色动画，底层内容为示意图](Assets/preview.gif)

[下载 1.2.0 · Apple Silicon](https://github.com/starfishmao/open-projects/raw/refs/heads/main/welcome-mini/Downloads/Welcome-Mini-1.2.0-arm64.zip) · [校验值](Downloads/SHA256SUMS) · [English](README.en.md)

## 安装

需要 macOS 14 或更新版本。当前适配安装在 `/Applications/ChatGPT.app`、标识为 `com.openai.codex` 的客户端。预览图中的三条横线代表底层内容，实际运行时会直接显示原窗口。

1. 解压下载包，保留整个文件夹。先停用其他开屏工具，旧版 Bloom 用户请先移除旧助手。
2. 双击 `Install.command`。脚本会将助手复制到 `~/Applications`，并在当前账户的 `~/Library/LaunchAgents` 下注册登录项。若系统提示，请在系统设置中确认是否允许该登录项。
3. 用 ⌘Q 完全退出 ChatGPT，然后照常打开。仅切换应用或重新激活已有窗口不会重复播放。

下载包采用本地临时签名，未经 Apple 公证。若 macOS 拦截下载包，建议检查源码后按下方步骤本地构建。请保留系统安全保护。

## 调整与预览

在聚焦搜索中打开 **Welcome Mini**。选择跟随 macOS、浅色或深色。呼吸强度有轻微、明显和更强三档。默认每两秒呼吸一次，图标从约 44 点缩至 37 点再恢复。点击「保存并预览」可看两个周期。

等待期间单击可跳过。关闭「等待主界面时播放呼吸动画」后，按固定 1.5 秒播放。若客户端单独指定了外观，请在助手里选择相同的模式。

## 实现与隐私

- Swift、AppKit 和 Core Graphics 实时绘制。放大阶段，线宽按缩放倍数的平方根增长。助手不改写官方应用，也不需要 API Key。
- 通过系统启动通知和窗口几何信息定位目标。启用自适应等待时，助手只在启动期间读取 `~/Library/Logs/com.openai.codex` 下与当前进程和启动时间匹配的本地日志，查找开屏结束或界面就绪标记。助手不保存或上传日志内容，不截屏。
- 日志格式可能随客户端更新而变化。若未识别到就绪标记，约 30 秒后自动退场。助手不加速客户端本身。若出现登录提示或异常等待，可单击跳过。
- 已测试深浅色渲染、三档呼吸和模拟日志写入。发行包在 Apple Silicon 上构建，未验证 Intel 设备。

## 从源码构建

安装 Xcode Command Line Tools 后在终端运行以下命令。仅构建可单独运行 `bash Scripts/build.sh`。

```sh
git clone --depth 1 https://github.com/starfishmao/open-projects.git
cd open-projects/welcome-mini
bash Scripts/test.sh
bash Install.command
```

## 卸载

运行下载包或源码中的 `Uninstall.command`，输入 Y 确认。脚本卸载当前用户的登录项，将助手和启动配置移至废纸篓，保留偏好设置。ChatGPT 及聊天数据不受影响。

## 项目说明

Welcome Mini 是独立开发的社区项目，与 OpenAI、Apple 或 GPT Welcome 项目没有隶属关系。设计灵感来自 OpenAI 的品牌动画。代码采用仓库的 [MIT 许可证](../LICENSE)。ChatGPT、Codex 及相关标志归 OpenAI 所有，代码许可证不授予品牌授权。再分发前请查阅 [OpenAI 品牌指引](https://openai.com/brand/)。
