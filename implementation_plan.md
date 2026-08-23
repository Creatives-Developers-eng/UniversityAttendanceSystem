# خطة تنفيذ المهمة 01: دراسة محركات البصمة الحيوية وبصمة العين (Engine Research & Decision)

## 1. سياق وهدف المهمة
توثيق الدراسة الهندسية الشاملة واختيار محرك المعالجة الحيوية وبصمة العين والوجه الملائم لبيئة الهاتف المحمول، بما يحقق استجابة سريعة ($<500\text{ms}$)، واستهلاكاً منخفضاً للبطارية والذاكرة، والتزاماً تاماً ببروتوكول البصمة ودستور المشروع.

---

## 2. الملفات المستهدفة بالإنشاء والتعديل

### الملفات الجديدة [NEW]:
- `mobile_app/lib/biometric/docs/ENGINE_SELECTION_REPORT.md`: التقرير الهندسي الشامل لتقييم ومقارنة محركات البصمة واعتماد `EngineSelectionDecision`.

---

## 3. محتويات التقرير الهندسي المعتمد (ENGINE_SELECTION_REPORT.md)

1. **الملخص التنفيذي (Executive Summary):** أهداف المعالجة المحلية (100% Offline On-Device) وحدود العمل.
2. **مصفوفة تقييم ومقارنة المحركات الحيوية (Evaluation Matrix):**
   - مقارنة تفصيلية بين الخيارات المتاحة في Flutter/Mobile:
     - MediaPipe Face Mesh & Iris Tracking
     - MobileFaceNet / TFLite Embeddings Engine
     - OS Native Biometrics (BiometricPrompt / LocalAuthentication)
     - Dlib / C++ Native Engines
   - معايير التقييم: الدقة (Accuracy)، زمن الاستجابة (Latency)، حجم النموذج (Model Size)، استهلاك الذاكرة والبطارية، والاستقلالية والعمل دون إنترنت.
3. **القرار الفني المعتمد (`EngineSelectionDecision`):**
   - اختيار معمارية هجينة خفيفة تجمع بين:
     - استخراج معالم العين والوجه (Landmark Extraction) بنماذج مدمجة خفيفة ($<10\text{MB}$).
     - توليد متجهات التضمين أحادية الاتجاه (128-d or 512-d Feature Vectors).
     - تجزئة ومطابقة تشفيرية بـ `AES-256-GCM` و `SHA-256`.
4. **مواءمة خط الأنابيب الخماسي مع البروتوكول:**
   - `capture` ➔ `qualityCheck` ➔ `generateTemplate` ➔ `compare` ➔ `verify`.
5. **تحليل الأداء والذاكرة:**
   - تحقيق زمن استجابة كامل أقل من 500ms.
   - تصفير الذاكرة الفوري للصور الخام (Zero Raw Image Persistence).
6. **الالتزام بالقواعد الدستورية:**
   - تطبيق عتبة القبول القابلة للتهيئة (`configurable_threshold`).
   - حظر تسجيل الغياب التلقائي وتفعيل المسار البديل (Dynamic QR / Manual Attendance).

---

## 4. خطة التحقق والضمان (Verification Plan)
- فحص بنية الملفات ومطابقة مسار `mobile_app/lib/biometric/docs/ENGINE_SELECTION_REPORT.md`.
- مطابقة محتويات التقرير مع متطلبات فحص `02_TEST.md` والمراجعة السحابية `03_CLOUD_REVIEW.md`.
- التأكد من عدم المساس بأي ملف خارج نطاق المطور.
