<p align="center">
  <img src="assets/idroid-logo.svg" alt="iDroid" width="96" height="96">
</p>

<h1 align="center">iDroid</h1>

<p align="center">
  เอา iOS ตัวเต็มมารันบน Android ในแอปธรรมดาแอปเดียว<br>
  ไม่ต้อง flash ไม่ต้อง root ไม่ใช่ CPU emulation
</p>

<p align="center">
  <a href="https://idroid.run/">เว็บไซต์</a> ·
  <a href="https://github.com/tiann/iDroid/releases/latest">ดาวน์โหลด APK</a> ·
  <a href="https://youtube.com/shorts/Af5EwiU-crM">วิดีโอตัวอย่าง</a> ·
  <a href="KNOWN-ISSUES.md">ปัญหาที่รู้อยู่แล้ว</a> ·
  <a href="https://github.com/tiann/iDroid/discussions">Discussions</a>
</p>

---

iDroid เอา iOS ตัวเต็ม (ไม่ได้แก้อะไรเลย) มารันบน Android - ถึงขั้น Home Screen กับเปิดแอปได้ -
โดยรันสด ๆ บน CPU arm64 ของเครื่องเอง อยู่ในแอปธรรมดา ไม่ต้อง root ไม่ต้อง flash
ไม่มี CPU emulation ก็ไม่มี hypervisor มีแค่โปรแกรมเล็ก ๆ ตัวนึงชื่อ `ikernel` มายืนแทน
kernel XNU ของ Apple ส่วน fork นี้เหลือ iOS อย่างเดียว: ระบบของ iPhone กับ firmware
ของเครื่องโทรศัพท์ จบ ไม่มีเครื่องอื่น ([ระบบที่รองรับ](#ระระบบที่รองรับ))

> **อัปโหลดยังไม่ครบ** GitHub อันนี้มีหน้าแรกกับจุดเริ่ม build เท่านั้น ตัวเต็มเดี๋ยวลงตาม
> ขั้นตอนใน [PUBLISHING.md](PUBLISHING.md)

> **ยังทำไม่จบ** เจอขรุขระหรือฟีเจอร์ที่ยังไม่มีเป็นเรื่องปกติ ใน iDroid ไม่มีโค้ดของ Apple เลย:
> แอปจะโหลด firmware จากเซิร์ฟเวอร์ของ Apple ตรง ๆ ลงเครื่องคุณเอง

## ตัวอย่าง

<p align="center">
  <a href="https://youtube.com/shorts/Af5EwiU-crM">
    <img src="https://img.youtube.com/vi/Af5EwiU-crM/maxresdefault.jpg" alt="iOS 27.2 รันบน Android ในแอปธรรมดา" width="600">
  </a>
</p>

<p align="center">
  <a href="https://youtube.com/shorts/Af5EwiU-crM">ดูบน YouTube Shorts: iOS 27.2 รันบน Android ในแอปธรรมดา</a>
  · ลองเล่นออนไลน์ได้ที่ <a href="https://idroid.run/">idroid.run</a>
</p>

## ระบบที่รองรับ

| ระบบ | เครื่อง | สถานะ | ดาวน์โหลด | พื้นที่ว่างที่ต้องมี |
| --- | --- | --- | --- | --- |
| **iOS 27.2.1** | iPhone 14 | ระบบเดียวที่ fork นี้รัน | 11 GB | 50 GB |

ตอนเปิดครั้งแรกจะมีคู่มือเดินตั้งแต่เช็กเครื่อง ไปจนโหลด firmware กับเตรียมมันในเครื่อง
โค้ดของระบบอื่น ๆ ถูกถอดออกจากแอปของ fork นี้ไปแล้ว

## ทำอะไรได้บ้าง

ลิสต์นี้พูดถึง iOS ส่วนระบบอื่นใช้ kernel, กราฟิก กับเน็ตชุดเดียวกัน

- **แอปธรรมดา ไม่ต้อง flash ไม่ต้อง root** Android กับข้อมูลในเครื่องไม่ถูกแตะต้อง
  สวิตช์ออกไป iOS ยังรันต่อในแบ็คกราวด์ ถ้า force-stop หรือลบแอปทิ้งคือปิดสะอาด ๆ
- **เร็วเท่าเครื่อง** โค้ด iOS รันบน CPU ของเครื่องโดยตรง ไม่มีการแปล instruction
  หลังตั้งค่าครั้งแรกจบ iOS boot ถึง Home Screen ในไม่ถึงนาที
- **กราฟิกใช้ GPU สูงสุด 120 FPS** Metal วิ่งบน GPU ของเครื่องผ่าน Vulkan ได้ถึง
  refresh rate ของจอ เครื่องที่ GPU ไม่รองรับจะไม่มีกราฟิก GPU ให้ใช้ เลือก CPU
  rendering ได้แต่ช้ามาก
- **ทัชเต็มจอ เจสเจอร์ ปุ่ม เสียง ครบ** จอเต็มขอบรอบเว้ากล้อง รับ iOS edge swipe
  (Home, Control Center) กับปุ่มเสียงของ Android เสียง iOS ออกลำโพงเครื่อง
- **ใช้เน็ตได้** แอป iOS ใช้เน็ตขาออกของ Android ร่วมกัน แต่ service ที่ฟังข้างใน
  ถูกล็อกไว้ที่ loopback เท่านั้น
- **ติดตั้งแอป `.ipa` ได้** แชร์ไฟล์ `.ipa` มาที่ iDroid หรือเปิดด้วย *"Install in
  iOS"* จะติดตั้ง build ที่ไม่ได้เข้ารหัสลง Home Screen ได้ (แอปที่โหลดจาก App Store
  เข้ารหัสไว้ รันไม่ได้) ตัว installer เดียวกันรับ `.tipa` แบบ IPA ด้วย ถ้าจะโหลดไฟล์
  จากใน iOS ให้ติดตั้ง **iDroid Assistant** ใน Android settings ข้างใน iDroid แล้ว
  แชร์ไฟล์จาก Files มาที่ iDroid ยืนยันใน iOS อีกที (วิธีนี้ไม่ได้ให้สิทธิ์ระดับ
  TrollStore นะ)
- **เปิดโฟลเดอร์ Android ใน Files ได้ (ทดลอง)** เลือก *Shared Android folder* ใน
  iDroid settings แล้วให้สิทธิ์อ่านโฟลเดอร์เดียว ใน assistant กด *Connect or refresh
  Android folder* แล้วเปิด *iDroid* ที่ *Files → Browse → ... → Edit* อัปเดตตัว
  assistant ใน iDroid settings หลังอัปเดต provider ที่มากับแอป แก้ไฟล์เสร็จกด
  refresh จาก assistant อีกรอบ ถ้าปิดแชร์ การอ่านครั้งใหม่จะโดนบล็อก แต่ไฟล์ที่โหลด
  ลง iOS ไปแล้วไม่หาย

## ทำงานยังไง

Android กับเครื่อง Apple ใช้ CPU arm64 คู่กันอยู่แล้ว iDroid เลยเปลี่ยนแค่ kernel
ขอยก iOS เป็นตัวอย่าง ระบบอื่นวิ่งแบบเดียวกันหมด:

- **`ikernel` เล่นเป็น XNU** system call ทุกตัวที่ iOS เรียกถูกดักด้วย `seccomp`
  แล้วให้ `ikernel` เป็นคนตอบ (BSD call, Mach IPC, IOKit และอีกเพียบ)
- **process จริง** process ของ iOS แต่ละตัววิ่งเป็น Linux process ข้างใน sandbox
  ของแอป แชร์ state กันผ่าน shared memory
- **Metal ลง GPU จริง** บน GPU ที่รองรับ Metal จะถูกแปลเป็น Vulkan ผ่าน
  [reims-vgpu](https://github.com/steelbrain/reims-vgpu) กับ `metal2vulkan`
  มี CPU rendering เป็นทางสำรอง
- **อุปกรณ์บอกไปตรง ๆ ไม่ได้ emulate** จอ ทัช ปุ่มเสียง ลำโพง เซ็นเซอร์ขยับ
  (accelerometer, gyroscope, magnetometer รวม device motion กับทิศที่ถือเครื่อง
  จอเลยหมุนตาม) และเซ็นเซอร์แสงรอบตัว (สำหรับ True Tone) ถูกเปิดให้ iOS ใช้เหมือน
  เป็นอุปกรณ์ของมันเอง

รายละเอียดเชิงเทคนิคอยู่ที่ [docs/architecture.md](docs/architecture.md) กับ
[gpu/README.md](gpu/README.md)

## สิ่งที่เครื่องต้องมี

คู่มือตั้งค่าในแอปเช็กเครื่องให้เองอัตโนมัติ เรื่องความเข้ากันได้ของเครื่องกับ GPU
ดูสถานะปัจจุบันที่ [KNOWN-ISSUES.md](KNOWN-ISSUES.md)

| เรื่อง | รายละเอียด |
| --- | --- |
| **CPU** | arm64 ที่มี LSE atomics |
| **Kernel** | Linux 4.19+ ที่ไม่มี pointer authentication ถ้ามีต้องเป็น Linux 5.13+ หรือ kernel ที่ backport การควบคุม PAC key มาแล้ว (เช่น Android 5.10 GKI) |
| **RAM** | iOS ใช้ 6 GB แนะนำ 8 GB การรองรับ 4 GB ยังทดลองอยู่ เปิด memory expansion ด้วยถ้ามี |
| **พื้นที่ว่าง** | 50 GB สำหรับ iOS (น้อยกว่านี้ถ้าใช้ไฟล์ IPSW ที่มีในเครื่องแล้ว) |
| **GPU** | Android 11 ขึ้นไป กับ GPU ที่รองรับ ([KNOWN-ISSUES.md](KNOWN-ISSUES.md#gpu)) เครื่องอื่นไม่รองรับ: iOS จะ boot ผ่านได้ก็ต่อเมื่อเลือก CPU rendering ซึ่งช้า |
| **Firmware** | iOS 27.2.1 ของ iPhone 14 โหลดจากเซิร์ฟเวอร์ Apple ตอนตั้งค่า (เป็นโปรแกรมของ Apple ใช้ตาม license ของ Apple เรื่องไปทำตาม license เป็นหน้าที่ของคุณเอง) |

## เริ่มยังไง

1. โหลด `iDroid-*.apk` ตัวล่าสุดจาก [Releases](https://github.com/tiann/iDroid/releases/latest)
   install แล้วเปิดเลย build จากโค้ดล่าสุดที่ยังไม่ผ่านทดสอบ ทำออกมาทุกครั้งที่แก้โค้ด
   อยู่ใน pre-release [beta](https://github.com/tiann/iDroid/releases/tag/beta) เปิด
   **Settings → About and updates → Beta builds** แล้วแอปจะชวนอัปเดตให้เอง
2. เดินตามคู่มือตั้งค่าครั้งแรก:
   - **เช็กเครื่อง:** CPU, kernel, RAM, พื้นที่ กับ GPU
   - **ขอสิทธิ์ process:** ยกลิมิต child process ("phantom process") ของ Android
     (Developer options บน Android 13+, ADB บน Android 12) และขอสิทธิ์รันแบ็คกราวด์
   - **โหลด firmware:** โหลด firmware ที่ต้องใช้ (~11 GB สำหรับ iOS โหลดต่อจากครั้ง
     ค้างได้) จากเซิร์ฟเวอร์ Apple หรือเลือกไฟล์ firmware ที่มีในเครื่องแล้ว
   - **เตรียม:** แตกไฟล์กับเตรียม firmware ในเครื่อง (ประมาณสองนาที)
3. **Boot** boot แรกของ iOS ใช้เวลาหลายนาทีตรงโลโก้ Apple เหมือนเปิด iPhone ที่เพิ่ง
   restore boot ต่อ ๆ ไปไม่ถึงนาทีตรงเข้า Home Screen เลย (ค่าเริ่มต้นไม่มี lock screen
   ปุ่มข้างก็ไม่ล็อก ถ้าอยากได้ Settings → Display and graphics → Lock Screen เปิด
   Lock Screen ของ iOS เองได้ - ออกจาก iDroid เมื่อไหร่ iOS ถูกล็อก กลับมาจะตื่นที่
   Cover Sheet เลื่อนขึ้นปลดล็อก ไม่มี passcode ของ iOS ให้ล็อกของ Android เป็นตัว
   ป้องกันแทน)

### คีย์บอร์ดภายนอก

ต่อคีย์บอร์ดกับ Android ก่อน boot หรือระหว่าง iOS รันก็ได้ เครื่องรับได้ถึงแปด
คีย์บอร์ดพร้อมกัน รวม keypad แยกที่ Android มองเห็นจากปุ่มตัวเลขสิบปุ่มของมัน เลือก
layout ใน iOS ที่ **Settings → General → Keyboard → Hardware Keyboard** Android
ส่ง key press ให้ iOS จัดการ input method กับ key repeat เอง ออกจาก panel แล้ว
ปุ่มที่กดค้างจะถูกปล่อยให้ ถอดคีย์บอร์ดตัวสุดท้ายออกมันจะหายจาก iOS และกลับไป
พิมพ์บนจอ Android ส่วน shortcut ระดับระบบ Android อาจสงวนไว้ บางคีย์บอร์ดจัดการ Fn
ในตัว ไฟล็อกจะตาม iOS ได้เมื่อ Android เปิดให้ควบคุมทีละดวงเท่านั้น

### เมาส์

ต่อเมาส์กับ Android ก่อน boot หรือระหว่างรันก็ได้ iOS รับเมาส์ได้ถึงแปดตัวแยกกัน
มีการขยับแบบ relative เลื่อนแนวตั้งกับแนวนอน และปุ่มได้ถึงแปดปุ่ม เมื่อ Android
ส่งปุ่มพิเศษมาเป็น key แยก แอปเรียกใช้ `GCMouse` ตรง ๆ ได้ iDroid ไม่วาด cursor
เองและไม่แปลง click เป็น touch ถ้าคีย์บอร์ดอันไหนโฆษณาตัวเองเป็นเมาส์ด้วย pointer
ของมันจะโผล่เมื่อขยับจริง กดปุ่มเมาส์ หรือเลื่อนเท่านั้น พิมพ์อย่างเดียวไม่ดึง pointer
มาให้

pointer ของระบบ iPhone เปิดที่ **Settings → Accessibility → Touch → AssistiveTouch**
ใน iOS **Pointer Style** คุมการซ่อนอัตโนมัติ **Always Show Menu** คุมปุ่มเมนูลอย

### Stylus

stylus ของ Android อย่าง S Pen บน iPad คือ Apple Pencil มีแรงกด การเอียง hover
กับยางลบ กดปุ่มข้างปากกาหนึ่งครั้ง = double-tap ของ Pencil (ใน Notes เช่น สลับเป็น
ยางลบแล้วกลับมา) iPhone กับ Mac ไม่รับ Apple Pencil ปากกาจึงกลายเป็นเมาส์ตรงนั้น:
hover ขยับ pointer จิ้มปลาย = คลิกซ้าย (ของ Mac) และกดปุ่มข้าง หรือจิ้มปลายพร้อม
กดปุ่มค้าง = คลิกขวา pointer ของ iPhone โผล่เมื่อเปิด AssistiveTouch เท่านั้น
เหมือนกรณีเมาส์

### จอยเกม

ต่อจอยได้ถึงสี่ตัว ก่อน boot หรือระหว่างรันก็ได้ แต่ละตัวมี stick, trigger, ปุ่ม,
ไฟเลขผู้เล่น และ vibration ของตัวเอง ถอดตัวไหน ควบคุมของตัวนั้นหลุดไปโดยไม่รีเซ็ต
ตัวอื่น เกมใช้ Game Controller framework ของระบบ ฟีเจอร์เฉพาะของจอยขึ้นกับว่า
Android เปิดให้เห็นอะไร ไฟผู้เล่นกับมอเตอร์แยกต้องจอยกับ Android รองรับด้วย เรื่อง
เลขผู้เล่นของ Nintendo ตัดสินใจที่ iOS เพราะ driver LED ของ Switch บน Android อาจ
ไปบล็อก input ทั้งเครื่อง iDroid จึงไม่เปิด light session กับจอยแบบนี้เอง และไม่ไป
หรี่ LED ดิบ ๆ มาทำเป็นไฟผู้เล่น rumble ต้องให้ Android เปิด vibrator ของจอย เช่น
จอยแบบ Switch อาจให้ motion ได้แต่ vibration ไม่ได้ ถ้า kernel build แบบไม่มี
Nintendo force feedback

Joy-Con ซ้ายขวาจับคู่กันอัตโนมัติในสล็อตเดียว คู่ที่จับไว้แล้วอยู่ด้วยกัน ถอดข้าง
ไหนก็ใช้อีกข้างแยกได้ ถ้ามีข้างเดี่ยวหลายตัว Android จะจับคู่ตามลำดับ device

บน Android 12 ขึ้นไป จอยให้ accelerometer กับ gyroscope ของตัวเองได้ และรับคำสั่ง
ไฟ RGB ได้ touchpad ของ DualShock 4 กับ DualSense ต้องใช้ touch event แบบ absolute
paddle ของ Elite กับ M1-M4 ต้องมี key code แยก ปุ่มที่ firmware ส่งมาซ้ำกับปุ่มหน้า
จะแยกไม่ออก หูฟัง USB ที่จับคู่กับจอยชัดเจน เปิดเสียงของ iOS ผ่านมันได้ เสียงทางอื่น
เป็นของ Android ตามเดิม ไม่มีไมค์ผ่านจอย ไม่มี trigger resistance ของ DualSense
ไม่มี HD audio haptics และไม่มีเครื่องมือแก้ค่าของผู้ผลิต

ถ้า build เอง รัน `scripts/build-gamepad.sh` ก่อน `scripts/build-apk.sh` เพื่อใส่
plug-in feedback นี้ ไม่ต้องใช้ USB takeover หรือ root

### รันใน Docker

รัน iOS ด้วย iDroid บน Linux host arm64 (Linux 5.13+) หรือ Mac Apple Silicon ก็ได้
(ผ่าน OrbStack, Docker Desktop หรือ Colima) ให้ Docker มี RAM ใช้อย่างน้อย 8 GB
(บน macOS จัดสรร VM อย่างน้อย 8 GB) และพื้นที่ว่างราว 40 GB:

```sh
docker run --rm -it \
  --platform linux/arm64 \
  --security-opt seccomp=unconfined \
  -p 127.0.0.1:8080:8080 \
  -v idroid-data:/data \
  ghcr.io/tiann/idroid:latest
```

ใน image ไม่มี firmware ของ Apple เปิดครั้งแรกจะโหลด firmware iOS (~11 GB) จาก
เซิร์ฟเวอร์ Apple ลง volume `idroid-data` แล้วเตรียม rootfs ครั้งถัดไปใช้ volume
เดิม boot เสร็จเปิด http://127.0.0.1:8080 เป็น web viewer ให้คุยกับเครื่องได้ ดู
[Dockerfile](Dockerfile) กับ [docker-compose.yml](docker-compose.yml) ถ้าจะ build
เองหรือ mount guest component เสริม

### ติดปัญหาและรายงานบั๊ก

อ่าน [KNOWN-ISSUES.md](KNOWN-ISSUES.md) ก่อนเปิด issue เจอปัญหาแล้วจัดการเร็ว ๆ
ก่อนเปิดแอปใหม่ (boot แต่ละรอบทับ log เก่า) กดไอคอน iDroid ค้าง → **Settings** →
**Feedback and diagnostics** → **Share logs** แล้วแนบ ZIP ไปกับ
[bug report](https://github.com/tiann/iDroid/issues/new/choose)

## เอกสาร

อยาก build จากซอร์ส อยากรู้ว่ามันทำงานยังไง หรืออยากช่วยพัฒนา?

| เอกสาร | ในนั้นมีอะไร |
| --- | --- |
| [docs/building.md](docs/building.md) | build จากซอร์ส ติดตั้งจากคอม และเตรียม firmware ฝั่ง host |
| [docs/development.md](docs/development.md) | รันเทสต์ option ของ `ikernel` เครื่องมือ remote panel/audio และการ debug |
| [docs/architecture.md](docs/architecture.md) | ของภายในระบบ รายละเอียดแอป Android ทางเชื่อมฝั่ง host และโครง repo |
| [gpu/README.md](gpu/README.md) | rendering ด้วย GPU build ของ GPU เทสต์ และ benchmark เฟรมเรต |
| [docs/gpu/README.md](docs/gpu/README.md) | โน้ตวิศวกรรม GPU กับ workaround ของ driver |
| [KNOWN-ISSUES.md](KNOWN-ISSUES.md) | ปัญหาที่รู้อยู่แล้ว เงื่อนไขเครื่อง และสถานะรองรับ GPU |
| [CONTRIBUTING.md](CONTRIBUTING.md) | กติกา license, DCO sign-off และนโยบาย clean-room |

## เรื่องกฎหมาย

iDroid เป็นโปรเจกอิสระ ไม่เกี่ยวกับ Apple หรือ Google ไม่มีใครรับรองใคร iOS,
iPhone, iPad, iPadOS, Mac, macOS, Apple Watch, watchOS, Apple TV และ tvOS เป็น
เครื่องหมายการค้าของ Apple Inc. Android เป็นเครื่องหมายการค้าของ Google LLC

ใน repo นี้ไม่มี firmware และไม่มีโค้ดของ Apple `kernel/gen/` เก็บชื่อ system call
กับ MIG routine ที่หยิบมาจากตารางในซอร์สเปิด XNU ของ Apple `gpu/bundle/compat/`
ประกาศ call กับ record ไม่กี่ตัวตามที่ซอร์สพวกนั้นให้มา และชื่อ class หนึ่งของ
framework IOGPU ใน firmware ไว้ใช้เชื่อมโยง

หุ่น Android ในไอคอนแอปกับภาพ boot มาจากงานที่ Google สร้างและแชร์ไว้ ใช้ตามเงื่อนไข
ใน [Creative Commons 3.0 Attribution License](https://creativecommons.org/licenses/by/3.0/)
ส่วนลูกแอปเปิลเป็นภาพวาดของโปรเจกเอง

## License

Copyright (C) 2026 ผู้เขียน iDroid (คือผู้เขียนแต่ละ commit ใน git history)

iDroid เป็น free software: คุณแจกจ่ายและแก้ไขมันได้ตามเงื่อนไข GNU General Public
License ที่ Free Software Foundation ตีพิมพ์ เวอร์ชัน 3 หรือใหม่กว่าตามที่คุณเลือก
([LICENSE](LICENSE)) แจกจ่ายด้วยความหวังว่าจะมีประโยชน์ แต่ไม่มีการรับประกันอะไร
ทั้งสิ้น แม้การรับประกันเชิงพาณิชย์หรือความเหมาะกับงานเฉพาะก็ไม่มี ทุกไฟล์ซอร์สบอก
license ของตัวเองในบรรทัดแรก (`SPDX-License-Identifier`)

ตามที่มาตรา 7(e) ของ GPL เปิดให้ทำได้ license นี้ไม่ให้สิทธิ์ใด ๆ ทางเครื่องหมาย
การค้ากับชื่อ "iDroid" หรือภาพของโปรเจก: build ที่แก้แล้วต้องใช้ชื่อกับไอคอนของ
ตัวเอง ([TRADEMARKS.md](TRADEMARKS.md))

งานของคนอื่นใน repo กับในแอปคง license เดิมของมัน:

- `gpu/patches/` เก็บ patch ของ `reims-vgpu` กับ `metal2vulkan` ตัวโปรแกรมเป็นของ
  ผู้เขียนเดิมภายใต้ GNU GPL (เวอร์ชัน 2 ขึ้นไป) หรือ LGPL (เวอร์ชัน 3 ขึ้นไป)
  patch และ `gpu/bundle/compat/` ที่ build ของ bundle ใช้ อยู่ภายใต้ license พวกนั้น
  (`GPL-2.0-or-later OR LGPL-3.0-or-later`) แอป build สองตัวนี้จากซอร์สที่
  `gpu/sources.lock` pin ไว้ พร้อม patch เหล่านี้
- `tools/fwprep/aea/` เป็นของ blacktop ภายใต้ MIT license
  ([LICENSE ของมัน](tools/fwprep/aea/LICENSE))

การ contribute อยู่ภายใต้ license ของไฟล์ที่แก้ พร้อม sign-off ตาม Developer
Certificate of Origin: [CONTRIBUTING.md](CONTRIBUTING.md)
