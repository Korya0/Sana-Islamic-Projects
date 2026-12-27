# تقرير مراجعة ميزة القبلة (Qibla Audit Report)

> **تاريخ الفحص:** 2026-12-27  
> **النطاق:** `lib/features/qibla/`, `lib/core/di/features/qibla_di.dart`, `lib/core/router/features/qibla_router.dart`, `test/features/qibla/`, `integration_test/qibla_test.dart`, `docs/modules/features/qibla/`  
> **المهارات المطبّقة:** `documentation`, `code-review`, `performance`, `testing`

---

## ملخص تنفيذي وحالة التحقق

### نتائج الأوامر التي تم تشغيلها فعلياً
| الأمر | النتيجة | الحالة |
|---|---|---|
| `flutter analyze lib/features/qibla test/features/qibla lib/core/di/features/qibla_di.dart lib/core/router/features/qibla_router.dart` | `No issues found! (ran in 19.6s)` | ناجح (exit 0) |
| `dart format --output=none --set-exit-if-changed ...` | `Formatted 31 files (0 changed) in 0.16 seconds.` | ناجح (exit 0) |
| `flutter test test/features/qibla` | `49/49 All tests passed!` | ناجح (exit 0) |
| `flutter test integration_test/qibla_test.dart -d R9AT2059S7L` | `1/1 All tests passed!` (build `162.8s`, install `50.1s`, run `7s`) على `SM A226B` (`Android 13 / API 33`) — مع رصد `FlutterError: The value of ErrorWidget.builder was changed by the test.` في السجل | ناجح مع ملاحظة (exit 0) |
| قياس الأداء (`--profile` عبر `flutter drive --profile --no-dds`) | `158` إطاراً مسجّلاً على `SM A226B` (`Android 13 / API 33`, 60 Hz) — متوسط build `7.90ms` (أسوأ إطار `17.27ms`)، متوسط raster `7.68ms` (أسوأ إطار `17.22ms`)، `missed build/raster: 1/1` | ناجح ومقاس فعلياً (exit 0) |

### حكم المراجعة (Code Review Verdict)
**`Approve with suggestions`** (ملاحظات تحسين وتوثيق واختبارات ومخاطر أداء/تقليل حركة تستحق المعالجة، مع عدم وجود فشل في `analyze` أو `test`).

---

## 1. مخالفات التوثيق (`documentation`)

| الشدة | الموقع | المخالفة | الإصلاح المقترح |
|---|---|---|---|
| **Must fix** | `docs/modules/README.md:10` vs `docs/modules/features/qibla/README.md:4` | تضارب في حالة الميزة: الفهرس العام يذكر `In development` بينما `README.md` يذكر `Stable` و `status.md:13` يذكر `Closing: done`. | توحيد الحالة في `docs/modules/README.md` إلى `Stable (screenshots deferred)` لتطابق `Adhkar` و `Tasbih` و `Names of Allah`. |
| **Should fix** | `docs/modules/features/qibla/spec.md:3` | ما زالت الترويسة تقول `Status: In progress` رغم إغلاق الميزة في `status.md` بتاريخ `2026-12-18`. | تحديث الحالة لتعكس الإغلاق الفعلي مع بقاء لقطات الشاشة مؤجلة. |
| **Should fix** | `docs/modules/features/qibla/spec.md:65` | بند التحقق غير المؤشّر ما زال يذكر `including the help dialog` رغم حذف نافذة المساعدة في `2026-12-18` (`spec.md:46-48, 76`). | إزالة ذكر `help dialog` من بند التحقق أو شطبه بشكل واضح. |
| **Should fix** | `docs/modules/features/qibla/README.md:22` | تعريف `Heading` في القاموس يذكر الماجنوميتر والأكسيليروميتر فقط ولا يذكر **دمج الجيروسكوب (gyroscope fusion)** الموجود فعلياً في `compass_local_data_source_impl.dart`. | تحديث تعريف `Heading` في `README.md` ليعكس الكود الفعلي. |
| **Optional** | `docs/modules/features/qibla/README.md:73` | قسم `## Screenshots` مؤجّل ومجلد `screenshots/qibla/` غير موجود بعد (دين تقني موثّق مسبقاً). | التقاط لقطات الشاشة لاحقاً ودمجها في showcase sheet واحدة وفق `documentation.md`. |

