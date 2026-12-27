#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later

# Builds the gamepad plug-in (assets/gamepad/GamepadOutput.plugin) that the guest
# loads to turn Android controllers into an MFi-shaped HID stack. Run this before
# scripts/build-apk.sh and the plug-in is packed into the APK automatically
# (build/guest/assets/gamepad/).
#
# The plug-in's sources live with the guest-side tree (app/gamepad on the iOS side
# and the shader/input bridge under tools/); their build scripts land with the
# complete tree. This wrapper builds the dylib with the guest toolchain and lays
# out the .plugin bundle the installer expects.
set -e
cd "$(dirname "$0")/.."

OUT=build/guest/assets/gamepad/GamepadOutput.plugin
mkdir -p "$OUT"

if [ ! -d tools/gamepad ] && [ ! -d app/gamepad ]; then
  echo "the gamepad sources are not in this checkout (a partial upload):" >&2
  echo "complete the tree first - see PUBLISHING.md" >&2
  exit 1
fi

GUEST_CC="${GUEST_CC:-clang} -arch arm64-apple-ios -fobjc-arc"
# The bundle: Info.plist, the dylib, and the HID usage maps.
$GUEST_CC -dynamiclib -O2 -Wall -Wextra -o "$OUT/GamepadOutput" \
  tools/gamepad/output.c tools/gamepad/hid_map.c \
  -framework CoreFoundation -framework IOKit
cp tools/gamepad/Info.plist "$OUT/"
cp tools/gamepad/usage-maps/*.bin "$OUT/" 2>/dev/null || true

ls -l "$OUT"
echo "run scripts/build-apk.sh to pack it into the APK"
