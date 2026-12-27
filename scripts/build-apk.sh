#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later

# Assembles the iDroid APK (arm64-v8a) from this checkout.
#
#   1. ikernel  (kernel/)        - built by scripts/build.sh with the NDK, stripped;
#   2. fwprep    (tools/fwprep)  - built with Go (CGO, android/arm64);
#   3. the app   (app/)          - hidden-API stubs, then the panel, d8'd with --min-api 26;
#   4. JNI tools (app/jni, tools)- display.c video.c keygrab.c display-relay.c;
#   5. the guest parts           - expected under build/guest (see GUEST below);
#   6. NOTICES.txt               - Go modules, the GPU library, the Vulkan shim, Mesa.
#
# Nothing of Apple's is packed: the firmware downloads on the phone, straight from
# Apple's servers, and fwprep prepares its cache in parallel.
#
# GUEST: the Metal bundle, Mesa's Turnip and PanVK drivers and the iOS guest
# components (speaker driver, camera provider, AirPlay encoder, installer daemons,
# DNS, location, cellular, share provider, gamepad plug-in) need Xcode or the
# project's Linux guest toolchain; their build scripts land with the complete tree.
# Lay them out under build/guest like the APK lays them out (assets/gpu,
# assets/camera, assets/airplay, assets/audio, assets/gamepad, assets/daemons,
# assets/cellular, assets/share, lib/arm64-v8a/libvulkan_freedreno.so,
# lib/arm64-v8a/libvulkan_panfrost.so) and they are picked up as-is. Skip them and
# the build packs everything else - the panel boots to the setup screen.
#
# Output: dist/iDroid-iOS-remaster.apk and its .sha256.
set -e
cd "$(dirname "$0")/.."

SDK="${ANDROID_HOME:-$HOME/dev/env/android-sdk}"
NDK="${ANDROID_NDK:-$SDK/ndk/29.0.14206865}"
JAR="$SDK/platforms/android-37.0/android.jar"
BT="$SDK/build-tools/37.0.0"
NDKBIN=$(echo "$NDK"/toolchains/llvm/prebuilt/*/bin)
CC="$NDKBIN/aarch64-linux-android29-clang"
STRIP="$NDKBIN/llvm-strip"

BUILD=build/apk
rm -rf "$BUILD"
mkdir -p "$BUILD/classes" "$BUILD/hidden-classes" "$BUILD/dex" "$BUILD/gen" "$BUILD/lib/arm64-v8a" dist

# ---- ikernel (scripts/build.sh: cmake + ninja into build/android) -------------------------- #
./scripts/build.sh
"$STRIP" --strip-debug -o "$BUILD/lib/arm64-v8a/libikernel.so" build/android/ikernel

# ---- fwprep -------------------------------------------------------------------------------- #
if [ ! -x "$BUILD/fwprep" ]; then
  (cd tools/fwprep && env CGO_ENABLED=1 GOOS=android GOARCH=arm64 CC="$CC" \
    ./with-apfs.sh build -trimpath -ldflags="-s -w" -o "../../$BUILD/fwprep" .)
fi
cp "$BUILD/fwprep" "$BUILD/lib/arm64-v8a/libfwprep.so"

# ---- the app ------------------------------------------------------------------------------- #
VERSION_NAME="$(git describe --tags --match 'v[0-9]*' --dirty 2>/dev/null | sed 's/^v//')"
[ -n "$VERSION_NAME" ] || VERSION_NAME=0.0-unknown
VERSION_CODE="$(git rev-list --count HEAD 2>/dev/null)" || VERSION_CODE=1

"$BT/aapt2" compile --dir app/res -o "$BUILD/res.zip"
"$BT/aapt2" link --debug-mode -o "$BUILD/base.apk" -I "$JAR" --manifest app/AndroidManifest.xml \
  --java "$BUILD/gen" --min-sdk-version 26 --target-sdk-version 37 \
  --version-code "$VERSION_CODE" --version-name "$VERSION_NAME" "$BUILD/res.zip"

javac --release 8 -Xlint:-options -nowarn -cp "$JAR" -d "$BUILD/hidden-classes" \
  $(find app/hidden-api -name '*.java') 2>/dev/null
CP="$JAR:$BUILD/hidden-classes:$(ls app/libs/runtime/*.jar | tr '\n' ':')"
javac --release 8 -Xlint:-options -nowarn -cp "$CP" -d "$BUILD/classes" \
  $(find app/src "$BUILD/gen" -name '*.java') 2>/dev/null

find "$BUILD/classes" -name '*.class' > "$BUILD/dex-args.txt"
for rj in app/libs/runtime/*.jar; do [ -f "$rj" ] && printf '%s\n' "$rj" >> "$BUILD/dex-args.txt"; done
"$BT/d8" --lib "$JAR" --min-api 26 --output "$BUILD/dex" "@$BUILD/dex-args.txt"

# A hidden-API stub that leaked into the dex crashes the guest at boot: catch it here.
for dex in "$BUILD"/dex/classes*.dex; do
  if "$BT/dexdump" "$dex" 2>/dev/null | grep -qE "Class descriptor.*Landroid/(net/wifi/IWifiManager|bluetooth/IBluetoothManager|app/IActivityManager)"; then
    echo "compile-only hidden-api stub leaked into ${dex##*/}" >&2; exit 1
  fi
