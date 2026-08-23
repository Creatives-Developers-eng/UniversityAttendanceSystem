# تقرير دراسة واختيار محركات البصمة الحيوية وبصمة العين | ENGINE_SELECTION_REPORT.md
## نظام الحضور الجامعي الذكي (University Attendance System)
### وحدة التحقق الحيوي: `mobile_app/lib/biometric/`
### المطور: محمد العواضي (`02_MOHAMMED_ALAWADI_BIOMETRIC`)

---

> [!IMPORTANT]
> **وثيقة القرار الفني والمعماري لاختيار محرك البصمة الحيوية (`EngineSelectionDecision`)**
> تفصّل هذه الوثيقة التقييم الهندسي والمقارنة التقنية بين خوارزميات ومحركات الرؤية الحاسوبية (Computer Vision) واستخراج المعالم الحيوية (Landmark Extraction) الملائمة لبيئة الهواتف الذكية (`Flutter Mobile App`)، مع الالتزام التام ببروتوكول البصمة ودستور المشروع.

---

## 1. الملخص التنفيذي وأهداف الدراسة (Executive Summary & Objectives)

تهدف هذه الدراسة الهندسية إلى تحديد واختيار أفضل بنية وخوارزميات معالجة حيوية لتحقيق الأهداف التالية:
1. **معالجة موضعية كاملة (100% On-Device Local Processing):** تنفيذ كافة مراحل الالتقاط، فحص الجودة، استخراج المعالم، والمطابقة محلياً على هاتف الطالب دون إرسال أي بايتات حيوية عبر الشبكة.
2. **استجابة فورية فائقة السرعة ($\text{Latency} < 500\text{ms}$):** إنهاء دورة التحقق من نهاية الالتقاط حتى إصدار النتيجة في أقل من نصف ثانية.
3. **استهلاك رشيد لموارد الهاتف (Low Memory & Battery Footprint):** العمل بكفاءة على هواتف الطلاب من الفئات الاقتصادية والمتوسطة مع حجم نموذج مدمج خفيف ($< 10\text{MB}$) واستخدام ذاكرة $< 50\text{MB}$.
4. **حماية الخصوصية والرياضيات أحادية الاتجاه (Non-Reversible Embeddings):** حظر تخزين الصور الخام (Zero Raw Image Storage)، وتوليد قوالب مشفرة بـ `AES-256-GCM` وتجزئة `SHA-256` يستحيل عكسها لاسترجاع الصورة الأصلية.
5. **الامتثال لبروتوكول ودستور المشروع:** الالتزام بخط الأنابيب الخماسي، عتبة المطابقة القابلة للتهيئة (`configurable_threshold`)، وحظر تسجيل الغياب التلقائي عند عدم المطابقة.

---

## 2. مصفوفة تقييم ومقارنة المحركات الحيوية (Biometric Engines Evaluation Matrix)

تمت دراسة وتقييم 4 خيارات هندسية رئيسية لمعالجة البصمة الحيوية وبصمة العين/الوجه على الهواتف الذكية:

| معيار التقييم | الخيار 1: MediaPipe Face Mesh & Iris | الخيار 2: MobileFaceNet / TFLite (المعتمد) | الخيار 3: Native OS Biometrics (Prompt) | الخيار 4: Dlib / OpenCV C++ Native |
| :--- | :--- | :--- | :--- | :--- |
| **طبيعة المعالجة** | استخراج 468 نقطة للوجه + 10 نقاط لبصمة العين | استخراج متجهات تضمين مدمجة (128-d Feature Vector) | التحقق الثنائي عبر مستشعر الهاتف (True/False) | استخراج المعالم عبر مكتبة C++ مدمجة |
| **التحكم بعتبة التماثل (`Similarity Score`)** | عالي (حساب مسافات رياضية مباشرة) | **ممتاز جداً** (حساب Cosine Similarity دقيق وقابل للتهيئة) | غير متاح (قرار مغلق من نظام التشغيل) | عالي (حساب Euclidean Distance) |
| **استخراج القوالب المشفرة (`BiometricTemplate`)** | متاح عبر متجهات النقاط | **متاح ومثالي للتشفير** (Vector Embedding 128/512-d) | غير متاح (لا يسمح بالنفاذ للبيانات الحيوية) | متاح |
| **زمن الاستجابة (Latency)** | 120ms - 250ms | **80ms - 180ms (أسرع خيار)** | 200ms - 400ms | 300ms - 600ms |
| **حجم النموذج / الحزمة** | ~8MB - 12MB | **~3.5MB - 5.5MB (خفيف جداً)** | 0MB (مدمج بالنظام) | ~15MB - 25MB (كبير) |
| **استهلاك الذاكرة (RAM)** | ~40MB | **~25MB - 35MB** | ضئيل | ~70MB - 100MB |
| **العمل بدون إنترنت (Offline)** | 100% Offline | **100% Offline** | 100% Offline | 100% Offline |
| **التوافق المعماري مع Dart/Flutter** | ممتاز عبر TFLite/Plugin | **مثالي عبر نمط Adapter Pattern** | عبر MethodChannel | يتطلب FFI / C++ Bindings معقدة |

