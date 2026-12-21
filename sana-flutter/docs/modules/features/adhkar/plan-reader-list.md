استخدمت مهارة `writing-plans` لخطة التنفيذ. التعديل اتسجل في `docs/modules/features/adhkar/discovery.md` (round 2026-12-21)، والـspec اتعدل بشكل مرئي في `spec.md` (Part 1 وPart 2 وPart 6).

## القرارات النهائية (من إجاباتك)
1. **السبحة:** تتحول قائمة كاملة زي الأذكار بالظبط، وإحصائيات السبحة (اليوم/أفضل يوم/الأيام المتتالية) تفضل فوق.
2. **عدّاد التقدم:** يتشال خالص من القارئ.
3. **مساحة العدّ:** الكارت كله ما عدا الأزرار.
4. **الصوت:** التشغيل التلقائي يفضل، لكن لو شغّلت على كارت تاني، الجلسة القديمة تتوقف والجديدة تبدأ من الكارت المضغوط وتكمل لحد ما تقفلها أو تشغّل غيرها.
5. **الكارت المكتمل:** يفضل مكانه باهت مع ✓ وقابل للضغط للزيادة فوق الهدف.

---

# Adhkar Reader and Tasbeeh as Lists — Implementation Plan

**Goal:** تحويل شاشتي قراءة الأذكار والسبحة لقائمتين بتمرير، كل ذكر/سبحة كارت مستقل بعدّاده وأدواته، مع توجيه تلقائي للذكر التالي غير المكتمل، وإصلاح صوت الكارت الخطأ.

**Architecture:** `ReaderCubit` يفضل المصدر الوحيد لعدّادات جلسة القراءة (لكل index)، و`TasbeehCubit` هو مصدر عدّادات السبح المحفوظة (لكل id). الواجهتان تستخدمان نفس `AdhkarReaderCard` اللي هيستضيف `AdhkarCounterBar` كـfooter. الصوت بياخد `playingItemId` من `currentIndexStream` بتاع الـplayer، فيعرف الكارت الشغال فعليًا مهما حصل auto-continue.

**Tech Stack:** Flutter, Cubit, GetIt, go_router, just_audio, core widgets/tokens.

**Spec:** `docs/modules/features/adhkar/spec.md` (Parts 1 و2 و6 المعدلة) + round 2026-12-21 في `discovery.md`.

## Global Constraints
- عربي RTL، أندرويد بس، أوفلاين، صوت bundled.
- عدادات القارئ session-only ومربوطة بـid الذكر؛ عدادات السبح محفوظة.
- توكنز بس: `screenPaddingX` جوه السكرول، `screenBottom` بعد آخر كارت، مفيش `SafeArea` حوالين السكرول، والتقطيع عند حدود الكارت.
- كل `Text` بـ`AppTextStyles` و`maxLines` بـ`AppConstants`.
- التستات ما تتضعفش؛ أي إصلاح يبدأ بتست فاشل.
- **مفيش كوميتات إلا لما صاحب المشروع يطلب** (قاعدة المشروع أهم من خطوة الكوميت المعتادة في الـskill).
- أزرار الصوت: `up` تعدّ أول ذكر غير مكتمل ثم تنقل التركيز إليه وتسكرول له؛ `down` تنقص الكارت اللي عليه التركيز (آخر كارت اتضغط أو اتعدّ).

## Review Focus
1. تشغيل الصوت على كارت A، وقفه، والتشغيل على كارت B → لازم يشتغل B (الباج المبلّغ عنه).
2. الانتقال التلقائي للذكر التالي غير المكتمل والصوت متوقف → كارت B يعرض play مش pause.
3. ذكر من غير صوت → مفيش زر صوت؛ قسم من غير أذكار → empty state.
4. ذكر طويل جدًا على 200% → الكارت يكبر والقائمة هي اللي تسكرول، ومفيش تقطيع تحت الأب بار.
5. الرجوع من المحرر بعد إضافة/حذف أذكار → العدادات تتبع الـid، الصوت يقف، وموضع السكرول يفضل صالح.
6. سبحة فيها 30 عنصر → القائمة تسكرول، كل عدّاد مستقل، والإحصائيات تفضل فوق.

