# ปัญหาที่รู้อยู่แล้ว

อ่านหน้านี้ก่อนรายงาน ของที่อยู่ในลิสต์นี้อย่าเปิด issue ใหม่ ถ้ามีข้อมูลใหม่เกี่ยวกับ
อันไหน เอาไปเพิ่มพร้อม log ใน issue ของมัน

## Wi-Fi โชว์ "Android Wi-Fi" หรือเน็ตรอบ ๆ หาย

iDroid แชร์สถานะ Wi-Fi ของ Android ให้ iOS
([#235](https://github.com/tiann/iDroid/pull/235)) ถ้าเห็น "Android Wi-Fi"
แทนชื่อเน็ต เช็กว่า iDroid ได้สิทธิ์ location แบบ precise ใน Android Settings
หรือยัง ถ้าได้แค่ approximate Android จะซ่อนชื่อเน็ตกับผลสแกนไว้

## กล้องปิดตัวบน v0.10

ถ้า `ikernel.previous.log` โชว์ `cameracaptured` หยุดที่
`-[RgfxRenderCommandEncoder setAlphaTestReferenceValue:]: unrecognized selector`
([#3579](https://github.com/tiann/iDroid/issues/3579)) ให้อัปเดตไป
[v0.11.0](https://github.com/tiann/iDroid/releases/tag/v0.11.0) ขึ้นไป driver
Metal ตอนนี้จัดการ call นี้แล้ว ([#2962](https://github.com/tiann/iDroid/pull/2962))
ถ้าจอค้างทั้งจอ แชร์ log ก่อนรีสตาร์ต iDroid แล้วบอกด้วยว่าเกิดตอนเปิด Camera,
สลับเลนส์ หรือเปลี่ยนโหมด

## Boot แรกค้าง (v0.1)

บน v0.1 boot ที่ค้างที่โลโก้ Apple หรือ "Starting iOS for the first time" มีสาเหตุ
ที่รู้สามอัน หมดแล้วใน [v0.2](https://github.com/tiann/iDroid/releases/tag/v0.2):

- GPU Adreno: backboardd ดับเพราะ `Metal failed to build render pipeline`
  (`luma_boost_lph` ซึ่งต้องมี `VK_EXT_attachment_feedback_loop_layout`): #2
- boot แรกของระบบใหม่ไปรอ daemon ที่ v0.1 ลบทิ้งไป: #43
- iconservicesagent ดับ เลย Home Screen ไม่มีไอคอน: #6

**uninstall v0.1 ออกก่อน** แล้ว install release ล่าสุด แล้วให้มันโหลดและเตรียม
firmware ใหม่: ระบบที่ v0.1 เตรียมไว้ไม่ได้แพตช์พวกนี้

## แก้แล้วใน v0.5

เจอบน v0.4 แก้แล้วใน [v0.5](https://github.com/tiann/iDroid/releases/tag/v0.5)
ซึ่ง install ทับได้และเก็บระบบ iOS เดิมไว้ อันพวกนี้ไม่ต้องเปิด issue ใหม่:

- **หน้า Safari ดำหรือขาว หรือค้างหลังเฟรมแรก** แต่แถบของ Safari ยังตอบ:
  `com.apple.WebKit.GPU` ดับที่ pipeline `TwoPlaneBlend` ที่ GPU host ปฏิเสธ
  (#113, #294) #152 วาด blend พวกนั้นใน shader แทน
- **boot ค้างที่โลโก้ Apple** Control widget ทุกตัวดับ: #342 แก้ด้วย #356
- **จอค้างหลัง Home Screen โชว์ไปวินาทีเดียว** บน Adreno 740 เครื่องร้อนขึ้นด้วย:
  #367 แก้ด้วย #396
- **ไม่มีเสียงจากเพลง วิดีโอ หรือเสียงเรียกเข้า**: #491
- **IPA ที่ `Info.plist` เป็น XML property list ถูกปฏิเสธ** ว่าไม่มี bundle
  identifier: #208 แก้ด้วย #336
- **แอป Flutter เปิดมาจอดำ**: #341

ที่เหลือที่ v0.5 แก้กับเพิ่มให้ (haptics, เซ็นเซอร์ขยับ, ปุ่ม Back ของ Android กดแล้ว
กลับ Home) อยู่ใน [release notes ของมัน](https://github.com/tiann/iDroid/releases/tag/v0.5)

ยังเปิดอยู่ทั้งบน v0.5 และ `main`:

- **ไม่มีสัญญาณ cellular** iOS ไม่มี modem cellular แต่ยังใช้เน็ตของ Android ได้
  (#96) ลองเปิดหน้าเว็บใน Safari **Mobile signal** ใน Settings → Hardware and
  permissions ของแอป (ปิดอยู่ตอนแรก) แสดงสัญญาณจริงของเครื่องใน status bar ของ iOS
  เอาไว้ดูเฉย ๆ
- **บางแอปไม่มีเน็ต หรือทั้ง iOS ไม่มีเน็ต**: #210
- **Photos วาดภาพเต็มจอเป็นสีดำ** (thumbnail ยังวาดได้): #193
- **เกม Unity ตัวใหญ่ (星布谷地, `PetitPlanet`) เปิดขึ้นมา โชว์หน้าแจ้ง ล็อกอินได้
  แต่โหลดข้อมูลไม่ได้** การโหลดของมันใช้ `getaddrinfo()` ของ libcurl ซึ่ง #210
  ทำให้พัง `Player.log` ของเกมบอก `error=No Internet Connection` กับ call API แรก
  และ JIGUANG SDK ที่มันแถมมาโยน `DNS request failed` รัว ๆ ตัวล็อกอินเองทำงาน
  เพราะไปผ่าน Network.framework ระหว่างเกมเปิด UI วิ่งราว 10 fps (รอ completion,
  #671) และ `audiomxd` assert `waveform is not loaded` เมื่อเกมขอเสียง
- **เจสเจอร์ของ Android ชนกับของ iOS** ทั้งเลื่อนขึ้นจากล่างและเลื่อนลงจากบน: #87
  บน Home Screen, v0.5 ใช้เจสเจอร์ Back จากขอบขวาจอ หรือปุ่ม Back เลื่อนจากขอบขวา
  ที่แอป iOS รับไปเอง (forward ของ Safari) จะไม่ถึงมัน; ตั้งแต่ v0.12 ปิด
  **Settings → Navigation and input → Right-edge back gesture goes Home** แล้ว
  เจสเจอร์พวกนั้นจะกลับไปอยู่กับ iPhone

## ใช้เวลาเท่าไหร่

บนเครื่องทดสอบ (Adreno 840) เตรียม firmware ใช้ราวสองนาทีหลังโหลดเสร็จ boot แรก
ถึง Home Screen ราว 40 วินาที boot ต่อ ๆ ไปไม่ถึงนาที boot แรกที่ยังไม่ถึง Home
Screen หลังผ่านไปหลายนาทีแปลว่าค้าง ไม่ใช่กำลังโหลด: รายงานมาพร้อม log

## เครื่องต้องมีอะไร

คู่มือตั้งค่าครั้งแรกเช็กของพวกนี้ให้ เครื่องที่ติดแดงตัวไหนตอนนี้รัน iDroid ไม่ได้
ไม่ต้องเปิด issue

| เรื่อง | โน้ต |
| --- | --- |
| LSE atomics | แกนเก่าอย่าง Cortex-A73/A53 (ของ Snapdragon 685) ไม่มี และ **จะไม่รองรับ**: iOS มี instruction พวกนี้ราวล้านตัว ถ้าจำลองในซอฟต์แวร์จะช้าเกิน (#17) |
| Linux 5.13 ขึ้นไป หรือ kernel 5.10 ที่ backport prctl ควบคุม PAC key มาแล้ว (เช่น Android 5.10 GKI) Linux 4.19+ เมื่อ CPU ไม่มี PAuth | มีทางเดียวคืออัปเดตระบบจากผู้ผลิต แอปช่วยเรื่อง kernel ไม่ได้ (#33) |
| RAM 6 GB สำหรับ iOS แนะนำ 8 GB | คู่มือยังให้ไปต่อได้ถ้าน้อยกว่า การรองรับ 4 GB ยังทดลอง เปิด memory expansion ถ้ามี อาจเห็น Android ปิด iOS เมื่อ RAM เริ่มหมด |
| พื้นที่ว่าง 50 GB | |

CPU ที่ไม่มี `paca`/`pacg` (เช่น Dimensity 9500): #68 ถอดเงื่อนไขนี้ออกแล้วใน
[v0.3](https://github.com/tiann/iDroid/releases/tag/v0.3) (#20)

## GPU

เครื่องที่ GPU วาดให้ iOS ไม่ได้ถือว่าไม่รองรับ: คู่มือตั้งค่าจะหยุดที่ขั้น GPU
ตรงนั้นเลือก CPU rendering ได้แต่ช้า: animation กับการเลื่อนสะดุด บางจอบางแอปวาด
เพี้ยน มันเป็นแบบนี้ตามคาด และรายงานเรื่องนี้จะไม่ได้ถูกไล่แก้ เวอร์ชันก่อนหน้าเคย
วาดบน CPU เงียบ ๆ โดยไม่ถามด้วย

Android 10 อยู่ในพวกเครื่องแบบนี้ด้วย: GPU host กับ library Vulkan ต้องใช้ Android
11 ขึ้นไป เรื่องเวอร์ชัน Linux kernel เป็นอีกเรื่องหนึ่ง

| GPU | สถานะ |
| --- | --- |
| Adreno | รองรับส่วนใหญ่: เครื่องทดสอบใช้ Adreno 840 และปัญหา boot แรกบน 750, 825, 829 กับ 830 แก้แล้วใน v0.2 Adreno 740 (Snapdragon 8 Gen 2) ซึ่ง driver ของ Qualcomm ต่ำกว่าเกณฑ์ วาดผ่าน Mesa Turnip ซึ่งแถมมากับ package ([docs/gpu/adreno-740-turnip.md](docs/gpu/adreno-740-turnip.md)) บางรุ่นตกเช็ก GPU (ของ Snapdragon 7 Gen 4, #61) |
| Mali | ทดสอบ GPU rendering แล้วบน Mali-G715 (Pixel 9a กับ Pixel 9 Pro XL), Mali-G2 Ultra NX (Dimensity 9600 Pro), Mali-G925-Immortalis (Xiaomi 15S Pro) และ Mali-G615 MC6 (motorola edge 60 pro, driver r44p1; ใส่ patch สาย main กับ patch กล้องแล้ว GPU วาดได้และไม่เจอ `ERROR_DEVICE_LOST`, #28) driver ที่ไม่มี `VK_EXT_robustness2::nullDescriptor` จะใช้การอ่าน texture แบบ guarded (#103, #541) `logicOp` กับ `dualSrcBlend` เป็นของเสริมเหมือนกัน: driver ที่ไม่มีก็ยังผ่านเกณฑ์ถ้าเต็มข้ออื่น และจะปฏิเสธเฉพาะ pipeline ที่ขอ logic operation อื่น หรือ fragment function ประกาศ color output ตัวที่สอง (`[[color(0), index(1)]]`) ไม่ว่า blend จะอ่านหรือไม่ก็ตาม (#28) บน Mali-G615 การขาด `dualSrcBlend` ทำให้ pipeline `fixed_frag_lph_cph` ของ backboardd ถูกปฏิเสธ ซึ่งทำ iOS รีสตาร์ตเมื่อ kill แอปจาก multitasking view ของ iOS เอง (#472) Mali ที่ driver ของผู้ผลิตต่ำกว่าเกณฑ์ใช้ Mesa PanVK ได้ ซึ่งแถมมากับ package (`JimVulkan/mali-panvk` r11, [docs/gpu/mali-panvk.md](docs/gpu/mali-panvk.md)): เลือก PanVK ที่ Settings → Display and graphics → GPU Driver หรือปล่อย Auto ให้ fallback เองบน kbase ของ Mali |
| PowerVR | รองรับบน C-Series (driver 26.1, ทดสอบบน Pixel 11 Pro XL) และ D-Series (DXT-48-1536 MC1, driver 26.1, ทดสอบบน Pixel 10 Pro, [docs/gpu/powervr.md](docs/gpu/powervr.md)): `shaderOutputViewportIndex` เป็นของเสริม (#21) และ storage `BGRA8Unorm` ไปผ่าน view RGBA8 (#121) จอที่เปิดครั้งแรกอาจค้างชั่วขณะตอน driver compile pipeline ของมัน; pipeline cache (#22) ช่วยเรื่องรอบต่อไป ติดตามใน #16 |

ข้อจำกัดหนึ่งของ PowerVR D-Series ที่รู้และยอมรับไว้ (#663): shader ที่หา derivative
(หรือ implicit texture LOD) จากสีที่ดึงมาจาก framebuffer อาจวาด pixel ผิดตามขอบ
triangle เครื่องแบบนี้จะรายงาน `shaderTileImageReadFromHelperInvocation` เป็น false
เลยทำให้การอ่าน tile บนชิป (`VK_EXT_shader_tile_image`) คืน *poison* ของ Vulkan ใน
helper lane ของขอบ ซึ่งทางที่ช้ากว่า (แบบ sampled) จะอ่าน texel ที่ถูกได้ การดึง
`[[color(n)]]` ธรรมดาที่ไม่ป้อน derivative ไม่โดน บั๊กนี้ต้องมีทั้งรูป shader แคบ
แบบนี้กับขอบ triangle อยู่ใน pixel เดียวกันถึงเกิด

ข้อความพวกนี้คือเมื่อขั้น "Graphics" ในคู่มือบอกว่า GPU วาดให้ iOS ไม่ได้ อยากขอ
GPU รุ่นไหน กด 👍 ที่ issue ติดตามของมัน หรือเขียนใน
[Discussions](https://github.com/tiann/iDroid/discussions/categories/ideas)
ดีกว่าเปิด issue ใหม่

## เรื่อง signing key

signing key ของโปรเจกเป็นของลับ: APK ที่เซ็นด้วยมัน install ทับแอปทางการได้เหมือน
เป็นอัปเดต build ของคุณให้เซ็นด้วย key กับชื่อ package ของคุณเอง
([TRADEMARKS.md](TRADEMARKS.md)) ส่วน log ของแอปทางการเอามาได้โดยไม่ต้อง rebuild
(#57)

## รายงานยังไง

เจอปัญหาแล้วจัดการเร็ว ๆ ก่อนเปิดแอปใหม่ (boot แต่ละรอบทับ log เก่า) กดไอคอน iDroid
ค้าง → **Settings** → **Feedback and diagnostics** → **Share logs** แล้วแนบ ZIP
ไปกับ [bug report](https://github.com/tiann/iDroid/issues/new/choose) รายงานที่
ไม่มี log จะถูกปิดทันที ตอบกลับพร้อม log แล้วมันจะเปิดกลับมาให้
