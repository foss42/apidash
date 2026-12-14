import 'package:apidash/widgets/field_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

void main() {
  testWidgets('shows the initial cell value and reports edits', (tester) async {
    final edits = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: kThemeDataLight,
        home: Scaffold(
          body: CellField(
            keyId: 'content-type',
            initialValue: 'application/json',
            onChanged: edits.add,
          ),
        ),
      ),
    );

    expect(find.text('application/json'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('content-type')), 'text/plain');
    expect(edits, ['text/plain']);
  });

  testWidgets('shows the hint in an empty cell', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: kThemeDataDark,
        home: const Scaffold(
          body: CellField(keyId: 'header', hintText: 'Header value'),
        ),
      ),
    );

    expect(find.text('Header value'), findsOneWidget);
  });
}
