# Build iDroid

วิธี build แอป panel กับ `ikernel` จากซอร์ส วิธี install APK ลงเครื่อง และว่า guest
part ต้องมีอะไร ส่วนพวกนี้*คืออะไร* ดู [docs/architecture.md](architecture.md)
ส่วนอะไรพังตอนรัน ดู [KNOWN-ISSUES.md](../KNOWN-ISSUES.md)

> GitHub อันนี้ยังเป็นการอัปโหลดยังไม่ครบ: มีหน้าแรกกับจุดเริ่ม build เท่านั้น
> ตัวเต็มจะลงตามขั้นตอนใน [PUBLISHING.md](../PUBLISHING.md)

## ต้องมีอะไรบ้าง

host ต้องเป็น Linux แอป, `ikernel`, `fwprep` กับ GPU host build บน Linux ได้หมด
มีแค่ guest-side component (ด้านล่าง) ที่ต้องใช้ Xcode หรือ guest toolchain ของ
โปรเจก เตรียมของพวกนี้ให้พร้อม:

| เครื่องมือ | ใช้ทำอะไร | โน้ต |
| --- | --- | --- |
| JDK 17+ | `javac`, `keytool` | |
| Android SDK | header, `aapt2`, `d8`, `zipalign`, `apksigner` | platform `android-37.0`, build-tools `37.0.0` |
| Android NDK | `ikernel`, เครื่องมือ JNI | r29 (`29.0.14206865`) |
| CMake + Ninja | `ikernel` | |
| Go (เปิด CGO) | `fwprep` (`tools/fwprep`) | cross build ไป `android/arm64` |
| Rust | GPU host (ดู [docs/gpu](gpu/README.md)) | ใช้เมื่อจะ rebuild host เองเท่านั้น |
| ดิสก์ ~10 GB | ไฟล์กลางทางของ build | |

ชี้ทาง SDK ให้เครื่องมือด้วย `ANDROID_HOME` กับ `ANDROID_NDK`
(`scripts/build.sh` มี fallback ไป `~/dev/env/android-sdk`)

## Build ikernel

    ./scripts/build.sh

ตั้งค่า `kernel/` ด้วย CMake (Ninja, `RelWithDebInfo`, toolchain ของ NDK,
`arm64-v8a`, header API 33) แล้ว build ออกมาเป็น `build/android/ikernel`

## Build plug-in gamepad

    ./scripts/build-gamepad.sh

build `assets/gamepad/GamepadOutput.plugin` ลง `build/guest/assets/gamepad/`
เพื่อให้ขั้นถัดไปแพ็กมันไปด้วย ต้องมีซอร์สฝั่ง guest ซึ่งจะมาพร้อมตัวเต็ม

## Build APK

    ./scripts/build-apk.sh

สคริปต์เดียวจบทั้ง package: `ikernel` (strip ด้วย `--strip-debug`), `fwprep`
แพ็กเป็น `libfwprep.so`, hidden-API stub กับ class ของ panel ผ่าน `javac` + `d8`
(`--min-api 26`), เครื่องมือ JNI (`app/jni/display.c`, `video.c`, `keygrab.c`,
`tools/display-relay.c`) ต่อด้วย resources, `zipalign` และ `apksigner`
ผลลัพธ์: `dist/iDroid-iOS-remaster.apk` กับไฟล์ `.sha256` คู่กัน

เวอร์ชันมาจาก git เฉย ๆ: version name คือ `git describe` ตัด `v` ข้างหน้าทิ้ง
(`0.12.0-394-g4aaea078` สำหรับ build ที่แจก) version code คือจำนวน commit (`1892`)
build จาก tree ที่ยังมีอะไรไม่ commit จะติด `-dirty` ต่อท้าย - commit ให้เรียบร้อย
ก่อนแล้วค่อย build

build แรกจะสร้าง debug keystore ที่ `~/.config/idroid/debug.keystore`
(`CN=iDroid debug`, password ของ store กับ key คือ `android`) ก่อนเอาไปแจกคนอื่น
เปลี่ยนเป็น keystore ของคุณเองก่อน

### Guest part

guest component ของ APK - Metal bundle, driver Turnip กับ PanVK ของ Mesa,
speaker driver, camera provider, AirPlay encoder, installer daemon, DNS, location,
cellular, share provider กับ plug-in gamepad - build ด้วย guest toolchain ของ
โปรเจก (สคริปต์พวกนั้นจะมาพร้อมตัวเต็ม) วางไว้ใต้ `build/guest/` ตาม layout เดียว
กับที่ APK แถมมา (`assets/gpu`, `assets/camera`, `assets/airplay`, `assets/audio`,
`assets/gamepad`, `assets/daemons`, `assets/cellular`, `assets/share`,
`lib/arm64-v8a/libvulkan_freedreno.so`,
`lib/arm64-v8a/libvulkan_panfrost.so`) แล้ว `scripts/build-apk.sh` แพ็กตามที่เห็น
ถ้าไม่มี build ยังสำเร็จ แพ็กของอื่นให้หมด แอปจะ boot ไปหยุดที่หน้า setup แล้วบอก
เองว่าขาดอะไร

## Firmware

ใน APK ไม่มีของ Apple เลย ตอนตั้งค่าครั้งแรกแอปโหลด firmware iOS จากเซิร์ฟเวอร์
Apple ลงเครื่องของคุณตรง ๆ - ไม่ต้องไปโหลดผ่านคอมหรือ side-load เอง `fwprep`
(แพ็กเป็น `libfwprep.so`) เตรียม firmware cache บนเครื่องแบบขนาน boot แรกจะใช้
เวลาอยู่หน้าโลโก้ Apple หลายนาที เหมือนเปิด iPhone ใหม่

## Install และรัน

เครื่องต้องมี Android 8.0 ขึ้นไป (`minSdkVersion` 26), `arm64-v8a` และพื้นที่ว่าง
พอสำหรับ firmware - แอปเช็กให้และบอกใน Setup (ตารางพื้นที่อยู่ใน
[README](../README.md))

    adb install dist/iDroid-iOS-remaster.apk

APK นี้เซ็นด้วย debug key ถ้ามี build ที่เซ็นด้วย key อื่น install อยู่แล้วต้อง
uninstall ออกก่อน (`adb uninstall dev.idroid.panel`) Android ข้ามลายเซ็นให้อัปเดต
ไม่ได้ Shizuku เป็นของเสริมที่แนะนำ - แอปใช้มันยิงตัวช่วยที่ต้องใช้สิทธิ์ตอนที่มัน
รันอยู่ ถ้าไม่มีก็กลับไปใช้กลไกของตัวเอง

## ติดปัญหาตอน build

- `aapt2` หา `android-37.0` ไม่เจอ: SDK คุณไม่มี platform นั้น - install เพิ่ม หรือ
  ชี้ `ANDROID_HOME` ไป SDK ที่ถูก
- `d8` บ่นว่า hidden-API stub รั่ว: `scripts/build-apk.sh` เช็คจุดนี้พอดีและ
  ตัด build ทิ้ง; build stub ก่อน (`app/hidden-api` compile ก่อน `app/src`)
- GPU host หรือ driver build ไม่ผ่าน: อ่าน [docs/gpu/README.md](gpu/README.md) -
  ซอร์สที่ pin ไว้กับ license ของมันเขียนไว้ที่นั่น
- ปัญหาตอนรันไม่ใช่ปัญหาตอน build: [KNOWN-ISSUES.md](../KNOWN-ISSUES.md) เก็บไว้
  ตามเครื่องกับ driver
