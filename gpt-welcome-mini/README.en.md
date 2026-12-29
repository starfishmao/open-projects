# GPT Welcome Mini

[简体中文](README.md) · **English**

A minimalist launch animation for the ChatGPT desktop app on macOS. Open ChatGPT from its usual Dock icon. Six curves unfold in the center of the window and breathe gently while the app loads. When the interface is ready, a hexagonal opening expands to reveal your live window.

![Light and dark motion preview with placeholder content](Assets/preview.gif)

[Download 1.2.0 · Apple Silicon](https://github.com/starfishmao/open-projects/raw/refs/heads/main/gpt-welcome-mini/Downloads/GPT-Welcome-Mini-1.2.0-arm64.zip) · [Checksum](Downloads/SHA256SUMS) · [简体中文](README.md)

[Install](#install) · [Settings and preview](#settings-and-preview) · [Animation timing](#animation-timing) · [Troubleshooting](#troubleshooting) · [Build locally](#build-locally) · [Uninstall and upgrade](#uninstall-and-upgrade)

## Install

**Check compatibility first.** The download targets Apple silicon (arm64) running macOS 14 or later. Intel Macs are untested. GPT Welcome Mini checks both the application path, `/Applications/ChatGPT.app`, and the bundle ID, `com.openai.codex`. Run these commands in Terminal if you’re unsure. The expected results are `arm64` and `com.openai.codex`, respectively.

```sh
uname -m
plutil -extract CFBundleIdentifier raw -o - /Applications/ChatGPT.app/Contents/Info.plist
```

1. Download **GPT-Welcome-Mini-1.2.0-arm64.zip** above. To verify it, run `shasum -a 256 GPT-Welcome-Mini-1.2.0-arm64.zip` in the download directory and compare the entire hash with the [published checksum](Downloads/SHA256SUMS).
2. Extract the ZIP and keep the folder together. The installer looks for `GPT Welcome Mini.app` alongside the script. If you used Bloom, run its original uninstaller first. Disable any other splash helpers.
3. Double-click **Install.command**. It verifies the signature and bundle ID, copies the helper to `~/Applications/GPT Welcome Mini.app`, and registers a background job for your account. Close Terminal once you see “Installed.” If prompted, review the background item in System Settings.
4. Open ChatGPT, quit it with **⌘Q**, then reopen it from the Dock. Keep the window in front. If the mark unfolds in the center and opens onto your home screen, automatic playback is working.

> The download is ad hoc signed and has not been notarized by Apple. If macOS blocks it, review the code and [build locally](#build-locally). Leave system protections enabled.

## Settings and preview

Press **⌘Space**, search for **GPT Welcome Mini**, and open it. **Save & Preview** opens or activates ChatGPT and plays over its live window. The three lines in the GIF above stand in for the content of your window.

| Setting | Default | When to change it |
| --- | --- | --- |
| Play automatically on launch | On | Turn it off to pause automatic playback. Manual previews still work. |
| Breathe until the window is ready | On | Turn it off for a fixed 1.5-second animation with no log access. You may see the original splash on slow launches. |
| Breathing | Distinct | Try Strong if the effect is hard to see or Gentle for less motion. |
| Theme | Match macOS | Choose Light or Dark if ChatGPT has its own theme override. |

**Want to see the full breathing effect?** Enable breathing and preview the animation. A preview includes two complete cycles, about 5.5 seconds in total at the default setting. On a real launch, the window may be ready before the first cycle finishes.

| Intensity | Cycle | Approximate diameter | Minimum opacity |
| --- | ---: | --- | ---: |
| Gentle | 2.65 s | 44 → 42 → 44 pt | 70% |
| Distinct | 2.00 s | 44 → 37 → 44 pt | 48% |
| Strong | 1.85 s | 44 → 34 → 44 pt | 35% |

## Animation timing

Mini keeps the animation simple. Light mode uses black strokes on white. Dark mode uses white strokes on charcoal (`#181818`). While the app loads, only the size and opacity of the mark change.

1. **Unfold · 0–0.755 s** — Six curves rotate out from the center and settle at about 44 points, matching the native splash.
2. **Hold · from 0.755 s** — The mark stays in place until at least 0.92 seconds. If the app needs more time, the mark breathes until the exit begins. Click to skip the wait.
3. **Reveal · about 0.58 s** — The mark rotates another 150°. About 80 ms into the exit, the live window starts to show through the central hexagon. Stroke width grows with the square root of magnification, so a 16× zoom makes the strokes just 4× thicker.

### How readiness works

GPT Welcome Mini uses macOS application notifications to detect a new process and looks for a visible foreground window for up to 12 seconds. Once playback starts, adaptive mode matches the process ID and file creation time against the current launch’s main-process log in `~/Library/Logs/com.openai.codex`. Delays below start when the helper detects a primary-window event.

| Primary-window event | Delay before exit |
| --- | --- |
| Successful `desktop_startup_splash_v1` or `app_start` | No extra delay |
| Successful `desktop_startup_readiness_v1` | About 0.16 s |
| `app routes mounted` | About 1.2 s to allow the page to render |

The earliest exit wins, with the first 0.92 seconds always reserved for the opening. With no matching signal, the exit begins about 30 seconds into playback. GPT Welcome Mini cannot speed up ChatGPT or diagnose network, CPU, or memory bottlenecks.

**Privacy.** The helper positions an overlay using window coordinates and dimensions. It takes no screenshots, makes no changes to ChatGPT, and needs no API key. It reads logs only during adaptive startup and never saves or uploads their contents. Manual previews simulate the wait.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Preview works but clicking the Dock icon does nothing | Check “Play automatically on launch.” Closing a window can leave the process running. Quit with ⌘Q and reopen. Reactivating the same process won’t replay the animation. |
| Even the preview is missing | Verify the path and bundle ID. Bring the main ChatGPT window to the front and resize it to at least 430 × 340 points. Switching apps or hiding the window ends playback. |
| Every launch takes nearly 30 seconds | A client update may have changed the log format. Click to skip or disable breathing to use fixed timing. |
| The original splash still appears | Check that breathing is on. Startup events indicate progress but cannot guarantee that every part of the page has rendered. |
| The installer reports an existing app or job | Run the previous version’s uninstaller first. The installer stops to preserve existing files. |

To check the background job, run this read-only command in Terminal. Look for `state = running`. If the service is missing, check that installation completed and that macOS allows the background item.

```sh
launchctl print "gui/$(id -u)/io.github.starfishmao.gptwelcomemini"
```

When [reporting an issue](https://github.com/starfishmao/open-projects/issues), include the GPT Welcome Mini, macOS, and ChatGPT versions, whether manual preview works, and steps to reproduce after a full quit. Omit full logs and private conversations.

## Build locally

You’ll need Git and Xcode Command Line Tools. Run `xcode-select --install` if needed. The following commands test and build the app without registering a background job.

```sh
git clone --depth 1 https://github.com/starfishmao/open-projects.git
cd open-projects/gpt-welcome-mini
bash Scripts/test.sh
bash Scripts/build.sh
```

Tests cover both themes, all three intensities, fast and slow launches, and simulated log writes split across reads. The build script compiles Swift for the current architecture, generates the icon, then signs and verifies `build/GPT Welcome Mini.app`. To install, run `bash Install.command` from the same directory. The installer rebuilds from source and registers the helper.

Start with [Art.swift](Sources/Art.swift) for drawing and motion, [Readiness.swift](Sources/Readiness.swift) for timing and breathing parameters, or [Host.swift](Sources/Host.swift) for window tracking and settings.

## Uninstall and upgrade

Double-click **Uninstall.command** in the extracted folder, type `Y`, and press Return. The script stops the job and moves the helper and `~/Library/LaunchAgents/io.github.starfishmao.gptwelcomemini.plist` to the Trash. It keeps preferences and leaves ChatGPT and your chats untouched. To upgrade, uninstall the previous version first, then run the new installer.

## Attribution

GPT Welcome Mini is an independent community project with no affiliation with OpenAI, Apple or GPT Welcome. OpenAI’s brand animation inspired the design. The code uses the repository’s [MIT license](../LICENSE). ChatGPT, Codex and related marks belong to OpenAI. The code license grants no rights to those marks. Review the [OpenAI brand guidelines](https://openai.com/brand/) before redistribution.
