# การเผยแพร่ fork นี้

repo นี้คือ remaster ของ iDroid ที่เหลือ iOS อย่างเดียว: หนึ่งระบบ iOS 27.2.1 บน
iPhone 14 ตัดจุดเข้าของ iPadOS, macOS, watchOS, tvOS กับ HomeView ออกหมด ส่วน
kernel, GPU host, การเตรียม firmware กับ guest component เก็บไว้ เพราะ iOS ต้องใช้

APK ที่ repo นี้เผยแพร่:

| | |
| --- | --- |
| Package | `dev.idroid.panel`, versionCode 1892, versionName `0.12.0-394-g4aaea078` |
| SDK | minSdk 26, targetSdk 37, เฉพาะ `arm64-v8a` |
| ลายเซ็น | debug key (`CN=iDroid debug`), APK signature scheme v2 กับ v3 |
| ขนาด | 32,052,276 ไบต์ |
| SHA-256 | `997edf1558948a92f4409ceead855b88453e29f9d21b5d1d85486358e00db0e1` |

ของที่อยู่ในนั้น: `libikernel.so` (ตัวแทน XNU), `libfwprep.so` (เตรียม firmware),
GPU host พร้อม reims-vgpu กับ driver Turnip และ PanVK (`libgpuhost.so`,
`libreims_vgpu*.so`, `libvulkan_freedreno.so`, `libvulkan_panfrost.so`) และ
guest component (`assets/audio/iDroidAudio.driver`, กล้อง, installer, DNS,
เซ็นเซอร์, gamepad, cellular กับตัวช่วย AirPlay และ AirDrop)

สองเรื่องที่ต้องรู้ก่อนเอา build นี้ไปให้ใครใช้:

- **เซ็นด้วย debug key** เลย install ทับแอปตัวทางการไม่ได้ (ตัวทางการเซ็นด้วย key
  ส่วนตัว) ต้อง uninstall ตัวเก่าก่อน หรือเอา build นี้ไปเซ็นใหม่ด้วย key ของคุณเอง
- **ยังไม่เคยวัดผลบนเครื่องจริง** build นี้ไม่มีตัวเลขเฟรมเรต ความหน่วง input
  หรือความเสถียรไว้อ้างเลย อย่าเอาไปอ้าง

ก่อนเผยแพร่เวอร์ชันที่แก้แล้วแบบสาธารณะ ตั้งชื่อ ไอคอน และชื่อ package ของตัวเอง
ให้มัน ([TRADEMARKS.md](TRADEMARKS.md)): GPL ให้แก้โค้ดได้ และข้อ 7(e) ของมันกัน
ไม่ให้เอาชื่อกับภาพของโปรเจกไปใส่ build ที่แก้แล้ว

## วิธีเผยแพร่

`scripts/publish-github.sh` push branch นี้ขึ้น `main` ของ `makasof/horizon` แล้ว
อัปโหลด APK เป็น release รันใน clone ที่มีสิทธิ์ push พร้อม GitHub CLI (`gh`) หรือ
`GH_TOKEN` สำหรับอัปโหลด release:

```sh
scripts/publish-github.sh ../download/iDroid-iOS-remaster.apk v1.0.0
PUBLISH_DRY_RUN=1 scripts/publish-github.sh ../download/iDroid-iOS-remaster.apk v1.0.0
```

ถ้าไม่ส่งตัว APK มันจะหาเองใน `download/` กับ `app/build/outputs/apk/` การ push เป็น
`--force` จาก branch ปัจจุบันไปทับ `main`: มันทับ branch นั้นเลย รันบน branch ที่
ตั้งใจจะเผยแพร่เท่านั้น

สคริปต์เขียน SHA-256 ของ APK ไว้ข้าง ๆ ไฟล์ (`<apk>.sha256`) และเอา checksum ไป
ใส่ใน release notes ด้วย

## ปิดงานที่เหลือ

sandbox ที่ build APK นี้ยืนยันตัวกับ git push หรืออัปโหลด release ไม่ได้: ไม่มี
token ไม่มี key ที่มันวางไว้ที่นี่ผ่านการเชื่อมต่อ GitHub คือหน้าแรก: ไฟล์นี้,
README, license, จุดเริ่ม build และสคริปต์เผยแพร่ ตัวเต็ม - kernel, แอป, GPU host,
guest component กับเทสต์ - และ APK เป็น release จะมาเมื่อมี credential โดยมีสอง
ทาง:

- **ส่ง GitHub token ให้ผู้ช่วย** (แบบ fine-grained, read/write contents ของ repo
  นี้ รวม releases) แล้วมันจะ push branch กับอัปโหลด release จาก sandbox เอง
- **หรือทำมือจากไฟล์ `horizon-source.bundle`**: bundle เก็บ commit ทั้งเก้าของ fork
  ที่วางทับ history ของ tiann/idroid (ตัด blob ของเทสต์ออก)

  ```sh
  git clone horizon-source.bundle horizon
  cd horizon
  git push https://github.com/makasof/horizon.git ios-only-remaster:main
  scripts/publish-github.sh <apk> v1.0.0
  ```

พอตัวเต็มลงแล้ว เอาโน้ต "อัปโหลดยังไม่ครบ" ออกจาก README และตัด section นี้ทิ้ง
