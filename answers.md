# Lab L4 · Navigation ตาม requirement

ชื่อ-สกุล: วสุธร อังศุภานิช

รหัสนักศึกษา: 67115618

ลิงก์ repo: https://github.com/chinoposd/mobile-app-lab4-67115618-

## ตาราง story → หน้าจอ → route

| Story | หน้าจอ | Route และข้อมูลบนลูกศร |
|---|---|---|
| S1 ดูรายการ task | HomeScreen | `MaterialApp(home: HomeScreen())` เป็นหน้าเริ่มต้น แสดงชื่อและ Open/Done |
| S2 เพิ่ม task | HomeScreen → AddScreen → HomeScreen | `push<Task>` เปิด Add โดยไม่ส่งข้อมูลเข้า; Enter คืน `pop(Task(t))` โดย t ผ่าน trim แล้ว; Home เพิ่มผลที่ไม่ใช่ null |
| S3 เปิด task และทำเสร็จ | HomeScreen → DetailScreen → HomeScreen | `push<bool>` ส่ง Task ที่เลือกผ่าน `DetailScreen(task: t)`; Mark done คืน `pop(true)`; Home เปลี่ยน t.done เป็น true |
| S4 กลับโดยรายการไม่หาย | AddScreen หรือ DetailScreen → HomeScreen | ลูกศร back คืน null; Home ไม่เพิ่ม task และไม่เปลี่ยนสถานะ รายการเดิมยังอยู่ |

แผนผัง: `67115618_L4_S4.png` ไม่มี route ตรงระหว่าง Add กับ Detail เพราะทั้งสองกลับมาที่ Home ซึ่งเป็นศูนย์กลาง

## Q1 · Story สู่โค้ด

Home ตอบ S1, การไปกลับ Add ตอบ S2 และการไปกลับ Detail ตอบ S3 ส่วนลูกศร back ของทั้งสองหน้าตอบ S4 ตามตารางข้างบน เลือกลูกศร Home → Add: `67115618_L4_home_screen.dart` บรรทัด 17–20 ใช้ `await Navigator.push<Task>` และสร้าง AddScreen ส่วนลูกศรกลับอยู่ที่ `67115618_L4_add_screen.dart` บรรทัด 16 คือ `Navigator.pop<Task>(context, Task(t))` จากนั้น Home บรรทัด 21–22 ตรวจผลและเพิ่ม task ด้วย setState จึงเห็นแถวใหม่

## Q2 · การไหลของข้อมูล

Detail รับ Task ทาง constructor เพื่อให้รู้ว่ากำลังแสดงงานชิ้นใด โดยไม่ต้องเข้าถึง State หรือลิสต์ภายใน Home และ Detail อ่านข้อมูลผ่าน widget.task เท่านั้น Home เป็นเจ้าของลิสต์ จึง await ผลจาก route แล้วตัดสินใจแก้ข้อมูลใน setState ที่เดียว ทำให้ตามการเปลี่ยนข้อมูลและทดสอบได้ง่าย ทั้งนี้ constructor ส่ง reference ของ Task เดิม ไม่ได้คัดลอกหรือทำให้ Task immutable แต่โค้ด Detail นี้ไม่แก้ Task เอง ถ้ากด back ผลจะเป็น null: Home บรรทัด 21 หยุดเมื่อ task == null และบรรทัด 30 หยุดเมื่อ done != true พร้อมตรวจ mounted หลัง await ทั้งสองจุดเพื่อไม่เรียก setState หลัง State ถูกถอดแล้ว

## Q3 · Lifecycle

log จริงจาก Android emulator (Medium Phone API 37.0, debug build) เมื่อเปิด Detail ของ Lab report → กดปุ่ม Home ของ Android → รอให้แอปอยู่เบื้องหลัง → กลับเข้าแอป → กด back บน AppBar:

```text
12-11 15:06:07.620 14791 14791 I flutter : Detail: initState
12-11 15:06:09.876 14791 14791 I flutter : App: paused
12-11 15:06:29.188 14791 14791 I flutter : Detail: dispose
```

เวลาใน log เป็นเวลาที่อุปกรณ์ emulator รายงาน คัดจาก `adb logcat` โดยไม่แก้ข้อความ

