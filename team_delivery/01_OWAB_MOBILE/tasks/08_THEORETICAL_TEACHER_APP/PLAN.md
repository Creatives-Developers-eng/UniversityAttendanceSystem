# خطة التنفيذ للمهمة 08 | PLAN.md
## واجهات الأستاذ النظري (Theoretical Teacher UI)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء نماذج بيانات المقررات النظرية وإحصائيات الحرمان:
   - [`theoretical_course_model.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/models/theoretical_course_model.dart): نموذج بيانات المقرر النظري والشعبة ومعدل الحضور وعدد الطلاب المحرومين.
   - [`deprivation_student_report.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/models/deprivation_student_report.dart): نموذج تقرير الطالب وحالة الإنذار بالحرمان الأكاديمي.
2. بناء خدمة الأستاذ النظري [`theoretical_teacher_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/services/theoretical_teacher_service.dart) لإدارة المقررات النظرية، استخراج قوائم الحرمان، وحساب المتوسطات البيانية.
3. بناء المكونات التفاعلية والرسومية المخصصة:
   - [`theoretical_course_card.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/widgets/theoretical_course_card.dart): بطاقة المقرر النظري مع شريط التقدم وشارات الحرمان.
   - [`deprivation_student_tile.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/widgets/deprivation_student_tile.dart): عنصر الطالب المعرض للحرمان مع نسبة الغياب وشارة الإنذار.
   - [`attendance_statistics_chart.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/widgets/attendance_statistics_chart.dart): مؤشر بياني تفاعلي لتوزيع الحضور (آمن / تنبيه / حرمان).
4. بناء الشاشات التفاعلية:
   - [`theoretical_dashboard_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/screens/theoretical_dashboard_view.dart): لوحة تحكم أستاذ النظري والمقررات المكلف بها.
   - [`theory_reports_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/screens/theory_reports_view.dart): تقارير الحضور الإحصائية التفصيلية.
   - [`deprivation_list_screen.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/screens/deprivation_list_screen.dart): قائمة الطلاب المحرومين والمهددين بالحرمان.
   - [`theoretical_teacher_home_screen.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/theoretical_teacher/screens/theoretical_teacher_home_screen.dart): البوابة الشاملة لأستاذ النظري.
5. كتابة اختبارات شاملة في [`theoretical_teacher_app_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/theoretical_teacher_app_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/theoretical_teacher/`

```text
mobile_app/lib/theoretical_teacher/
├── models/
│   ├── theoretical_course_model.dart
│   └── deprivation_student_report.dart
├── services/
│   └── theoretical_teacher_service.dart
├── widgets/
│   ├── theoretical_course_card.dart
│   ├── deprivation_student_tile.dart
│   └── attendance_statistics_chart.dart
└── screens/
    ├── theoretical_teacher_home_screen.dart
    ├── theoretical_dashboard_view.dart
    ├── theory_reports_view.dart
    └── deprivation_list_screen.dart
```

---

## 3. خطة التحقق والاختبار
- اختبار حسابات نسب الحرمان والإنذار وفق لائحة شؤون الطلاب (15% تنبيه / 20% حرمان).
- اختبار استخراج وتصفية قوائم الطلاب المحرومين حسب المقرر.
- اختبار التنقل التفاعلي بين الأقسام الأربعة لبوابة أستاذ النظري.
- التحقق من تطبيق نظام التصميم `UI_UX_SYSTEM.md` وتوفير الحالات الخمس وخلو الواجهات من الإيموجي.
