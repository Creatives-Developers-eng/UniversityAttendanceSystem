# خطة التنفيذ للمهمة 03 | PLAN.md
## تأسيس طبقة التخزين المحلي الآمن (Local & Secure Storage)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء مفاتيح التخزين الموحدة الثابتة [`storage_keys.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/storage/storage_keys.dart).
2. بناء خدمة التخزين الآمن المشفر بنظام التشغيل [`secure_storage_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/storage/secure_storage_service.dart) لحفظ مفاتيح التشفير وتوكنات المصادقة (JWT Access & Refresh Tokens).
3. بناء خدمة التفضيلات المحلية [`local_preferences_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/storage/local_preferences_service.dart) للإعدادات وحالة الواجهات واللغة.
4. توفير واجهة موحدة قوية النوع [`app_storage.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/storage/app_storage.dart) لتسهيل إدارة واسترجاع الجلسة وحالة ربط الجهاز.
5. ربط خدمة التفعيل [`device_binding_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/authentication/services/device_binding_service.dart) بطبقة التخزين لحفظ الجلسة واسترجاعها تلقائياً عند إعادة فتح التطبيق.
6. كتابة اختبارات الوحدة الشاملة في [`secure_storage_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/secure_storage_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/core/storage/`

```text
mobile_app/lib/core/storage/
├── storage_keys.dart             # المفاتيح الثابتة المشفرة والعادية
├── secure_storage_service.dart    # واجهة وخدمة التخزين الآمن المشفر (KeyStore / Keychain)
├── local_preferences_service.dart # خدمة التفضيلات والإعدادات العامة
└── app_storage.dart               # الواجهة الموحدة الشاملة (Storage Facade)
```

---

## 3. خطة الاختبار والتحقق
- اختبار حفظ وقراءة وحذف المفاتيح الحساسة في `SecureStorageService`.
- اختبار حفظ واسترجاع وتفريغ الجلسة `UserSession` عبر `AppStorage`.
- اختبار فحص واسترجاع حالة تفعيل الجهاز `isDeviceActivated`.
- اختبار الأمان والتحقق من عدم تسريب المفاتيح بنسبة 100%.
