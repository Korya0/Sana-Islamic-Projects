import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/widgets/app_search_top_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppSearchTopBar', () {
    testWidgets('shows title and search button when not searching', (
      tester,
    ) async {
      var started = false;
      await pumpApp(
        tester,
        Scaffold(
          appBar: AppSearchTopBar(
            title: 'العنوان',
            searchHintText: 'ابحث',
            searchLabel: 'بحث',
            clearSearchLabel: 'إغلاق',
            controller: TextEditingController(),
            isSearching: false,
            onSearchChanged: (_) {},
            onStopSearch: () {},
            onStartSearch: () => started = true,
          ),
        ),
      );

      expect(find.text('العنوان'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('بحث'));
      await tester.pump();
      expect(started, isTrue);
    });

    testWidgets('shows text field and close action when searching', (
      tester,
    ) async {
      var stopped = false;
      final controller = TextEditingController();
      await pumpApp(
        tester,
        Scaffold(
          appBar: AppSearchTopBar(
            title: 'العنوان',
            searchHintText: 'ابحث هنا',
            searchLabel: 'بحث',
            clearSearchLabel: 'إغلاق',
            controller: controller,
            isSearching: true,
            onSearchChanged: (_) {},
            onStopSearch: () => stopped = true,
            onStartSearch: () {},
          ),
        ),
      );

      expect(find.byType(TextFormField), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('إغلاق'));
      await tester.pump();
      expect(stopped, isTrue);
    });

    testWidgets(
      'expands smoothly when searching starts and collapses on close',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        var isSearching = false;
        late StateSetter updateState;

        await pumpApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              updateState = setState;
              return Scaffold(
                appBar: AppSearchTopBar(
                  title: 'العنوان',
                  searchHintText: 'ابحث هنا',
                  searchLabel: 'بحث',
                  clearSearchLabel: 'إغلاق',
                  controller: controller,
                  isSearching: isSearching,
                  onSearchChanged: (_) {},
                  onStopSearch: () => setState(() => isSearching = false),
                  onStartSearch: () => setState(() => isSearching = true),
                ),
              );
            },
          ),
        );

        expect(find.byType(TextFormField), findsNothing);

        updateState(() => isSearching = true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 140));
        expect(find.byType(TextFormField), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(TextFormField), findsOneWidget);

        updateState(() => isSearching = false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 140));
        expect(find.byType(TextFormField), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(TextFormField), findsNothing);
      },
    );

    testWidgets('expands smoothly when searching starts and collapses on close', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var isSearching = false;
      late StateSetter updateState;

      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            updateState = setState;
            return Scaffold(
              appBar: AppSearchTopBar(
                title: 'العنوان',
                searchHintText: 'ابحث هنا',
                searchLabel: 'بحث',
                clearSearchLabel: 'إغلاق',
                controller: controller,
                isSearching: isSearching,
                onSearchChanged: (_) {},
                onStopSearch: () => setState(() => isSearching = false),
                onStartSearch: () => setState(() => isSearching = true),
              ),
            );
          },
        ),
      );

      expect(find.byType(TextFormField), findsNothing);

      updateState(() => isSearching = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(find.byType(TextFormField), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsOneWidget);

      updateState(() => isSearching = false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(find.byType(TextFormField), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
    });
  });
}
