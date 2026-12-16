---
name: add-device-preview
description: Add Device Preview (device frames, orientation, locales, dark mode, text scale, a screenshot button that saves to Download/<app>/screenshots) for checking layouts while developing, with `make integrate name=device-preview`, then run it with `make preview`. Use when asked for device preview, testing layouts on many screen sizes, or taking store screenshots from the app.
argument-hint: ""
---

# Device Preview

A development tool: the app runs inside a frame of any phone or tablet,
with a panel to switch the device, orientation, language, dark mode and
text size, and to save screenshots. It never reaches users: release builds
ignore it.

## What the installer adds

`make integrate name=device-preview`

| Piece | Where | Role |
|---|---|---|
| `DevicePreviewApp` | `lib/app/device_preview/` | wraps `App`; passes the simulated language and platform through `App(languageOverride:, themeOverride:)` |
| `DevicePreviewScreenshotTool` | `lib/app/device_preview/` | the "Screenshots" section of the panel |
| `ScreenshotStorage` | `lib/app/device_preview/` | saves PNGs to `Download/<app>/screenshots` (Android), Documents (iOS), Downloads (desktop) |
| `bootstrap.dart` | `lib/app/` | runs `DevicePreviewApp` when `DevicePreviewApp.enabled` |
| `Env.devicePreview` | `lib/core/config/env.dart` | `DEVICE_PREVIEW`, set by `make preview` |
| `make preview`, VS Code "dev (device preview)" | `Makefile`, `.vscode/launch.json` | how to run it |
| Storage permissions | `android/app/src/{debug,profile}/AndroidManifest.xml` | debug and profile builds only |
| Test | `test/app/device_preview/` | the panel tool renders in light and dark panels |

Packages: `device_preview`, `path_provider`, `permission_handler`.

## Use it

1. `make preview` (or the launch configuration), on an emulator, a device
   or desktop.
2. Open the panel, pick devices, switch Arabic/English and dark mode, and
   push the text size to its maximum: layouts must hold.
3. "Take Screenshot" saves the simulated screen as a PNG.

## How screenshots are saved (Android)

The file is written right away: Android 11+ lets an app add its own files
to Download without a permission. If Android refuses (Android 10 and
older), it asks for storage access and writes again; if that is still not
enough, it asks for "All files access". The permissions sit in the debug
and profile manifests, so a release build never asks.

## Rules

- Never import `device_preview` outside `lib/app/device_preview/`.
- The panel's text is English on purpose: a developer tool, next to
  Device Preview's own English panel. Everything the user sees stays in
  `context.l10n`.
- To remove it: delete `lib/app/device_preview/` and its test, restore
  `runApp(const App())` in `bootstrap.dart`, remove `Env.devicePreview`,
  the `preview` target, the launch configuration, the manifest additions
  and the three packages.
