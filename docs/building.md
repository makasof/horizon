# Building iDroid

How to build the panel app and `ikernel` from source, install the APK on a device,
and what the guest parts need. For what the pieces *are*, see
[docs/architecture.md](architecture.md); for what breaks, see
[KNOWN-ISSUES.md](../KNOWN-ISSUES.md).

> This GitHub copy is a partial upload: it carries the front page and the build
> entry points. The complete tree lands with the steps in
> [PUBLISHING.md](../PUBLISHING.md).

## What you need

A Linux host. The app, `ikernel`, `fwprep` and the GPU host all build on Linux;
only the guest-side components (below) want Xcode or the project's guest
toolchain. Have on hand:

| Tool | Used for | Notes |
| --- | --- | --- |
| JDK 17+ | `javac`, `keytool` | |
| Android SDK | headers, `aapt2`, `d8`, `zipalign`, `apksigner` | platform `android-37.0`, build-tools `37.0.0` |
| Android NDK | `ikernel`, the JNI tools | r29 (`29.0.14206865`) |
| CMake + Ninja | `ikernel` | |
| Go (with CGO) | `fwprep` (`tools/fwprep`) | cross build to `android/arm64` |
| Rust | the GPU host (see [docs/gpu](gpu/README.md)) | only if you rebuild the host |
| ~10 GB disk | build intermediates | |

Point the tools at the SDK with `ANDROID_HOME` and `ANDROID_NDK`
(`scripts/build.sh` falls back to `~/dev/env/android-sdk`).

## Build ikernel

    ./scripts/build.sh

Configures `kernel/` with CMake (Ninja, `RelWithDebInfo`, the NDK toolchain,
`arm64-v8a`, API 33 headers) and builds `build/android/ikernel`.

## Build the gamepad plug-in

    ./scripts/build-gamepad.sh

Builds `assets/gamepad/GamepadOutput.plugin` into `build/guest/assets/gamepad/`
so the next step packs it. Needs the guest-side sources, which land with the
complete tree.

## Build the APK

    ./scripts/build-apk.sh

One script for the whole package: `ikernel` (stripped with `--strip-debug`),
`fwprep` packed as `libfwprep.so`, the app's hidden-API stubs and panel classes
through `javac` + `d8` (`--min-api 26`), the JNI tools (`app/jni/display.c`,
`video.c`, `keygrab.c`, `tools/display-relay.c`), then resources, `zipalign` and
`apksigner`. Output: `dist/iDroid-iOS-remaster.apk` and its `.sha256`.

Versioning falls out of git: the version name is `git describe` with the leading
`v` stripped (`0.12.0-394-g4aaea078` for the shipped build), the version code is
the commit count (`1892`). A build from a dirty tree gets `-dirty` appended -
commit first.

The first build generates a debug keystore at
`~/.config/idroid/debug.keystore` (`CN=iDroid debug`, store and key password
`android`). Replace it with your own before shipping anything to other people.

### The guest parts

The APK's guest components - the Metal bundle, Mesa's Turnip and PanVK drivers,
the speaker driver, camera provider, AirPlay encoder, installer daemons, DNS,
location, cellular, share provider and the gamepad plug-in - are built by the
project's guest toolchain (their scripts land with the complete tree). Lay them
under `build/guest/` in the same layout the APK carries (`assets/gpu`,
`assets/camera`, `assets/airplay`, `assets/audio`, `assets/gamepad`,
`assets/daemons`, `assets/cellular`, `assets/share`,
`lib/arm64-v8a/libvulkan_freedreno.so`,
`lib/arm64-v8a/libvulkan_panfrost.so`) and `scripts/build-apk.sh` packs them
as-is. Without them the build still succeeds and packs everything else; the
panel boots to the setup screen and says what is missing.

## Firmware

Nothing of Apple's ships in the APK. On first setup the app downloads the iOS
firmware directly from Apple's servers onto your device - you do not fetch it on
a computer or side-load it. `fwprep` (packed as `libfwprep.so`) prepares the
firmware cache on the device in parallel; the first boot then spends a few
minutes at the Apple logo, like setting up a new iPhone.

## Install and run

The device needs Android 8.0 or newer (`minSdkVersion` 26), `arm64-v8a`, and
enough free storage for the firmware - the app checks and says so in Setup
(see the storage table in the [README](../README.md)).

    adb install dist/iDroid-iOS-remaster.apk

The APK is debug-signed. If a differently-signed build is already installed,
uninstall it first (`adb uninstall dev.idroid.panel`); Android refuses to
update across signatures. Shizuku is optional but recommended - the app uses it
for the privileged helpers when it is running, and falls back to its own
mechanisms otherwise.

## Troubleshooting a build

- `aapt2` cannot find `android-37.0`: your SDK lacks that platform - install it
  or point `ANDROID_HOME` at the right SDK.
- `d8` complains about hidden-API stubs leaking: `scripts/build-apk.sh` checks
  for exactly that and fails the build; build the stubs first (`app/hidden-api`
  is compiled before `app/src`).
- The GPU host or drivers fail to build: read
  [docs/gpu/README.md](gpu/README.md) - the pinned sources and their licenses
  are documented there.
- Runtime problems are not build problems: [KNOWN-ISSUES.md](../KNOWN-ISSUES.md)
  tracks them by device and driver.