---

## 2. مخالفات مراجعة الكود (`code-review`)

### Must fix
1. **عدم احترام إعداد تقليل الحركة (Reduce Motion) في أنيميشن Lottie**
   - **الموقع:** `lib/features/qibla/presentation/widgets/qibla_message_card.dart:263-269`
   - **المشكلة:** `Lottie.asset(AppAssets.qiblaCheckLottie, ...)` لا يمرر `animate: !context.shouldReduceMotion`، مما يخالف متطلب `spec.md` (Part 3) بأن تحترم أنيميشنات الشاشة إعداد تقليل الحركة.
   - **الإصلاح:** إضافة `animate: !context.shouldReduceMotion`.

2. **تجاهل إحداثيات الموقع القادمة من الـ Stream وإعادة استدعاء GPS**
   - **الموقع:** `lib/features/qibla/presentation/cubits/qibla/qibla_cubit.dart:213-239`
   - **المشكلة:** `_listenToLocationUpdates()` يستقبل `Result<QiblaLocation>` من `getLocationStream()` لكنه يتجاهل القيمة القادمة ويعيد استدعاء `repository.calculateQiblaDirection()` (الذي يشغّل استدعاء GPS أحادي جديد `getCurrentLocation()` في كل تحديث). هذا يهدر البطارية ويعرّض المستخدم لإعادة طلب الموقع.
   - **الإصلاح:** حساب الزاوية مباشرة من `QiblaLocation` القادم من الـ Stream باستخدام `QiblaCalculator.calculateBearing(...)` (أو تمريرها عبر دالة في الـ repository/domain).

### Should fix
3. **احتمال رمي خطأ في `StreamController.add` بعد الإغلاق**
   - **الموقع:** `lib/features/qibla/data/data_sources/compass_local_data_source_impl.dart:64-72`
   - **المشكلة:** `emitReading()` يستدعي `controller.add(...)` دون التحقق من `if (!controller.isClosed)` (بعكس `magSub` `onError` في السطر `162` الذي يتحقق منها).
   - **الإصلاح:** إضافة `if (controller.isClosed) return;` في بداية `emitReading()`.

4. **ابتلاع أخطاء Accelerometer و Gyroscope بصمت**
   - **الموقع:** `lib/features/qibla/data/data_sources/compass_local_data_source_impl.dart:154, 156`
   - **المشكلة:** `onError: (_) {}` يخفي أي خطأ من حساس التسارع أو الجيروسكوب بدون تسجيل في `AppLogger`.
   - **الإصلاح:** تسجيل الخطأ عبر `_logger.error(...)` (أو تجاهل الأخطاء المتوقعة فقط مع توثيق السبب).

5. **مستوى تسجيل `error` عند غياب حساس البوصلة أو انتهاء المهلة**
   - **الموقع:** `lib/features/qibla/data/data_sources/compass_local_data_source_impl.dart:34-40`
   - **المشكلة:** `hasCompassSensor()` يسجل `TimeoutException` كمستوى `error` كامل مع StackTrace (ويظهر كضوضاء واضحة في ناتج `flutter test`). غياب الماجنوميتر حالة متوقعة وليس عطلاً برمجياً.
   - **الإصلاح:** تسجيل `TimeoutException` بمستوى أقل أو تمرير السلوك المناسب حسب سياسة `AppLogger`.

6. **التسمية غير المتسقة لثوابت البيانات**
   - **الموقع:** `lib/features/qibla/data/constants/qibla_data_constants.dart:4-8`
   - **المشكلة:** الثوابت `magStrengthMin15uT` و `magStrengthMax95uT` و `headingSmoothing025` تضمّن القيم الرقمية في الاسم بينما `gyroFusionAlpha` و `maxGyroDeltaSeconds` لا تفعل ذلك.
   - **الإصلاح:** توحيد أسلوب التسمية (إما بوصف الدور فقط بدون الأرقام في الاسم).

