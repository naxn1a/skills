---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

บริษัท logistics ของเรามีระบบ tracking พัสดุ เขียนด้วย .NET Framework 4.8 + SQL Server 2014 รันบน server on-prem 2 เครื่องในออฟฟิศ (web 1 เครื่อง, DB 1 เครื่อง) วันละประมาณ 80,000 พัสดุ ลูกค้าและ partner ยิง API tracking ประมาณ 2 ล้านครั้งต่อวัน DB ตอนนี้ 1.2 TB โตเดือนละ ~40 GB SQL Server 2014 หมด support แล้ว ผู้บริหารอยากย้ายขึ้น cloud ให้เสร็จภายใน 6 เดือน ทีม dev มี 4 คน ไม่เคยใช้ cloud มาก่อน ช่วยวางแผน migration และประเมินค่าใช้จ่ายให้หน่อย
