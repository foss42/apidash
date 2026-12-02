import 'package:apidash/consts.dart';
import 'package:apidash/widgets/field_url.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

void main() {
  group('URLField Tests', () {
    testWidgets('renders with key, initialValue, and default hintText', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataLight,
          home: const Scaffold(
            body: URLField(
              selectedId: 'req-1',
              initialValue: 'https://api.apidash.dev',
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('url-req-1')), findsOneWidget);
      expect(find.text('https://api.apidash.dev'), findsOneWidget);

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.hintText, kHintTextUrlCard);
      expect(textField.decoration?.border, InputBorder.none);
    });

    testWidgets('renders custom hintText when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataLight,
          home: const Scaffold(
            body: URLField(
              selectedId: 'req-2',
              hintText: 'Enter endpoint URL',
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.hintText, 'Enter endpoint URL');
    });

    testWidgets('calls onChanged and onFieldSubmitted callbacks', (
      tester,
    ) async {
      String? changedValue;
      String? submittedValue;

      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataLight,
          home: Scaffold(
            body: URLField(
              selectedId: 'req-3',
              onChanged: (val) => changedValue = val,
              onFieldSubmitted: (val) => submittedValue = val,
            ),
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('url-req-3')),
        'https://example.com/v1',
      );
      expect(changedValue, 'https://example.com/v1');

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submittedValue, 'https://example.com/v1');
    });

    testWidgets('unfocuses when tapping outside', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataLight,
          home: const Scaffold(
            body: Column(
              children: [
                URLField(selectedId: 'req-4'),
                Text('Outside'),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('url-req-4')));
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.hasFocus, isTrue);

      await tester.tap(find.text('Outside'));
      await tester.pump();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
        isFalse,
      );
    });
  });
}
