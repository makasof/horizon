# Contributing

## Issue, discussion และ pull request

ทุก issue, discussion และ PR มีคนอ่าน มี review อัตโนมัติอ่าน PR เป็นตัวแรก เรียก
maintainer ตรง ๆ ไม่ได้ช่วยให้ไวขึ้น และคำตอบส่งเป็นชุด ไม่ได้ตอบทันทีที่ notification
เข้า ถามซ้ำใน thread เดิมหรือ thread ใหม่ก็ไม่ไวขึ้นเหมือนกัน เรียก maintainer เมื่อ
จำเป็นเท่านั้น: ที่เถียงกันไม่ลง การตัดสินที่เป็นของเขา หรืองานที่ต้องประสานข้ามหลาย
issue/PR และพิมพ์ในคอมเมนต์นั้นให้ชัดว่าต้องการอะไร นอกนั้นสิ่งที่ช่วยได้คือสิ่งที่
ฟอร์มถาม: log ของบั๊ก และสำหรับ PR คือคุณรันอะไรแล้วเห็นอะไร

## การตั้งค่า Android และคำแปล

จะเพิ่ม setting ใหม่ แก้ข้อความที่ผู้ใช้เห็น หรือส่ง PR เฉพาะคำแปล ดู
[Settings and translations](docs/settings-and-translations.md) รัน
`python3 scripts/check-translations.py` จากราก repo เพื่อตรวจ resources อยากดูว่า
ภาษาไหนขาดอะไร เติมเช่น `--missing values-es`

## License

iDroid อยู่ภายใต้ GNU GPL เวอร์ชัน 3 ขึ้นไป ([LICENSE](LICENSE)) ของที่คุณส่งมา
อยู่ภายใต้ license ของไฟล์ที่มันไปอยู่ ซึ่งก็คือ GPL เว้นแต่ไฟล์นั้นจะบอกเป็นอย่าง
อื่น: copyright ยังเป็นของคุณ และโปรเจกกับคนอื่นได้รับงานของคุณภายใต้ license เดียว
กัน ทุกไฟล์ซอร์สบอก license ตัวเองในบรรทัดแรก (หรือบรรทัดถัดจาก `#!`):

```
// SPDX-License-Identifier: GPL-3.0-or-later
```

ไฟล์ใหม่ใส่บรรทัดนี้ด้วย ข้อยกเว้นคือไฟล์ที่เป็นส่วนของงานโปรเจกอื่น อยู่ใต้ license
ของโปรเจกนั้น:

| พาธ | License |
| --- | --- |
| `gpu/patches/`, `gpu/bundle/compat/` | patch ของ reims-vgpu กับ metal2vulkan และของที่ build ใช้: `GPL-2.0-or-later OR LGPL-3.0-or-later` ตามต้นฉบับ |
| `tools/fwprep/aea/` | MIT เป็นของผู้เขียนเดิม ([LICENSE ของมัน](tools/fwprep/aea/LICENSE)) |
| `tools/fwprep/lzraven/` | port Go ของ decoder [liblzraven-rs](https://github.com/GravityLinux/liblzraven-rs) อยู่ใต้ license เดิม: `GPL-2.0-or-later` |

## Sign-off (Developer Certificate of Origin)

ทุก commit ต้องมีบรรทัด `Signed-off-by:` ตามด้วยชื่อกับที่อยู่ที่ติดต่อได้ ชื่อใช้
ชื่อจริงหรือนามแฝงที่ใช้สม่ำเสมอก็ได้ เช่น username GitHub ที่อยู่ใช้ noreply ของ
GitHub ได้ (`<id>+<username>@users.noreply.github.com` ดูได้ใน Settings → Emails)
ห้าม sign-off แบบนิรนาม บรรทัดนี้คือคำรับรองว่าคุณยอมรับ DCO ข้างล่างไว้กับ commit
นั้น: ว่าคุณมีสิทธิ์ส่งมันภายใต้ license ของโปรเจก `git commit -s` เติมบรรทัดให้เอง:

```
Signed-off-by: Your Name <you@example.com>
```

PR ที่ commit ไม่ครบ sign-off จะ merge ไม่ได้ จะเติม sign-off ให้ commit ทั้ง
branch ย้อนหลัง: `git rebase --signoff main`

ตัว DCO เป็นข้อความกฎหมาย ใช้ต้นฉบับภาษาอังกฤษตามนี้:

```
Developer Certificate of Origin
Version 1.1

Copyright (C) 2004, 2006 The Linux Foundation and its contributors.

Everyone is permitted to copy and distribute verbatim copies of this
license document, but changing it is not allowed.


Developer's Certificate of Origin 1.1

By making a contribution to this project, I certify that:

(a) The contribution was created in whole or in part by me and I
    have the right to submit it under the open source license
    indicated in the file; or

(b) The contribution is based upon previous work that, to the best
    of my knowledge, is covered under an appropriate open source
    license and I have the right under that license to submit that
    work with modifications, whether created in whole or in part
    by me, under the same open source license (unless I am
    permitted to submit under a different license), as indicated
    in the file; or

(c) The contribution was provided directly to me by some other
    person who certified (a), (b) or (c) and I have not modified
    it.

(d) I understand and agree that this project and the contribution
    are public and that a record of the contribution (including all
    personal information I submit with it, including my sign-off) is
    maintained indefinitely and may be redistributed consistent with
    this project or the open source license(s) involved.
```

## ของ Apple ต้องไม่มี

ใน iDroid ไม่มีโซฟต์แวร์ของ Apple และต้องเป็นแบบนั้นต่อไป ห้าม commit:

- ส่วนไหน ๆ ของ firmware: binary, library, shared cache, resource ของ framework,
  plist, ภาพ, device tree หรืออะไรก็ตามที่ถูกแตก ถอดรหัส หรือ disassemble ออกจาก
  มัน ทั้งดุ้นหรือเป็นเสี้ยว
- โค้ดที่ก๊อปมาจากซอร์สเปิดของ Apple (XNU, dyld, libdispatch, CF, ...) พวกนั้นอยู่
  ใต้ APSL ซึ่งผสมกับ GPL ไม่ได้ อ่านได้เพื่อเรียนรู้ว่าระบบทำอะไร แล้วเขียนพฤติกรรม
  นั้นในโค้ดของเราเอง ส่วนชื่อ เลข และ layout ของ record ที่โปรแกรมต้องใช้คุยกับ
  ระบบ (เลข system call, เลข MIG routine, field ของ struct) เป็น interface ไม่ใช่
  โค้ด; `kernel/gen/` เก็บตารางพวกนี้ ทำโดย `tools/gen_*_names.py` และไฟล์ที่
  ประกาศของแบบนี้ต้องบอกด้วยว่ามาจากไหน
- key, certificate ของ Apple หรือของใครก็ตาม หรือของที่แหกการป้องกัน (การเข้ารหัส
  ของแอป App Store, การ activate เครื่อง)
- โค้ดที่ GPL เวอร์ชัน 3 รวมกับ license นั้นไม่ได้

โค้ดจากโปรเจกอื่นที่ license ให้รวมได้ (MIT, BSD, Apache-2.0, LGPL, GPL) เก็บ
copyright notice กับ license เดิมไว้ และ commit บอกด้วยว่ามาจากไหน