---

## Task 1: جلسة الصوت تستهدف الكارت اللي اتضغط

**Files:**
- Modify `lib/features/adhkar/domain/services/adhkar_audio_player.dart`
- Modify `lib/features/adhkar/data/services/just_audio_adhkar_player_impl.dart`
- Modify `test/helpers/fake_adhkar_audio_player.dart`
- Modify `lib/features/adhkar/presentation/cubits/reader/reader_state.dart`
- Modify `lib/features/adhkar/presentation/cubits/reader/reader_cubit.dart`
- Test `test/features/adhkar/presentation/cubits/reader_cubit_test.dart`

**Interfaces:**
- Consumes: `AzkarItem.audioAsset`, `ReaderLoaded.items`.
- Produces:
  - `AdhkarAudioPlayer.currentIndexStream: Stream<int>`
  - `ReaderLoaded.playingItemId: int?` (+ في `copyWith`)
  - `ReaderCubit.togglePlaybackForItem(int itemId)`

- [ ] **Step 1: اكتب التست الفاشل**

```dart
test('playing another item after a pause starts that item', () async {
  await cubit.load('morning-evening');
  final items = (cubit.state as ReaderLoaded).items;
  await cubit.togglePlaybackForItem(items[0].id);
  player.emitCurrentIndex(0);
  player.emitPlaying(true);
  await cubit.togglePlaybackForItem(items[0].id); // pause
  player.emitPlaying(false);
  await cubit.togglePlaybackForItem(items[1].id);
  expect(player.resumeCalls, 0);
  expect(player.playCalls.last.startIndex, 1);
});
```

- [ ] **Step 2: شغّله وتأكد إنه فاشل**

`flutter test test/features/adhkar/presentation/cubits/reader_cubit_test.dart --plain-name "playing another item after a pause starts that item"`
Expected: FAIL — `togglePlaybackForItem` isn't defined.

- [ ] **Step 3: نفّذ**

في الـport: `Stream<int> get currentIndexStream;`
في الـimpl: `_player.currentIndexStream.where((index) => index != null).cast<int>()`
في الـfake: controller + `emitCurrentIndex(int)`.
في الـstate: `playingItemId` كـfield وباراميتر في `copyWith`.
في الـcubit:
- `List<int> _playlistItemIds = const [];` وsubscribe على `currentIndexStream`.
- `togglePlaybackForItem(itemId)`:
  - `playingItemId == itemId && isPlaying` → `pause()`.
  - `playingItemId == itemId && _hasPlaylist` → `resume()`.
  - غير كده → `_stopAudio()` ثم بناء `paths`/`ids` من كل العناصر اللي عندها صوت و`startIndex` = مكان `itemId`.
- `_stopAudio()` تصفّر `_hasPlaylist` و`_playlistItemIds` و`playingItemId`.
- `_onPlaybackCompleted` تصفّر `playingItemId` كذلك.
- `close()` تلغي الاشتراك الجديد.

- [ ] **Step 4: تأكد إنه نجح**

`flutter test test/features/adhkar/presentation/cubits/reader_cubit_test.dart`
Expected: PASS.

---

## Task 2: الـcubit يشتغل بالقائمة (لكل index)

**Files:** `reader_state.dart`, `reader_cubit.dart`, `test/.../reader_cubit_test.dart`.

**Interfaces:**
- Produces: `incrementAt(int index)`, `decrementAt(int index)`, `resetAt(int index)`, `ReaderLoaded.focusSignal: int`.
- `incrementAt(index)` بتحط `currentIndex = index` وتزوّد `focusSignal` لو الـindex اتغيّر؛ ولو الذكر اكتمل، التركيز يروح لأول ذكر غير مكتمل والـsignal يزيد.
- `_onVolumeDirection`: `up` → `incrementAt(firstIncompleteIndex)` (فيتنقل ويسكرول)، `down` → `decrementAt(currentIndex)`.
- Removes: `increment()`, `decrement()`, `resetCurrent()`, `next()`, `previous()`.

