# خطة التنفيذ للمهمة 09 | PLAN.md
## حدود العمل دون اتصال (Offline-First Boundaries & Local Cache)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء خدمة فحص ومراقبة الاتصال بالشبكة [`connectivity_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/offline/connectivity_service.dart) لإشعار الواجهات بحالة الإنترنت والشبكة المحلية (Online / Offline).
2. بناء سياسات التخزين المؤقت [`cache_policy.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/offline/cache_policy.dart) (`cacheFirst`, `networkFirst`, `cacheOnly`, `networkOnly`).
3. بناء مدير التخزين المؤقت المحلي [`offline_cache_manager.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/offline/offline_cache_manager.dart) لدعم حفظ البيانات مع فترات الصلاحية (TTL) والاسترجاع الفوري عند انقطاع التغطية.
4. بناء شريط التنبيه بوضع عدم الاتصال [`offline_banner.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/offline/offline_banner.dart).
5. كتابة اختبارات الوحدة الشاملة في [`offline_cache_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/offline_cache_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/core/offline/`

```text
mobile_app/lib/core/offline/
├── connectivity_service.dart    # فحص ومراقبة حالة الشبكة (Online / Offline)
├── cache_policy.dart            # سياسات إدارة واسترجاع الكاش
├── offline_cache_manager.dart   # محرك التخزين المؤقت المحلي مع الـ TTL
└── offline_banner.dart          # ودجت شريط التنبيه بوضع عدم الاتصال
```

---

## 3. خطة التحقق والاختبار
- اختبار تخزين واسترجاع البيانات محلياً مع احترام فترات الصلاحية (TTL Expiration).
- اختبار التبديل التلقائي لبيانات الكاش عند تعطل الشبكة (Network Fallback).
- اختبار مراقبة ودفق حالة الاتصال في `ConnectivityService`.
- اختبار عرض شريط التنبيه `OfflineBanner` عند انقطاع الإنترنت.