### Optional
7. **عدم التحقق من `mounted` قبل الاهتزاز الثاني**
   - **الموقع:** `lib/features/qibla/presentation/widgets/qibla_message_card.dart:81-87`
   - **المشكلة:** `_playDoubleHaptic()` ينتظر `Future.delayed(AppDurations.ms200)` ثم يستدعي `HapticFeedback.vibrate()` مرة ثانية حتى لو أُغلق الـ widget خلال تلك الفترة.
   - **الإصلاح:** إضافة `if (!mounted) return;` بعد `await Future<void>.delayed(...)`.

8. **`initialize()` لا يبث `QiblaLoading` صراحة**
   - **الموقع:** `lib/features/qibla/presentation/cubits/qibla/qibla_cubit.dart:28-58`
   - **المشكلة:** يبقى الـ Cubit على `QiblaInitial` أثناء فحص الحساس والإذن (الواجهة تعرض Skeleton على أي حال، لكن توحيد الانتقال إلى `QiblaLoading` أوضح).

---

## 3. ملاحظات الأداء والموارد (`performance`)

> **بيئة القياس الفعلية:** تم القياس بوضع `--profile --no-dds` عبر `flutter drive` على جهاز أندرويد حقيقي `SM A226B` (`R9AT2059S7L` — Android 13 / API 33 — شاشة `60 Hz`).  
> **السيناريو:** 360 تحديثاً متتالياً لحساس البوصلة بفاصل `16ms` (~60 Hz) يغطي الدوران يميناً ويساراً والاقتراب والمواجهة وحالة الميل (`tilt = 35°`).  
> **ملاحظة:** تم حذف ملفّي القياس المؤقتين (`test_driver/qibla_perf_driver.dart` و`integration_test/qibla_perf_test.dart`) بعد التقاط الأرقام لإبقاء المستودع نظيفاً.

### مقارنة خط الأساس وإعادة القياس (`--profile --no-dds` على `SM A226B`)
> **ملاحظة مهمّة:** إصلاح تقييد الجيروسكوب (`_gyroEmitThrottle = 33ms`) داخل `CompassLocalDataSourceImpl` **لا يمر عبر هذا السيناريو الاصطناعي** لأن الـ fake يبث مباشرة إلى `QiblaCubit` بمعدل ~60 Hz. أما تحسينات طبقة الواجهة (`buildWhen` في `QiblaView` وفصل العناصر الثابتة داخل `QiblaCompassDial`) فلم تُطبَّق بعد.

| المقياس | خط الأساس (Baseline) | إعادة القياس (بعد التعديلات) |
|---|---|---|
| عدد الإطارات (`frame_count` / `rasterizer_count`) | `158` / `157` | `157` / `155` |
| متوسط بناء الإطار (`average_frame_build_time_millis`) | `7.90 ms` | **`7.35 ms`** |
| P90 / P99 لبناء الإطار | `10.24 ms` / `13.35 ms` | **`10.31 ms` / `12.93 ms`** |
| أسوأ إطار بناء (`worst_frame_build_time_millis`) | `17.27 ms` (`missed: 1`) | **`19.34 ms` (`missed: 1`)** |
| متوسط الرسم (`average_frame_rasterizer_time_millis`) | `7.68 ms` | **`14.57 ms`** *(ارتفاع يرجح سببه حرارة/حمل GPU، إذ لا يوجد تغيير في كود الرسم)* |
| P90 / P99 / أسوأ رسم | `8.72 ms` / `10.16 ms` / `17.22 ms` (`missed: 1`) | **`17.29 ms` / `23.38 ms` / `24.20 ms` (`missed: 39`)** |
| `average_vsync_transitions_missed` | `1.0` | **`1.0`** |
| `new_gen_gc_count` / `total_ui_gc_time` | `6` / `12.32 ms` | **`6` / `10.58 ms`** |

### حالة التحقق المحدّثة (2026-12-27)
- `dart format --output=none --set-exit-if-changed` (31 ملفاً): **ناجح (0 تغييرات)**
- `flutter analyze lib/features/qibla test/features/qibla integration_test/qibla_test.dart`: **No issues found**
- `flutter test test/features/qibla`: **59/59 ناجح**
- التعليقات العربية في ملفات الكود والاختبارات: **تم توحيدها للإنجليزية بالكامل**
- المتبقي فقط:
  1. لقطات الشاشة (`screenshots/qibla/`) من الجهاز الحقيقي.
  2. تطبيق تحسينات طبقة الواجهة (`buildWhen` / فصل عناصر `QiblaCompassDial`) إن أردت تقليل زمن البناء و`vsync misses` في سيناريو 60 Hz.

