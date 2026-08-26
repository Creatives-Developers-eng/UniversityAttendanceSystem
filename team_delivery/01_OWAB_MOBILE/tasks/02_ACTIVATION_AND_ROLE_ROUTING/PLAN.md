# خطة التنفيذ للمهمة 02 | PLAN.md
## مسار التفعيل والتوجيه بحسب الدور (Activation & Role Routing)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء نماذج البيانات (`DeviceState`, `UserRole`, `DeviceActivationDto`, `UserSession`).
2. بناء خدمة ربط وتوثيق الجهاز (`DeviceBindingService`) للتعامل مع التحقق من رمز التفعيل وبصمة الجهاز الرقمية.
3. بناء حارس الأدوار والتوجيه (`RoleGuard`) لحماية مسارات التطبيق وتوجيه كل مستخدم لواجهته المعتمدة فور التفعيل.
4. تحديث شاشة التفعيل [`activation_screen.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/authentication/screens/activation_screen.dart) لربطها بالخدمة والتوجيه المباشر.
5. كتابة اختبارات الوحدة والتدفق لضمان تغطية حالات النجاح والفشل والتحقق من الأدوار بنسبة 100%.

---

## 2. هيكل الملفات المستهدف في `mobile_app/`

```text
mobile_app/lib/authentication/
├── models/
│   ├── device_state.dart            # حالات الجهاز (Unregistered, PendingVerification, Bound, Revoked)
│   ├── user_role.dart               # أدوار المستخدمين الرسمية (Student, Delegate, Teachers)
│   ├── device_activation_dto.dart   # كائن نقل بيانات التفعيل
│   └── user_session.dart            # جلسة المستخدم ومعلومات الحساب المحلي
├── services/
│   └── device_binding_service.dart  # معالجة منطق التفعيل وتخزين الشهادة
├── guards/
│   └── role_guard.dart              # حارس الصلاحيات والتوجيه التلقائي
└── screens/
    └── activation_screen.dart       # شاشة التفعيل التفاعلية
```

---

## 3. مصفوفة التحقق والاختبار (Testing Plan)
- اختبار تحولات حالات الجهاز وفق `SYSTEM_STATES.md`.
- اختبار قبول وتنسيق كائن `DeviceActivationDto`.
- اختبار حارس المسارات `RoleGuard` والتوجيه الصحيح لكل دور.
- اختبار منع المستخدم غير الموثق من الدخول للداشبورد.