---

## 3. القرار الفني المعتمد: `EngineSelectionDecision`

بناءً على معايير الأمان، السرعة، استقلالية القوالب، والامتثال لبروتوكول التحقق الحيوي [BIOMETRIC_PROTOCOL.md](file:///d:/level%204_1/teamfile/team_package/local_protocol/biometric_protocol/BIOMETRIC_PROTOCOL.md)، تم اتخاذ القرار الهندسي المعتمد التالي:

### أ. المعمارية الهجينة المعتمدة (Adopted Hybrid Architecture)
اعتماد معمارية **`MobileFaceNet + Iris Landmark Vector Engine`** الخفيفة والمدارة بنمط المحول (`BiometricEngineAdapter`):
1. **طبقة استخراج المعالم (Landmark & Embedding Extraction):**
   - استخدام نموذج مدمج خفيف بصيغة quantized TFLite بحجم $< 4\text{MB}$.
   - استخراج متجهات رياضية أحادية الاتجاه (128-dimensional Normalized Feature Vector).
2. **طبقة فحص الجودة والحيوية (Quality & Liveness):**
   - خوارزمية قياس تباين ووضوح الصورة (Laplacian Variance Check) لرفض الصور غير الواضحة (`BLURRY_IMAGE`).
   - فحص كفاية الإضاءة وتمركز العين/الوجه لضمان جودة العينة (`qualityCheck`).
3. **طبقة المطابقة والحساب (Cosine Similarity Matching):**
   - حساب معامل التماثل عبر جيب تمام الزاوية (Cosine Similarity) بين المتجه الحي والمتجه المرجعي المخزن.
   - المقارنة المباشرة مع العتبة القابلة للتهيئة `configurable_threshold`.

---

## 4. مواءمة خط الأنابيب الخماسي مع البروتوكول (Pipeline Alignment)

```
 ┌───────────────┐     ┌─────────────────────┐     ┌──────────────────────┐     ┌─────────────────┐     ┌──────────────────────┐
 │ 1. capture()  │ ──► │ 2. qualityCheck()   │ ──► │3. generateTemplate() │ ──► │ 4. compare()    │ ──► │ 5. verify()          │
 │ Sensor Sample │     │ Score & Liveness    │     │ AES-256-GCM + SHA256 │     │ Cosine Matching │     │ ConfigurableDecision │
 └───────────────┘     └─────────────────────┘     └──────────────────────┘     └─────────────────┘     └──────────────────────┘
```

| المرحلة في البروتوكول | وظيفتها في المحرك المعتمد | زمن الاستجابة المتوقع | مخرجات المرحلة |
| :--- | :--- | :---: | :--- |
| **`capture`** | قراءة إطار العينة الحيوية من المستشعر مع مهلة زمنية | $< 100\text{ms}$ | `RawSample` |
| **`qualityCheck`** | فحص حدة الصورة، الإضاءة، وثبات الهدف | $< 40\text{ms}$ | `QualityResult(isAcceptable, score)` |
| **`generateTemplate`** | استخراج المتجه وتشفيره بـ `AES-256-GCM` وحسابه بـ `SHA-256` | $< 80\text{ms}$ | `BiometricTemplate` |
| **`compare`** | حساب درجة التماثل الرياضي بين القالبين | $< 10\text{ms}$ | `similarityScore` (0.0 - 1.0) |
| **`verify`** | مقارنة النتيجة بالعتبة وإصدار قرار التحقق المعتمد | $< 5\text{ms}$ | `VerificationResult` |
| **إجمالي زمن الدورة** | **كامل دورة المعالجة الحيوية** | **$< 235\text{ms}$** | **أقل بكثير من سقف $500\text{ms}$** |

---

## 5. أمان البيانات والخصوصية التامة (Security & Privacy Compliance)

1. **حظر الصور الخام (Zero Raw Image Persistence):** يتم تدمير مصفوفة البايتات الخاصة بالعينة (`RawSample`) فور انتهاء مرحلة استخراج المعالم؛ ولا يتم تخزينها أبداً في أي قرص أو قاعدة بيانات.
2. **التشفير غير المتحرك (AES-256-GCM):** تشفير متجهات القالب الحيوي باستخدام `AES-256-GCM` في حقل `encrypted_template_data`.
3. **التجزئة التشفيرية (SHA-256):** توليد `template_hash` ثابت للقالب لاستخدامه في المقارنة والتحقق من سلامة البيانات (Integrity Check) بما يطابق جدول `biometric_templates` في [database_dictionary.md](file:///d:/level%204_1/teamfile/team_package/database/database_dictionary.md).
4. **إدارة المفاتيح عبر العتاد:** تخزين المفاتيح التشفيرية في **Android KeyStore** و **iOS Keychain**.

---

## 6. استراتيجية المسار البديل والفصل المعماري (Fallback & Separation of Concerns)

* **الفصل التام للقرار:** يقتصر دور وحدة البصمة على إثبات هوية الطالب (`Identity Verification`) وإرجاع `VERIFIED` أو `UNVERIFIED`.
* **حظر تسجيل الغياب التلقائي:** عند إرجاع `UNVERIFIED` أو حدوث أي استثناء تقني (`SENSOR_TIMEOUT`, `LOW_QUALITY_SAMPLE`)، لا يتم تسجيل غياب الطالب إطلاقاً؛ بل يتم توجيهه للمسار البديل:
  1. مسح رمز الـ Dynamic QR المعروض على هاتف المندوب.
  2. المراجعة اليدوية (`ManualReview` / `PendingVerification`) من قِبل الأستاذ المشرف.

---

## 7. خارطة طريق المهام التنفيذية اللاحقة (Roadmap for Tasks 02-17)

تمهّد هذه الدراسة الهندسية لتنفيذ كافة المهام التنفيذية اللاحقة وفق الترتيب المعماري التالي:
* **Task 02:** تصميم واجهة `BiometricService` المستقلة ونماذج البيانات والـ Enums.
* **Tasks 03-05:** بناء طبقات الالتقاط، فحص الجودة، واستخراج معالم العين والوجه.
* **Tasks 06-07:** توليد القوالب التشفيرية المشفرة وبناء مستودع التخزين الآمن `SecureTemplateRepository`.
* **Tasks 08-10:** بناء خوارزمية المطابقة وتدفق التحقق الشامل (End-to-End Pipeline).
* **Tasks 11-13:** ربط السياق مع هوية الطالب، ضبط عقد النتائج، وبناء محول المنصة `EnginePlatformAdapter`.
* **Tasks 14-17:** اختبارات الأداء والدقة ($<500\text{ms}$)، التدقيق الأمني، بناء واجهة التكامل `BiometricFacade`، والتسليم النهائي.

---

```text
==================================================
ENGINE SELECTION DECISION: [APPROVED]
- Selected Core: Lightweight MobileFaceNet + Iris Landmark Vector Engine
- Latency Profile: ~235ms (Well below 500ms constraint)
- Memory Profile: ~30MB Peak RAM
- Security Standard: AES-256-GCM + SHA-256 Template Hashing
- Policy Adherence: 100% Offline, Strict Non-Zero Absence Fallback Path
==================================================
```