- [ ] **Step 1: اكتب التست الفاشل**

```dart
test('completing an item bumps the focus signal', () async {
  await cubit.load('morning-evening');
  final before = (cubit.state as ReaderLoaded).focusSignal;
  cubit.incrementAt(0);
  final loaded = cubit.state as ReaderLoaded;
  expect(loaded.counts[0], 1);
  expect(loaded.currentIndex, 1);
  expect(loaded.focusSignal, greaterThan(before));
});
```

- [ ] **Step 2: شغّله وتأكد إنه فاشل**

`flutter test test/features/adhkar/presentation/cubits/reader_cubit_test.dart --plain-name "completing an item bumps the focus signal"`
Expected: FAIL.

- [ ] **Step 3: نفّذ**
- `_incrementAt` تبقى `incrementAt` عامة ومبنية على الـindex، وكذلك `_decrementAt`.
- `incrementAt` تحط `currentIndex = index` وتزوّد `focusSignal` عند تغيّر التركيز.
- `resetAt(index)` بدل `resetCurrent()`.
- عند اكتمال ذكر: `currentIndex = firstIncomplete` و`focusSignal++` (الإشارة بتتحرك حتى لو نفس الـindex).
- `_onVolumeDirection`: `up` على أول غير مكتمل (مع النقل والسكرول)، `down` على الكارت الم-focused.
- احذف `increment/decrement/resetCurrent/next/previous`.
- حدّث التستات القديمة (`increment` → `incrementAt(0)`، وشيل تستات `next/previous` واستبدلها بتستات focus).

- [ ] **Step 3b: تست الفوكس من أزرار الصوت**

```dart
test('volume up counts the first incomplete and focuses it', () async {
  await cubit.load('morning-evening');
  cubit.incrementAt(2); // the user taps another card first
  volume.emit(VolumeDirection.up);
  final loaded = cubit.state as ReaderLoaded;
  expect(loaded.counts[0], 1);
  expect(loaded.currentIndex, 0);
});
```

- [ ] **Step 4:** `flutter test test/features/adhkar/presentation/cubits/reader_cubit_test.dart` → PASS.

---

## Task 3: الكارت يستضيف عدّاده وأدواته

**Files:**
- Modify `lib/features/adhkar/presentation/widgets/reader/adhkar_reader_card.dart`
- Create `lib/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart`
- Test `test/features/adhkar/presentation/widgets/reader/adhkar_reader_item_test.dart`

**Interfaces:**
- Produces:
  - `AdhkarReaderCard({required String text, required double fontSize, String? virtue, Widget? footer})` — بدون `SingleChildScrollView`/`LayoutBuilder` جوه (القائمة هي اللي بتسكرول).
  - `AdhkarReaderItem({required AzkarItem item, required int index, required int count, required double fontSize, required bool isPlaying, required bool canPlayAudio, required VoidCallback onIncrement, required VoidCallback onDecrement, required VoidCallback onReset, required VoidCallback onCopy, required VoidCallback onToggleAudio})`.

- [ ] **Step 1: اكتب التست الفاشل**

```dart
testWidgets('each card shows its own counter and actions', (tester) async {
  await pumpReader(tester);
  final first = find.byType(AdhkarReaderItem).first;
  expect(find.descendant(of: first, matching: find.byType(AdhkarCounterBar)), findsOneWidget);
  expect(find.descendant(of: first, matching: find.byIcon(AppIcons.copy)), findsOneWidget);
});

testWidgets('tapping the card body counts that card only', (tester) async {
  await pumpReader(tester);
  await tester.tap(find.byType(AdhkarReaderItem).at(1));
  await tester.pump();
  expect(countOf(tester, 1), 1);
  expect(countOf(tester, 0), 0);
});
```

- [ ] **Step 2:** `flutter test test/features/adhkar/presentation/widgets/reader/adhkar_reader_item_test.dart` → FAIL.

