# خطة التنفيذ للمهمة 07 | PLAN.md
## واجهات الأستاذ العملي (Practical Teacher UI)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء نماذج بيانات مجموعات وتجارب المعمل العملي:
   - [`lab_group_model.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/models/lab_group_model.dart): نموذج بيانات مجموعة ومختبر المعمل العملي (Lab Group / Section).
   - [`lab_attendance_record.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/models/lab_attendance_record.dart): نموذج جلسة المعمل وسجل الحضور والتقييم العملي للتجربة.
2. بناء خدمة الأستاذ العملي [`practical_teacher_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/services/practical_teacher_service.dart) لإدارة المجموعات، التجارب، واعتماد الاستثناءات والأعذار.
3. بناء المكونات التفاعلية المخصصة:
   - [`lab_group_card.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/widgets/lab_group_card.dart): بطاقة مجموعة المعمل ورقم الشعبة وزر بدء الجلسة المعملية.
   - [`lab_attendance_table.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/widgets/lab_attendance_table.dart): جدول/عناصر الطلاب في المعمل مع التقييم ورصد الحضور.
4. بناء الشاشات التفاعلية:
   - [`practical_dashboard_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/screens/practical_dashboard_view.dart): لوحة تحكم أستاذ المعمل وجلسات المعامل اليومية.
   - [`lab_groups_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/screens/lab_groups_view.dart): استعراض كافة مجموعات المعامل وإحصائيات التجارب.
   - [`lab_session_attendance_screen.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/screens/lab_session_attendance_screen.dart): شاشة رصد وتحضير تجربة المعمل واعتماد الأعذار.
   - [`practical_teacher_home_screen.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/practical_teacher/screens/practical_teacher_home_screen.dart): البوابة الشاملة لأستاذ العملي.
5. كتابة اختبارات شاملة في [`practical_teacher_app_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/practical_teacher_app_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/practical_teacher/`

```text
mobile_app/lib/practical_teacher/
├── models/
│   ├── lab_group_model.dart
│   └── lab_attendance_record.dart
├── services/
│   └── practical_teacher_service.dart
├── widgets/
│   ├── lab_group_card.dart
│   └── lab_attendance_table.dart
└── screens/
    ├── practical_teacher_home_screen.dart
    ├── practical_dashboard_view.dart
    ├── lab_groups_view.dart
    └── lab_session_attendance_screen.dart
```

---

## 3. خطة التحقق والاختبار
- اختبار حسابات ونماذج مجموعات المعامل `LabGroupModel`.
- اختبار رصد تقييم وحضور الطلاب في التجارب المعملية.
- اختبار التنقل التفاعلي بين أقسام بوابة أستاذ المعمل.
- التحقق من تطبيق نظام التصميم `UI_UX_SYSTEM.md` وتوفير الحالات الخمس وخلو الواجهات من الإيموجي.
