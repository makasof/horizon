# Publishing this fork

This repository is the iOS-only remaster of iDroid: one system, iOS 27.2.1 on iPhone 14,
with the iPadOS, macOS, watchOS, tvOS and HomeView entry points removed. The kernel, the
GPU host, the firmware preparation and the guest components stay, because iOS needs them.

The APK this repository publishes:

| | |
| --- | --- |
| Package | `dev.idroid.panel`, versionCode 1892, versionName `0.12.0-394-g4aaea078` |
| SDK | minSdk 26, targetSdk 37, `arm64-v8a` only |
| Signature | the debug key (`CN=iDroid debug`), APK signature schemes v2 and v3 |
| Size | 32,052,276 bytes |
| SHA-256 | `997edf1558948a92f4409ceead855b88453e29f9d21b5d1d85486358e00db0e1` |

What it carries: `libikernel.so` (the XNU stand-in), `libfwprep.so` (firmware preparation),
the GPU host with reims-vgpu and the Turnip and PanVK drivers (`libgpuhost.so`,
`libreims_vgpu*.so`, `libvulkan_freedreno.so`, `libvulkan_panfrost.so`), and the guest
components (`assets/audio/iDroidAudio.driver`, the camera, the installer, DNS, the sensors,
the gamepad, cellular, and the AirPlay and AirDrop helpers).

Two things to know before you hand this build to anyone:

- It is **signed with the debug key**, so it does not install over the official app, whose
  signing key is private: uninstall that first, or sign this build with a key of your own.
- **It has not been measured on a device.** This build has no frame-rate, input-latency or
  stability number behind it; do not quote any.

Before publishing a changed version publicly, give it a name, an icon and a package name of
its own ([TRADEMARKS.md](TRADEMARKS.md)): the GPL lets you change the code, and its section
7(e) term keeps the project's name and picture out of a changed build.

## Publishing it

`scripts/publish-github.sh` pushes this branch to `main` of `makasof/horizon` and uploads the
APK as a release. Run it in a clone with push access, with the GitHub CLI (`gh`) or a
`GH_TOKEN` for the release upload:

```sh
scripts/publish-github.sh ../download/iDroid-iOS-remaster.apk v1.0.0
PUBLISH_DRY_RUN=1 scripts/publish-github.sh ../download/iDroid-iOS-remaster.apk v1.0.0
```

With no APK argument it looks in `download/` and `app/build/outputs/apk/`. The push is a
`--force` push of the current branch to `main`: it replaces that branch, so run it on the
branch you mean to publish.

The script writes the APK's SHA-256 next to it (`<apk>.sha256`) and puts the checksum in the
release notes.

## Completing the upload

The sandbox that built the APK cannot authenticate a git push or a release upload to GitHub:
it holds no token and no key. What it put here through the GitHub connection is the front
page: this file, the README, the license, the build entry points and the publishing script.
The complete tree — the kernel, the app, the GPU host, the guest components and the tests —
and the APK as a release land once a credential is available, in either of two ways:

- **A GitHub token given to the assistant** (fine-grained, read/write contents on this
  repository, and releases): it then pushes the branch and uploads the release from the
  sandbox itself.
- **By hand, from the `horizon-source.bundle` file**: the bundle carries the fork's nine
  commits on top of tiann/idroid's history, with the test blobs gone.

  ```sh
  git clone horizon-source.bundle horizon
  cd horizon
  git push https://github.com/makasof/horizon.git ios-only-remaster:main
  scripts/publish-github.sh <apk> v1.0.0
  ```

Once the complete tree has landed, drop the "partial upload" note from the README and this
section.
