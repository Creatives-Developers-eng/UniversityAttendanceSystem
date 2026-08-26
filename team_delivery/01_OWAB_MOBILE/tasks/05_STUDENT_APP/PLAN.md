# خطة التنفيذ للمهمة 05 | PLAN.md
## واجهات الطالب الشاملة (Student UI Dashboard, Courses, History, Profile)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء نماذج بيانات الطالب الأكاديمية:
   - [`course_attendance_summary.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/models/course_attendance_summary.dart): ملخص الحضور والغياب ونسب الحرمان لكل مقرر.
   - [`attendance_history_item.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/models/attendance_history_item.dart): سجل تفصيلي لكل محاضرة محظورة/مسجلة.
   - [`student_profile.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/models/student_profile.dart): بيانات الطالب والبطاقة الجامعية والجهاز الموثق.
2. بناء خدمة الطالب الأكاديمية [`student_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/services/student_service.dart) لجلب وحساب نسب الحضور والإنذارات الأكاديمية.
3. بناء المكونات التصميمية المخصصة:
   - [`course_card.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/widgets/course_card.dart): بطاقة المقرر ونسبة الحضور ومؤشر الإنذار بالحرمان.
   - [`attendance_history_tile.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/widgets/attendance_history_tile.dart): عنصر سجل المحاضرة مع شارة الحالة وأسلوب التحضير (QR / Biometric / Manual).
4. بناء الشاشات التفاعلية الرئيسية:
   - [`student_home_screen.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/screens/student_home_screen.dart): الشاشة الجامعة المزودة بـ BottomNavigationBar للتنقل بين الأقسام الأربعة (الرئيسية، المقررات، سجل الحضور، الملف الشخصي).
   - [`courses_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/screens/courses_view.dart): قائمة المقررات التفصيلية.
   - [`attendance_history_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/screens/attendance_history_view.dart): سجل الحضور الزمني مع فلاتر الحالة.
   - [`student_profile_view.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/student/screens/student_profile_view.dart): البطاقة الجامعية وتفاصيل الجهاز الموثق.
5. كتابة اختبارات شاملة في [`student_app_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/student_app_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/student/`

```text
mobile_app/lib/student/
├── models/
│   ├── course_attendance_summary.dart
│   ├── attendance_history_item.dart
│   └── student_profile.dart
├── services/
│   └── student_service.dart
├── widgets/
│   ├── course_card.dart
│   └── attendance_history_tile.dart
└── screens/
    ├── student_home_screen.dart
    ├── courses_view.dart
    ├── attendance_history_view.dart
    └── student_profile_view.dart
```

---

## 3. خطة التحقق والاختبار
- اختبار حساب نسب الحضور ومؤشرات الإنذار بالحرمان (Deprivation Warnings).
- اختبار استجابة الفلاتر في سجل الحضور (الكل، حاضر، غائب، معذور).
- اختبار التبديل السلس بين شاشات الطالب عبر شريط التنقل السفلي.
- التأكد من تطبيق نظام التصميم وخلو الواجهات تماماً من الإيموجي.
