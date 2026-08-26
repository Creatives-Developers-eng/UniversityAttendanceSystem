# خطة التنفيذ للمهمة 10 | PLAN.md
## واجهة طابور المزامنة (Sync Queue Interface Boundary)
### نظام الحضور الجامعي الذكي (University Attendance System)
### المطور: أواب النزيلي / قائد المشروع (01_OWAB_MOBILE)

---

## 1. أهداف المهمة (Task Objectives)
1. بناء حالات المزامنة [`sync_status.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/sync/sync_status.dart) (`pending`, `syncing`, `synced`, `failed`, `conflict`).
2. بناء كائنات نقل بيانات المزامنة المطابقة لـ `API_SPECIFICATION.md` (قسم 11.8):
   - [`sync_payload_dto.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/sync/sync_payload_dto.dart):
     - `AttendanceSyncItem`: سجل الحضور الفردي مع البصمة والطريقة والتوقيت.
     - `SyncBatchPayloadDto`: دفعة المزامنة المجمعة مع الـ Checksum ومعرف الجهاز.
     - `SyncBatchResultDto`: استجابة الخادم المركزي لحالة الدفعة والتعارضات.
3. بناء واجهة طابور المزامنة التجريدية [`sync_queue_interface.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/sync/sync_queue_interface.dart) (`ISyncQueue`).
4. بناء المحرك الفعلي لطابور المزامنة [`sync_queue_service.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/lib/core/sync/sync_queue_service.dart) مع دعم التجميع بالدفعات (Batching) وإعادة المحاولة.
5. كتابة اختبارات الوحدة الشاملة في [`sync_queue_test.dart`](file:///e:/Antigravity%20%20%20program/UniversityAttendanceSystem/mobile_app/test/sync_queue_test.dart).

---

## 2. هيكل الملفات المستهدف في `mobile_app/lib/core/sync/`

```text
mobile_app/lib/core/sync/
├── sync_status.dart           # حالات المزامنة (pending, syncing, synced, failed, conflict)
├── sync_payload_dto.dart      # نماذج الدفعات وعقود البيانات (DTOs)
├── sync_queue_interface.dart  # الواجهة التجريدية لطابور المزامنة ISyncQueue
└── sync_queue_service.dart    # المحرك التشغيلي لطابور المزامنة المحلي
```

---

## 3. خطة التحقق والاختبار
- اختبار إدراج السجلات الفردية في الطابور `enqueue`.
- اختبار تجميع الدفعات `prepareNextBatch` والـ Checksum.
- اختبار تحديث حالة الدفعة (`markBatchSynced`, `markBatchFailed`).
- اختبار حساب عدد العمليات المعلقة واستجابة الخادم التوافقية مع `API_SPECIFICATION.md`.
