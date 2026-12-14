import 'package:apidash/consts.dart';
import 'package:apidash/widgets/field_url.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

void main() {
  testWidgets('shows the default hint for an empty URL', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: kThemeDataDark,
        home: const Scaffold(body: URLField(selectedId: 'request')),
      ),
    );

    expect(find.text(kHintTextUrlCard), findsOneWidget);
  });

  testWidgets('shows, edits, and submits the selected request URL', (
    tester,
  ) async {
    final edits = <String>[];
    final submissions = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: kThemeDataLight,
        home: Scaffold(
          body: URLField(
            selectedId: 'request',
            initialValue: 'https://example.com',
            onChanged: edits.add,
            onFieldSubmitted: submissions.add,
          ),
        ),
      ),
    );

    final field = find.byKey(const Key('url-request'));
    expect(field, findsOneWidget);
    expect(find.text('https://example.com'), findsOneWidget);

    await tester.enterText(field, 'https://example.com/v1');
    expect(edits, ['https://example.com/v1']);
    expect(submissions, isEmpty);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submissions, ['https://example.com/v1']);
  });

  testWidgets('unfocuses the URL field when tapped outside', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: kThemeDataLight,
        home: const Scaffold(
          body: Column(
            children: [
              URLField(selectedId: 'request', hintText: 'Enter endpoint URL'),
              Text('Outside the URL field'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Enter endpoint URL'), findsOneWidget);
    await tester.tap(find.byKey(const Key('url-request')));
    await tester.pump();
    final editableField = find.byType(EditableText);
    expect(
      tester.widget<EditableText>(editableField).focusNode.hasFocus,
      isTrue,
    );

    await tester.tap(find.text('Outside the URL field'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(editableField).focusNode.hasFocus,
      isFalse,
    );
  });
}
