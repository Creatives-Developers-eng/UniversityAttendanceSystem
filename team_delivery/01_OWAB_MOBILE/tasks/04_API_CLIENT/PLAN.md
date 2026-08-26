# خطة التنفيذ للمهمة 04 | PLAN.md
## عميل REST API والـ Interceptors (API Client & Auth Interceptors)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء ثوابت نقاط النهاية المركزية [`api_endpoints.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/network/api_endpoints.dart) المطابقة لـ `API_SPECIFICATION.md` مع مسار البادئة الموحد `/api/v1/`.
2. بناء كلاسات معالجة واستثناءات الشبكة القياسية [`api_error.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/network/api_error.dart) التي تترجم رموز الـ HTTP (400, 401, 403, 404, 409, 500) إلى رسائل عربية واضحة ونظيفة.
3. بناء معترض التوثيق والمصادقة [`auth_interceptor.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/network/auth_interceptor.dart) لحقن توكن `Bearer` تلقائياً وإدارة التجديد التلقائي عند انتهاء الجلسة (401 Refresh Flow).
4. بناء عميل الـ HTTP الموحد [`api_client.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/network/api_client.dart) لتوفير دوال `get`, `post`, `patch`, `put`, `delete` مع مهل زمنية (Timeouts) ومعالجة أخطاء منضبطة.
5. كتابة اختبارات الوحدة الشاملة في [`api_client_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/api_client_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/core/network/`

```text
mobile_app/lib/core/network/
├── api_endpoints.dart       # نقاط النهاية المركزية والمسار الموحد /api/v1/
├── api_error.dart           # كلاسات NetworkException ومعالجة الأخطاء المعيارية
├── auth_interceptor.dart    # معترض حقن التوكن وتجديد الـ JWT
└── api_client.dart          # عميل HTTP الموحد للمنظومة
```

---

## 3. خطة الاختبار والتحقق
- اختبار اكتمال ومطابقة كافة مسارات `ApiEndpoints` لـ `API_SPECIFICATION.md`.
- اختبار تحويل رموز الـ HTTP المختلفة إلى رسائل واستثناءات `ApiException` معبرة.
- اختبار معترض `AuthInterceptor` في حقن توكن الـ `Bearer` واستجابة الـ 401.
- اختبار عمليات الـ `get`, `post`, `patch` في `ApiClient` ومعالجة الاستجابات بنجاح وفشل.
