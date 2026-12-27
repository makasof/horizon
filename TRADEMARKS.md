# ชื่อกับภาพของ iDroid

โค้ดของ iDroid เป็น free software ภายใต้ GNU GPL เวอร์ชัน 3 ขึ้นไป ([LICENSE](LICENSE))
GPL เป็น license ด้าน copyright: ให้ทุกคนใช้ แก้ และส่งต่อโค้ดได้ แต่ไม่ได้ให้สิทธิ์
กับชื่อและภาพของโปรเจก ตามที่มาตรา 7(e) ของ GPL เปิดให้ทำได้ โปรเจกใส่เงื่อนไขเพิ่ม
กับ iDroid ทั้งตัวว่า: **license นี้ไม่ให้สิทธิ์ใด ๆ ทางเครื่องหมายการค้ากับชื่อ
"iDroid" หรือภาพของโปรเจก**

ภาพนี้คือหุ่น Android ที่มีลูกแอปเปิลอยู่ที่ท้อง: ไอคอน launcher ของแอป ภาพกับ
animation ตอน boot และโลโก้ของเว็บ (`tools/gen_logo.py` กับของที่มันเขียน,
`app/src/dev/idroid/panel/BootAnimation.java`) หุ่น Android เปล่า ๆ เป็นของ Google
แชร์ภายใต้ [Creative Commons 3.0 Attribution License](https://creativecommons.org/licenses/by/3.0/)
ใครก็ใช้หุ่นตัวนั้นได้ภายใต้ license เดียวกัน ที่สงวนไว้คือภาพรวมทั้งชิ้น ในฐานะ
สัญลักษณ์ของโปรเจกนี้

## ทำได้

- บอกว่างานของคุณคืออะไร มาจากไหน: "based on iDroid", "a fork of iDroid",
  "works with iDroid"
- ส่งต่อ release ของโปรเจกเองแบบไม่แก้ พร้อมชื่อกับไอคอนเดิม หรือ build release ที่
  tag ไว้จากซอร์สโดยไม่แก้ แล้วส่งต่อภายใต้ชื่อเดียวกัน
- เขียนถึงโปรเจก รีวิว ใช้สอน และโชว์ชื่อกับภาพของมันตอนทำพวกนั้น

## ทำไม่ได้

- เอาชื่อหรือภาพไปใส่เวอร์ชันที่แก้แล้ว: fork, build ที่เติมโค้ดอื่น, แอปที่
  repackage ให้มันใช้ชื่อกับไอคอนของตัวเอง
- ใช้ชื่อหรือภาพที่ใกล้ iDroid จนคนจะเข้าใจผิดว่างานของคุณคือของโปรเจก หรือบอก/ทำให้
  เข้าใจว่าโปรเจกสร้าง ทดสอบ หรือรับรองงานของคุณ
- เผยแพร่เวอร์ชันที่แก้แล้วใต้ชื่อ package Android ของแอป, `dev.idroid.panel`
  Android ใช้ชื่อ package เป็นตัวตนของแอป: แอปชื่อเดียวกัน install ทับตัวของโปรเจก
  ได้เหมือนเป็นอัปเดต

## ถ้าจะ fork จริง ต้องแก้อะไร

แก้ก่อนเผยแพร่อะไรที่ build จากโค้ดที่แก้แล้ว:

| แก้อะไร | ที่ไหน |
| --- | --- |
| ชื่อแอป | `android:label` ใน `app/AndroidManifest.xml`, string ที่ตั้งชื่อแอปใน `app/res/values*/strings.xml` |
| ชื่อ package | `package` ใน `app/AndroidManifest.xml` และ Java package `dev.idroid.panel` |
| ไอคอนกับภาพ boot | `tools/gen_logo.py` กับของที่มันเขียน (`app/res/drawable/ic_launcher_*.xml`, `assets/idroid-*.svg`), `BootAnimation.java` |

ถามเรื่องการใช้ชื่อหรือภาพ: เปิด issue

iOS และ iPhone เป็นเครื่องหมายการค้าของ Apple Inc. Android เป็นเครื่องหมายการค้า
ของ Google LLC iDroid ไม่เกี่ยวกับ Apple หรือ Google และไม่มีใครรับรองใคร
