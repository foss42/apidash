import 'package:apidash/widgets/field_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

void main() {
  Future<void> pumpSearchField(
    WidgetTester tester,
    SearchField field, {
    ThemeData? theme,
    double width = 400,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? kThemeDataLight,
        home: Scaffold(
          body: Center(
            child: SizedBox(width: width, child: field),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the default search hint and icon', (tester) async {
    await pumpSearchField(tester, const SearchField());

    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(tester.getSize(find.byType(SearchField)).height, 36);
  });

  testWidgets('reports user edits and clearing to the caller', (tester) async {
    final changes = <String>[];
    await pumpSearchField(tester, SearchField(onChanged: changes.add));

    final input = find.byType(TextField);
    await tester.enterText(input, 'status');
    await tester.enterText(input, 'status:200');
    await tester.enterText(input, '');
    await tester.pump();

    expect(changes, ['status', 'status:200', '']);
  });

  testWidgets(
    'reflects controller changes without reporting them as user edits',
    (tester) async {
      final controller = TextEditingController(text: 'GET');
      addTearDown(controller.dispose);
      final changes = <String>[];
      await pumpSearchField(
        tester,
        SearchField(controller: controller, onChanged: changes.add),
      );

      expect(find.text('GET'), findsOneWidget);
      controller.text = 'POST';
      await tester.pump();
      expect(find.text('POST'), findsOneWidget);
      expect(changes, isEmpty);

      await tester.enterText(find.byType(TextField), 'PATCH');
      expect(controller.text, 'PATCH');
      expect(changes, ['PATCH']);
    },
  );

  testWidgets('fits a custom hint and height in a narrow dark layout', (
    tester,
  ) async {
    await pumpSearchField(
      tester,
      const SearchField(hintText: 'Filter logs', height: 48),
      theme: kThemeDataDark,
      width: 180,
    );

    expect(find.text('Filter logs'), findsOneWidget);
    expect(tester.getSize(find.byType(SearchField)), const Size(180, 48));
    expect(tester.takeException(), isNull);
  });
}
