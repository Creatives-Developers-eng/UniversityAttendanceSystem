# خطة التنفيذ للمهمة 06 | PLAN.md
## واجهات المندوب وهيكل الجلسة (Delegate UI & Session Shell)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء نماذج بيانات جلسات المندوب وكشوفات الطلاب:
   - [`session_roster_item.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/models/session_roster_item.dart): نموذج بيانات الطالب في كشف الجلسة مع حالة الحضور وطريقة التسجيل وتوقيت الدخول.
   - [`delegate_session_model.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/models/delegate_session_model.dart): نموذج بيانات الجلسة الأكاديمية وحالاتها (`Created`, `Open`, `Locked`, `Closed`) وإحصائيات الحضور المباشر.
2. بناء خدمة المندوب [`delegate_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/services/delegate_service.dart) لإدارة بدء وإغلاق وتعديل جلسات الحضور.
3. بناء المكونات التفاعلية المخصصة:
   - [`delegate_session_card.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/widgets/delegate_session_card.dart): بطاقة الجلسة مع مؤشر الحالة والعداد التفاعلي.
   - [`roster_student_tile.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/widgets/roster_student_tile.dart): بطاقة الطالب في الكشف مع إمكانية التعديل اليدوي السريع.
4. بناء الشاشات التفاعلية:
   - [`delegate_dashboard_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/screens/delegate_dashboard_view.dart): لوحة تحكم المندوب واستعراض جدول اليوم والجلسات المعلقة.
   - [`live_session_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/screens/live_session_view.dart): شاشة المتابعة الحية للجلسة الجارية (Live Attendance Feed & Session Controls).
   - [`delegate_attendance_sheet.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/screens/delegate_attendance_sheet.dart): كشف الحضور التفاعلي والتحضير اليدوي الاستثنائي.
   - [`delegate_home_screen.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/delegate/screens/delegate_home_screen.dart): البوابة الشاملة للمندوب المعتمد.
5. كتابة اختبارات شاملة في [`delegate_app_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/delegate_app_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/delegate/`

```text
mobile_app/lib/delegate/
├── models/
│   ├── session_roster_item.dart
│   └── delegate_session_model.dart
├── services/
│   └── delegate_service.dart
├── widgets/
│   ├── delegate_session_card.dart
│   └── roster_student_tile.dart
└── screens/
    ├── delegate_home_screen.dart
    ├── delegate_dashboard_view.dart
    ├── live_session_view.dart
    └── delegate_attendance_sheet.dart
```

---

## 3. خطة التحقق والاختبار
- اختبار دورة حياة الجلسة (`Created` -> `Open` -> `Locked` -> `Closed`).
- اختبار التعديل اليدوي لحضور الطلاب (Manual Override).
- اختبار التبديل السلس بين شاشات المندوب عبر شريط التنقل السفلي.
- التأكد من مطابقة نظام التصميم `UI_UX_SYSTEM.md` وتوفير الحالات الخمس وخلو الواجهات من الإيموجي.