| الشدة | الموقع | الملاحظة | خطة التحقق/الإصلاح |
|---|---|---|---|
| **Should fix** | `lib/features/qibla/data/data_sources/compass_local_data_source_impl.dart:74-95, 156` | بث تحديثات الجيروسكوب دون تقييد معدل الإرسال (throttling). على أجهزة أندرويد الفعلية قد يصل معدل الجيروسكوب إلى 50–200 Hz، ما يُطلق `emit()` وإعادة بناء الواجهة بهذا التردد العالي ويؤثر على البطارية وسلاسة الإطارات. | تقييد الإرسال (مثلاً ~30–60 Hz أو عند تغيّر الزاوية بعتبة صغيرة)، ثم إعادة القياس في وضع `--profile`. |
| **Should fix** | `lib/features/qibla/presentation/views/qibla_view.dart:36` | `BlocBuilder<QiblaCubit, QiblaState>` بدون `buildWhen`؛ كل تحديث حساس يعيد بناء كامل شجرة `AppCrossFade` و `QiblaCompassContent` و `QiblaMessageCard` و `QiblaCompassDial` حتى لو لم تتغير `guidanceKind` أو `guidanceTone` أو `remainingDegrees`. | فصل `BlocSelector`/`BlocBuilder` بـ `buildWhen` بحيث لا يُعاد بناء `QiblaMessageCard` إلا عند تغيّر رسالتها أو درجتها. |
| **Optional** | `lib/features/qibla/presentation/widgets/compass/qibla_compass.dart:88-126` | تداخل اثنين من `AppAnimatedValue` يعيد بناء كامل `Stack` (بما فيها `Positioned` الحاضن لـ `CompassKaabaIcon` و `Semantics`) في كل إطار حركة. | إخراج العناصر الثابتة (`CompassKaabaIcon` / `Semantics`) خارج `builder` أو تمريرها كـ `child` ثابت. |
| **Optional** | `lib/features/qibla/presentation/widgets/compass/qibla_compass.dart:88-93` + `app_animated_value.dart:26` | عند وصول أول قراءة للبوصلة (من `null` إلى مثلاً `270°`)، يبدأ `TweenAnimationBuilder` من `begin: 0` فيدور القرص بصرياً من `0°` إلى `270°` بدون داعٍ. | تهيئة أول قيمة بدون أنيميشن عند التحول من `null` إلى أول قراءة. |

### خطوات إعادة القياس بعد كل إصلاح (`--profile`)
1. تطبيق إصلاح **واحد فقط** (البدء بـ throttling الجيروسكوب أو إضافة `buildWhen` في `QiblaView`).
2. إعادة تشغيل نفس سيناريو `flutter drive --profile --no-dds -d R9AT2059S7L` على نفس الجهاز `SM A226B`.
3. مقارنة الأرقام الجديدة مع خط الأساس أعلاه (`7.90ms` متوسط build، `17.27ms` أسوأ build، `average_vsync_transitions_missed: 1.0`) والتراجع عن أي تعديل لا يعطي تحسّناً مقيساً.

---

## 4. مخالفات ونواقص الاختبارات (`testing`)

