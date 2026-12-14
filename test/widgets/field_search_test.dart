import 'package:apidash/widgets/field_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

void main() {
  testWidgets('shows the default search hint', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: kThemeDataLight,
        home: const Scaffold(body: SearchField()),
      ),
    );

    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets('shows a custom hint and reports queries', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final queries = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: kThemeDataDark,
        home: Scaffold(
          body: SearchField(
            controller: controller,
            hintText: 'Filter requests',
            onChanged: queries.add,
          ),
        ),
      ),
    );

    expect(find.text('Filter requests'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'auth');
    expect(queries, ['auth']);
    expect(controller.text, 'auth');
  });
}