done
(cd "$BUILD/dex" && zip -q -j ../base.apk classes*.dex)

# ---- this machine's native libraries -------------------------------------------------------- #
"$CC" -O2 -Wall -Wextra -shared -fPIC -o "$BUILD/lib/arm64-v8a/libidroidpanel.so" \
  app/jni/display.c app/jni/video.c -landroid -lnativewindow -llog -ldl
"$CC" -O2 -Wall -Wextra -fPIE -pie -o "$BUILD/lib/arm64-v8a/libidroidrelay.so" tools/display-relay.c
"$CC" -O2 -Wall -Wextra -fPIE -pie -o "$BUILD/lib/arm64-v8a/libidroidkeygrab.so" app/jni/keygrab.c
(cd "$BUILD" && zip -q base.apk lib/arm64-v8a/libikernel.so lib/arm64-v8a/libfwprep.so \
  lib/arm64-v8a/libidroidpanel.so lib/arm64-v8a/libidroidrelay.so lib/arm64-v8a/libidroidkeygrab.so)

# ---- the guest parts (build/guest, see GUEST above) ------------------------------------------ #
if [ -d build/guest ]; then
  mkdir -p "$BUILD/assets"
  for d in gpu camera airplay audio gamepad daemons cellular share; do
    if [ -d "build/guest/assets/$d" ]; then
      mkdir -p "$BUILD/assets/$d"
      cp -R "build/guest/assets/$d/." "$BUILD/assets/$d/"
    fi
  done
  for so in build/guest/lib/arm64-v8a/*.so; do
    [ -f "$so" ] && "$STRIP" -o "$BUILD/lib/arm64-v8a/$(basename "$so")" "$so" \
      && (cd "$BUILD" && zip -q base.apk "lib/arm64-v8a/$(basename "$so")")
  done
  (cd "$BUILD" && [ -d assets ] && zip -q -r base.apk assets)
else
  echo "build/guest is missing: packing without the guest parts (see GUEST above)" >&2
fi

# ---- notices --------------------------------------------------------------------------------- #
{
  echo "== Go $(go env GOVERSION)"
  go_lic=""
  for cand in "$(go env GOROOT)/LICENSE" /usr/share/licenses/golang/LICENSE; do
    if [ -f "$cand" ]; then go_lic="$cand"; break; fi
  done
  if [ -n "$go_lic" ]; then cat "$go_lic"; else echo "(Go BSD-3-Clause license: https://go.dev/LICENSE)"; fi
  echo
  go version -m "$BUILD/fwprep" | awk '$1 == "dep" { print $2, $3 }' | while read -r mod ver; do
    dir="$(go env GOMODCACHE)/$(echo "$mod" | sed 's/[A-Z]/!&/g' | tr 'A-Z' 'a-z')@$ver"
    lic="$(ls "$dir"/LICENSE* "$dir"/LICENCE* "$dir"/COPYING* "$dir"/UNLICENSE* 2>/dev/null | head -1)"
    echo "== $mod $ver"
    if [ -n "$lic" ]; then cat "$lic"; else echo "(no license file: https://pkg.go.dev/$mod@$ver)"; fi
    echo
  done
} > "$BUILD/assets/NOTICES.txt"
[ -f docs/gpu/LICENSES.txt ] && {
  echo "== libreims_vgpu (the GPU library; jemalloc and its bindings)"
  cat docs/gpu/LICENSES.txt >> "$BUILD/assets/NOTICES.txt"
}
[ -f app/libs/LICENSES.txt ] && cat app/libs/LICENSES.txt >> "$BUILD/assets/NOTICES.txt"
cp LICENSE "$BUILD/assets/"
if revision=$(git describe --always --exclude='*' --abbrev=64 --dirty 2>/dev/null); then
  printf '%s\n' "$revision" > "$BUILD/assets/revision.txt"
fi
(cd "$BUILD" && zip -q base.apk assets/NOTICES.txt assets/LICENSE assets/revision.txt 2>/dev/null || true)

# ---- align and sign --------------------------------------------------------------------------- #
"$BT/zipalign" -f 4 "$BUILD/base.apk" "$BUILD/aligned.apk"
KS="$HOME/.config/idroid/debug.keystore"
mkdir -p "$(dirname "$KS")"
[ -f "$KS" ] || keytool -genkeypair -keystore "$KS" -storepass android -keypass android \
  -alias debug -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=iDroid debug" >/dev/null 2>&1
"$BT/apksigner" sign --ks "$KS" --ks-pass pass:android --key-pass pass:android \
  --out "dist/iDroid-iOS-remaster.apk" "$BUILD/aligned.apk"
sha256sum "dist/iDroid-iOS-remaster.apk" | cut -d' ' -f1 > "dist/iDroid-iOS-remaster.apk.sha256"
ls -l "dist/iDroid-iOS-remaster.apk"
echo "version $VERSION_NAME ($VERSION_CODE)"
