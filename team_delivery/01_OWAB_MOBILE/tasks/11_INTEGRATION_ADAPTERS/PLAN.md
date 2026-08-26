# خطة التنفيذ للمهمة 11 | PLAN.md
## تجهيز نقاط الربط والتكامل (Integration Points & Adapters)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء الواجهة التجريدية لمحرك البصمة [`biometric_adapter_bridge.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/app/integration/biometric_adapter_bridge.dart):
   - تعريف العقد التجريدي `IBiometricIntegrationAdapter` لدمج مخرجات محمد العواضي (محرك البصمة).
   - تعريف نماذج نتيجة البصمة `BiometricScanResult` ونوع البصمة `BiometricType`.
   - إنشاء محول وهمي `MockBiometricAdapter` للاختبار والتطوير بمعزل.
2. بناء الواجهة التجريدية للخادم المحلي [`local_server_adapter_bridge.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/app/integration/local_server_adapter_bridge.dart):
   - تعريف العقد التجريدي `ILocalServerIntegrationAdapter` لدمج مخرجات محمد العيدروس (الخادم المحلي).
   - تعريف نموذج حالة الخادم `LocalServerStatus` ونموذج اكتشاف الجهاز `DiscoveredDevice`.
   - إنشاء محول وهمي `MockLocalServerAdapter` للاختبار والتطوير بمعزل.
3. بناء سجل تهيئة المحولات [`integration_registry.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/app/integration/integration_registry.dart):
   - `IntegrationRegistry` لتسجيل واسترجاع المحولات مع دعم الاستبدال الساخن (Hot-Swap).
4. كتابة اختبارات شاملة في [`integration_adapters_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/integration_adapters_test.dart).

---

## 2. هيكل الملفات المستهدف

```text
mobile_app/lib/app/integration/
├── biometric_adapter_bridge.dart       # واجهة تكامل محرك البصمة (العواضي)
├── local_server_adapter_bridge.dart    # واجهة تكامل الخادم المحلي (العيدروس)
└── integration_registry.dart           # سجل تهيئة واسترجاع المحولات
```

---

## 3. خطة التحقق والاختبار
- اختبار عقد الواجهة التجريدية للبصمة والمحول الوهمي.
- اختبار عقد الواجهة التجريدية للخادم المحلي والمحول الوهمي.
- اختبار تسجيل واسترجاع المحولات من IntegrationRegistry.
- التحقق من عدم المساس بمجلدات الزملاء (biometric/ و local_server/).