initState เกิดเมื่อสร้าง State ของ Detail, onPause เกิดเมื่อ Android ส่งแอปไปเบื้องหลัง และ dispose เกิดหลัง pop ถอด Detail ออกจากต้นไม้ widget การกลับเข้าแอปในรอบนี้ไม่สร้าง initState ใหม่ เพราะ Detail เดิมยังอยู่ และการเปิด Detail ทับ Home เป็นการเปลี่ยน route ไม่ใช่การ pause ทั้งแอป ในแอปจริงควรบันทึกร่างที่กำลังพิมพ์ สถานะงาน และตำแหน่งที่ใช้งานลงที่เก็บถาวร โดยเก็บเมื่อข้อมูลเปลี่ยนด้วย เพราะระบบอาจปิดแอปโดยไม่เรียกทุก callback โค้ดแล็บนี้เพียงพิมพ์ log และ dispose listener จึงรักษาลิสต์ได้ขณะกลับ route ในรอบการรันเดียว แต่ยังไม่เก็บข้อมูลข้ามการปิดแอป

## ตารางทดสอบ

ทดสอบวันที่ 11 ธันวาคม 2026 โดย Codex ช่วยรัน Flutter และควบคุม Android emulator จริง; ผลด้านล่างไม่ได้อ้างว่าเป็นการทดสอบด้วยมือโดยนักศึกษา

| ประเภท | input หรือการกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| Normal | + → พิมพ์ Lab report → Enter | เพิ่มแถว Lab report สถานะ Open | ผ่าน: กลับ Home มี Read T4 notes และ Lab report; Lab report เป็น Open |
| Boundary | + → พิมพ์ช่องว่าง 3 ตัว → Enter | อยู่หน้า Add ไม่เพิ่มรายการ | ผ่าน: ยังอยู่ Add; กลับ Home แล้วมี 2 แถวเท่าเดิม |
| Failure | + → กดลูกศร back โดยไม่พิมพ์ | กลับ Home ลิสต์ไม่เปลี่ยน ไม่ crash | ผ่าน: Read T4 notes ยังคง Done และ Lab report ยังคง Open ไม่มีแถวเพิ่ม |
| Normal | แตะ Read T4 notes → Mark done | แถวนั้นแสดง Done | ผ่าน: Read T4 notes เปลี่ยนจาก Open เป็น Done ตามภาพ S1 |
| Failure | แตะ Lab report → back โดยไม่กด Mark done | สถานะเดิมไม่เปลี่ยน | ผ่าน: กลับ Home แล้ว Lab report ยังเป็น Open |
| Lifecycle | เปิด Lab report → Android Home → รอ → กลับเข้าแอป → back | initState → paused → dispose | ผ่าน: พบลำดับจริงตาม log ใน Q3; ลิสต์ไม่หาย |

ชุดทดสอบ `flutter test --reporter expanded` ของ starter เปิดครบทั้ง 7 กรณีแล้ว ผล `+7: All tests passed!` รวม start, เพิ่ม, ช่องว่าง, ยกเลิก Add, Mark done, ยกเลิก Detail และ lifecycle (กรณี lifecycle ใน widget test จำลองสถานะ; log Q3 ด้านบนมาจาก Android จริง) Android debug APK build และติดตั้งสำเร็จ ตัวตรวจ `flutter analyze` พบ info 5 รายการเรื่อง `material.dart` deprecated บน Flutter 3.50.0 แต่ไม่มี error/warning; คง import ตามสไลด์และ starter ไว้

## หลักฐานภาพ

| ไฟล์ | สิ่งที่แสดง |
|---|---|
| 67115618_L4_S1.png | Home มี 2 tasks: Read T4 notes เป็น Done และ Lab report เป็น Open |
| 67115618_L4_S2.png | Add พิมพ์ Buy milk แล้ว ยังไม่ส่ง |
| 67115618_L4_S3.png | Detail ของ Read T4 notes พร้อมปุ่ม Mark done |
| 67115618_L4_S4.png | แผนผังที่สร้างจากโค้ดจริง มี story และข้อมูลบนลูกศรทุกเส้น |

S1–S3 เป็นภาพหน้าจอจากแอป Flutter บน Android emulator ไม่ใช่ภาพตัวอย่างที่นำมาแก้รหัส

## การใช้ AI

ใช้ OpenAI Codex ช่วยอ่านสไลด์และ starter, เติมโค้ดตาม Step 1–8, รันทดสอบ, ตรวจปัญหา build ของเครื่อง, ควบคุม emulator เพื่อเก็บภาพและ log จริง, สร้างแผนผัง navigation และร่างคำตอบนี้ ไม่ได้เขียนว่าไม่ใช้ AI และไม่ได้อ้างว่านักศึกษาเขียนหรือทดสอบทั้งหมดด้วยตนเอง นักศึกษาต้องอ่าน ตรวจแก้คำอธิบายให้ตรงกับความเข้าใจของตน และอธิบาย push/pop, nullable result, mounted, setState และ lifecycle ได้ก่อนส่ง
