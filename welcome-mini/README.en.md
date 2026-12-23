# Welcome Mini

[简体中文](README.md) · **English**

A minimalist launch animation for the ChatGPT desktop app on macOS. Open ChatGPT from its usual Dock icon. Six curves unfold in the center of the window and breathe gently while the app loads. When the interface is ready, a hexagonal opening expands to reveal your live window.

![Light and dark motion preview with placeholder content](Assets/preview.gif)

[Download 1.2.0 · Apple Silicon](https://github.com/starfishmao/open-projects/raw/refs/heads/main/welcome-mini/Downloads/Welcome-Mini-1.2.0-arm64.zip) · [Checksum](Downloads/SHA256SUMS) · [简体中文](README.md)

## Install

Requires macOS 14 or later. The supported client is `/Applications/ChatGPT.app` with bundle ID `com.openai.codex`. The three lines in the preview stand in for content. The installed helper reveals the actual window.

1. Extract the archive and keep the folder together. Disable other splash tools first. If you use the earlier Bloom helper, uninstall it before proceeding.
2. Double-click `Install.command`. It copies the helper to `~/Applications` and registers a per-user login item in `~/Library/LaunchAgents`. If prompted, review the login item in System Settings.
3. Quit ChatGPT completely with ⌘Q and open it as usual. Switching apps or activating an existing window does not replay the animation.

The download is ad hoc signed and has not been notarized by Apple. If macOS blocks it, review the source and build locally using the steps below. Keep system security protections enabled.

## Settings and preview

Open **Welcome Mini** in Spotlight. Match macOS or select Light or Dark. Choose Gentle, Distinct or Strong breathing. The default cycle takes two seconds, shrinking from about 44 to 37 points and returning to full size. Choose **Save & Preview** to see two cycles.

Click to skip while waiting. Turn off **Breathe until the window is ready** to play a fixed 1.5-second animation. If ChatGPT has a separate theme override, match it manually in the helper.

## Implementation and privacy

- Swift, AppKit and Core Graphics draw the animation in real time. Stroke width grows with the square root of the zoom factor. The helper leaves the official app unchanged and requires no API key.
- The helper uses macOS launch notifications and window geometry. With adaptive waiting enabled, it reads the startup log in `~/Library/Logs/com.openai.codex` matching the current process and launch time, only during startup. It looks for splash completion or interface readiness signals. It does not retain or upload log contents or capture the screen.
- Client updates can change log formats. If no signal is detected, the helper starts exiting after about 30 seconds. It does not speed up ChatGPT. Click to skip if a login prompt or unexpected delay occurs.
- Tests cover both appearances, three breathing intensities and simulated log writes. The download was built on Apple Silicon. Intel hardware is untested.

## Build from source

Install Xcode Command Line Tools, then run the following commands in Terminal. To build without installing, run `bash Scripts/build.sh` from the project directory.

```sh
git clone --depth 1 https://github.com/starfishmao/open-projects.git
cd open-projects/welcome-mini
bash Scripts/test.sh
bash Install.command
```

## Uninstall

Run `Uninstall.command` from the archive or source directory and enter Y. The script unregisters the login item and moves the helper and launch configuration to Trash. Preferences are retained. ChatGPT and your conversations are untouched.

## Attribution

Welcome Mini is an independent community project with no affiliation with OpenAI, Apple or GPT Welcome. OpenAI’s brand animation inspired the design. The code uses the repository’s [MIT license](../LICENSE). ChatGPT, Codex and related marks belong to OpenAI. The code license grants no rights to those marks. Review the [OpenAI brand guidelines](https://openai.com/brand/) before redistribution.