- [ ] **Step 3: نفّذ**
- `AdhkarReaderCard`: `Column` فيه النص ثم الفاصل والفضل ثم `if (footer != null) footer!` مع `AppGap` مناسب.
- `AdhkarReaderItem`: `AppCard` جواها `AppPressable` حوالين النص/الفضل (يعدّد الكارت نفسه) وفوتر = `AdhkarCounterBar` بـ`actions` فيها copy وaudio (أيقونة pause لو `isPlaying`). الكارت المكتمل يلفّه `AnimatedOpacity` بـ`AppConstants.half50` ويظهر ✓ في الحلقة.
- النسخ يعيد استخدام `buildAdhkarCopyText` + `copyTextToClipboard` + `AppToast`.

- [ ] **Step 4:** `flutter test test/features/adhkar/presentation/widgets/reader/` → PASS.

---

## Task 4: القارئ قائمة تمرير واحدة + التوجيه التلقائي

**Files:**
- Modify `lib/features/adhkar/presentation/views/adhkar_reader_view.dart`
- Modify `.../widgets/reader/adhkar_reader_content.dart`
- Modify `.../widgets/reader/adhkar_reader_skeleton.dart`
- Modify `test/features/adhkar/presentation/views/adhkar_reader_view_test.dart`
- Modify `integration_test/adhkar_reading_test.dart`
- `adhkar_reader_progress_bar.dart` هيبقى غير مستخدم (مش هحذفه من غير طلبك).

**Interfaces:**
- Public API بتاع `AdhkarReaderView` ما يتغيرش.
- `Map<int, GlobalKey> _itemKeys`، `ScrollController _scrollController`، و`BlocListener` على `focusSignal`.
- التوجيه على مرحلتين (لأن الـSliverList lazy والعنصر البعيد ممكن يكون مش مبني):
  1. `jumpTo` لموضع تقديري = `(index / items.length) * maxScrollExtent`.
  2. بعد frame: `Scrollable.ensureVisible(key.currentContext!, alignment: 0.1, duration: AppDurations.ms300)` لو العنصر مبني، مع تكرار مرة واحدة لو لسه.

- [ ] **Step 1: اكتب التست الفاشل**

```dart
testWidgets('every zikr renders in one list with no prev/next', (tester) async {
  await pumpReader(tester);
  expect(find.byType(AdhkarReaderItem), findsNWidgets(items.length));
  expect(find.byKey(const ValueKey('adhkar_previous')), findsNothing);
  expect(find.byKey(const ValueKey('adhkar_next')), findsNothing);
});
```

- [ ] **Step 2:** شغّله → FAIL.

- [ ] **Step 3: نفّذ**
- الـview: `CustomScrollView` بـ`AppSliverAppBar` (title + options action) ثم `SliverPadding` بـ`screenPaddingX` ثم `SliverList.builder`، و`screenBottom` بعد آخر كارت.
- الـskeleton: نفس الـlist ببيانات وهمية جوه `AppSkeleton`.
- اشيل `AdhkarReaderProgressBar` من الشجرة.
- خلي `_showCompletionDialog`، الخروج، المنيو، والإعدادات زي ما هم.

- [ ] **Step 4: تست السكرول التلقائي**

```dart
testWidgets('completing an item scrolls to the next incomplete', (tester) async {
  await pumpReader(tester, items: manyItems);
  final first = find.byType(AdhkarReaderItem).first;
  for (var i = 0; i < target; i++) {
    await tester.tap(find.descendant(of: first, matching: find.byType(AdhkarCounterTap)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(scrollOffset(tester), greaterThan(0));
});
```

- [ ] **Step 5:** `flutter test test/features/adhkar/presentation/views/adhkar_reader_view_test.dart` → PASS، وبعدها `flutter test integration_test/adhkar_reading_test.dart` على جهاز لو متاح.

---

## Task 5: السبحة قائمة زي الأذكار مع بقاء الإحصائيات

**Files:**
- Modify `lib/features/adhkar/presentation/views/tasbeeh_view.dart`
- Modify `lib/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart`
- Modify `lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_nav.dart` (يتشال من الشاشة)
- Test `test/features/adhkar/presentation/views/tasbeeh_view_test.dart`
- Test `test/features/adhkar/presentation/cubits/tasbeeh_cubit_test.dart`

