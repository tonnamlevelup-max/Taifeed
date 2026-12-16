# Taifeed — v0.1.0 (Phase 1)

แอปวิดีโอสั้นแนวตั้ง (iOS, SwiftUI) · ใช้ XcodeGen + GitHub Actions · ไม่ต้องใช้ Mac

## เฟส 1 มีอะไรบ้าง
- หน้า For You: ปัดขึ้นลงทีละคลิป เต็มจอ เล่นอัตโนมัติ วนซ้ำ โหลดคลิปถัดไปล่วงหน้า (2 คลิปข้างหน้า)
  แตะ = หยุด/เล่น · แตะสองครั้ง = หัวใจ (มีแอนิเมชัน) · แท็บ Following / For You
- ปุ่มด้านขวา: โปรไฟล์ + ปุ่มติดตาม, ไลก์, คอมเมนต์, บันทึก, แชร์, แผ่นเสียงหมุน
- ด้านล่าง: ชื่อผู้ใช้, แคปชัน (#แฮชแท็ก @mention ตัวหนา, กด "more" ขยาย), ชื่อเพลงเลื่อนวิ่ง
- คอมเมนต์: sheet ครึ่งจอ (ลากขึ้นเต็มจอได้) ตอบกลับ ไลก์คอมเมนต์ พิมพ์คอมเมนต์ใหม่ (เก็บในเครื่องชั่วคราว)
- แถบล่าง 5 ปุ่ม: Home, Discover, +, Inbox, Profile (Discover / Inbox / + เป็นหน้า "เร็วๆ นี้")
- โปรไฟล์ของฉัน: รูป ชื่อ bio ตัวเลข ตาราง 3 คอลัมน์ แก้ไขโปรไฟล์ได้ (เก็บในเครื่อง) · ตั้งค่า > เปลี่ยนภาษา English / ไทย
- กดรูปครีเอเตอร์ในฟีด = เปิดโปรไฟล์ของเขา
- ข้อมูลทั้งหมดเป็นข้อมูลตัวอย่าง คลิปมาจาก Google sample bucket (เป็นคลิปแนวนอน แอปจึง crop ให้เต็มจอ — ปรับได้ที่ `AppConfig.fillLandscapeVideos` ใน `Core/Theme.swift`)
- เปลี่ยนคลิปตัวอย่างได้ที่ `Core/SampleData.swift` (ใส่ URL .mp4 อะไรก็ได้)

## วิธี build (ครั้งแรก)
1. สร้าง repo ใหม่บน GitHub แล้วอัปโหลดไฟล์ทั้งหมดในโฟลเดอร์นี้ขึ้นไป (รวมโฟลเดอร์ `.github`) ที่สาขา `main`
   (บน Windows โฟลเดอร์ `.github` อาจถูกซ่อน เปิด "แสดงไฟล์ที่ซ่อน" ใน File Explorer)
2. แท็บ **Actions** > **Build IPA (unsigned)** > Run workflow รอจนเสร็จ
3. ดาวน์โหลด artifact `Taifeed-ipa` > แตก zip จะได้ `Taifeed.ipa`
4. เปิด Sideloadly > ลาก IPA เข้าไป > ใส่ Apple ID ฟรี > Start (ต้องต่ออายุทุก 7 วัน)

## ทดสอบเร็วผ่านเว็บ (Appetize)
1. สมัคร appetize.io > สร้าง API token
2. GitHub repo > Settings > Secrets and variables > Actions > New repository secret ชื่อ `APPETIZE_TOKEN`
3. Actions > **Preview on Appetize (Simulator)** > Run workflow
4. ดูผลลัพธ์ในส่วน Summary ของ run (มี `publicKey` และ URL ของแอป)
5. (ไม่บังคับ) เพื่ออัปเดตแอปเดิมแทนการสร้างใหม่ทุกครั้ง: Settings > Variables > สร้างตัวแปร `APPETIZE_PUBLIC_KEY` ใส่ publicKey ที่ได้

## หมายเหตุ
- Bundle ID คือ `com.taifeed.app` (Sideloadly จะเติมท้ายให้อัตโนมัติเมื่อใช้ Apple ID ฟรี)
- ข้อความในแอปอยู่ที่ `Core/Localization.swift` (enum `S`, ถ้า key ซ้ำจะ error ตอน compile)
- API key / token ทุกตัวในเฟสต่อไปจะเก็บใน Keychain ไม่ฝังในโค้ด