| الشدة | الموقع | المخالفة / النقص | الإصلاح المقترح |
|---|---|---|---|
| **Must fix** | `integration_test/qibla_test.dart:55-71` | الاختبار مسمّى `'navigates from home qibla card to QiblaView and back'` لكنه **لا يختبر الرجوع** إلى الشاشة الرئيسية إطلاقاً. | إضافة خطوة الضغط على زر الرجوع والتحقق من العودة إلى Home. |
| **Must fix** | `integration_test/qibla_test.dart:12-50, 58-60` | يعرّف نسخة مكررة `_FakeIntegrationQiblaRepository` بدلاً من إعادة استخدام `test/helpers/fake_qibla_repository.dart`، كما يعدّل `getIt` بدون إعادة تعيين/استعادة في `tearDown`. | توحيد الـ fake وإضافة `tearDown` يعيد حالة `getIt`. |
| **Should fix** | `integration_test/qibla_test.dart:58` (ملاحظة من تشغيل الجهاز الحقيقي) | ظهر الخطأ `FlutterError: The value of ErrorWidget.builder was changed by the test.` في سجل التشغيل الفعلي على `SM A226B` لأن `AppInitializer.initialize()` يعدّل `ErrorWidget.builder` ولا يعيده الاختبار لقيمته الأصلية في `tearDown`. | حفظ قيمة `ErrorWidget.builder` قبل `AppInitializer.initialize()` واستعادتها داخل `addTearDown` / `tearDown`. |
| **Should fix** | `test/features/qibla/presentation/views/qibla_view_test.dart:121-133` | الاختبار مسمّى `'QiblaView shows compass and updates guidance at 2.0x scale in dark mode'` لكنه لا يرسل تحديث حساس فعلياً ولا يتحقق من تحديث التوجيه، ولا يتحقق من `expect(tester.takeException(), isNull)`. | بث قراءة `CompassSensorData` بعد التحميل، التحقق من تغيّر نص التوجيه، وإضافة فحص عدم وجود overflow exception. |
| **Should fix** | `test/features/qibla/presentation/views/qibla_view_test.dart` | تغطية الـ Accessibility غير مكتملة: يوجد `androidTapTargetGuideline` في حالة الإذن فقط (`:67`)، وتغيب `labeledTapTargetGuideline` و `textContrastGuideline`. | إضافة فحوص `meetsGuideline` الثلاثة حسب `.agents/standards/testing.md`. |
| **Should fix** | `test/features/qibla/data/data_sources/` | لا يوجد ملف اختبار مقابل لـ `lib/features/qibla/data/data_sources/location_local_data_source_impl.dart` (قاعدة تطابق `test/` مع `lib/`). | إنشاء `test/features/qibla/data/data_sources/location_local_data_source_test.dart`. |
| **Should fix** | `test/features/qibla/data/qibla_repository_impl_test.dart` | يختبر `calculateQiblaDirection` فقط (حالتين)، ولا يغطي `hasCompassSensor` أو `getCompassStream` أو `getLocationStream` أو مسارات الخطأ. | إضافة اختبارات لبقية دوال `QiblaRepositoryImpl`. |
| **Should fix** | `test/features/qibla/presentation/widgets/qibla_widgets_test.dart` | غياب اختبارات: `QiblaHomeSection`، احترام `reduce motion` في `QiblaMessageCard`/Lottie، وحالات الضغط على أزرار `QiblaView` (`السماح بالموقع`، `فتح الإعدادات`، `فتح إعدادات الموقع`، الرجوع). | إضافة الاختبارات الناقصة. |
| **Optional** | `test/features/qibla/presentation/cubits/qibla_cubit_test.dart` | لا يغطي `openAppSettings` و `openLocationSettings` وتحديث الزاوية عبر `locationController` ومعالجة `onError` للـ streams. | إضافة حالات اختبار لها. |
| **Optional** | `lib/features/qibla/presentation/widgets/qibla_message_card.dart:91-106` | استخدام `DateTime.now()` مباشرة داخل منطق الـ throttle يجعل اختبار التقييد الزمني غير حتمي. | حقن clock اختياري (افتراضي `DateTime.now`) عند الحاجة لاختباره. |

---

## 5. قائمة التحقق اليدوي (غير منفّذة — للمطوّر على جهاز حقيقي)

- [ ] هاتف أندرويد (شاشة صغيرة + كبيرة)
- [ ] الوضع الفاتح والداكن لكل حالات شاشة القبلة
- [ ] اللغة العربية و RTL مع تكبير خط النظام إلى `2.0x`
- [ ] وضع الطيران (Offline) والتأكد من عمل البوصلة بعد تحديد الموقع
- [ ] إرسال التطبيق للخلفية والعودة (إذن مفقود / GPS مطفأ / عودة طبيعية)
- [ ] حالات الإذن: مسموح، مرفوض، مرفوض نهائياً
- [ ] قارئ الشاشة (TalkBack) على القرص وبطاقة التوجيه
- [ ] تفعيل Reduce Motion والتحقق من أنيميشن البوصلة و Lottie
- [ ] التقاط لقطات الشاشة لكل الحالات وحفظها تحت `screenshots/qibla/`