**Interfaces:**
- Produces: `TasbeehCubit.incrementAt(int id)`، `decrementAt(int id)`، `resetAt(int id)` (كل واحدة بتعمل select + تعديل في emit واحد).
- `TasbeehView`: `CustomScrollView` + `AppSliverAppBar` + `SliverToBoxAdapter(TasbeehStatsCard)` + `SliverList` من كروت السبح.

- [ ] **Step 1: اكتب التست الفاشل**

```dart
testWidgets('every saved tasbeeh is a card and the stats stay', (tester) async {
  await pumpTasbeeh(tester, items: threeItems);
  expect(find.byType(TasbeehItemCard), findsNWidgets(3));
  expect(find.byType(TasbeehStatsCard), findsOneWidget);
  expect(find.byType(TasbeehItemsNav), findsNothing);
});

testWidgets('counting one tasbeeh card leaves the others alone', (tester) async {
  await pumpTasbeeh(tester, items: twoItems);
  await tester.tap(find.byType(TasbeehItemCard).first);
  await tester.pump();
  expect(countOf(tester, 0), 1);
  expect(countOf(tester, 1), 0);
});
```

- [ ] **Step 2:** `flutter test test/features/adhkar/presentation/views/tasbeeh_view_test.dart` → FAIL.

- [ ] **Step 3: نفّذ**
- كارت `TasbeehItemCard` جديد: `AdhkarReaderCard` + فوتر `AdhkarCounterBar` (decrement/reset + edit/delete actions) وبيستخدم `TasbeehDotRing` أو `AdhkarCounterRing` للعرض.
- الضغط على الكارت = `incrementAt(id)` + يخلي `selectedId = id` (عشان كارت الهوم وأزرار الصوت).
- الكارت المكتمل يبان باهت و✓ زي الأذكار.
- `TasbeehItemsNav` يتشال من الشاشة. شيت «قائمة السبح» يفضل متاح من المنيو (بيستخدمه كارت الهوم برضو).
- الحالة الفاضية: شيبس الـpresets + زر الإنشاء زي اليوم.
- الإحصائيات (`TasbeehStatsCard`) تفضل أول عنصر في القائمة.

- [ ] **Step 4:** `flutter test test/features/adhkar/presentation/views/tasbeeh_view_test.dart test/features/adhkar/presentation/cubits/tasbeeh_cubit_test.dart` → PASS.

---

## Task 6: التحقق الكامل والتوثيق

**Files:** `docs/modules/features/adhkar/spec.md` (تم)، `README.md`، `status.md`، و`docs/decisions.md` لو في قرار عام.

- [ ] **Step 1:** `dart format lib test`
- [ ] **Step 2:** `flutter analyze` → Expected: `No issues found!`
- [ ] **Step 3:** `flutter test` → Expected: `All tests passed!` (708 + الجديدة)
- [ ] **Step 4:** `flutter test integration_test/adhkar_reading_test.dart integration_test/adhkar_tasbeeh_test.dart` على جهاز أندرويد.
- [ ] **Step 5:** تحديث `status.md`/`README.md` بالشكل الجديد.
- [ ] **Step 6:** كوميت فقط لو صاحب المشروع طلب.

---

## الافتراضات اللي بنيت عليها (تعدّلها لو عايز)
- شيت «قائمة السبح» هيفضل موجود لأن كارت الهوم بيستخدمه، رغم إن شاشة السبحة بقت قائمة.
- `TasbeehItemsNav` (السابق/التالي) هيتشال من شاشة السبحة لأنه بقى مكرر مع القائمة.
- عدّاد التقدم بيتشال من القارئ فقط؛ الإحصائيات في السبحة باقية.
- التوجيه التلقائي بيحصل عند اكتمال الذكر بس، مش مع كل زيادة.

قول «نفذ» وأبدأ بالـTask 1، أو عدّل أي افتراض الأول.
