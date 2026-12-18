import 'package:apidash/widgets/field_read_only.dart';
import 'package:apidash_design_system/apidash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Testing ReadOnlyTextField displays initial value and decoration',
    (WidgetTester tester) async {
      const testInitialValue = 'Test Value';
      const testDecoration = InputDecoration(
        hintText: 'Test Hint',
        isDense: true,
        border: InputBorder.none,
        contentPadding: kPv8,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReadOnlyTextField(
              initialValue: testInitialValue,
              decoration: testDecoration,
            ),
          ),
        ),
      );

      expect(find.text(testInitialValue), findsOneWidget);

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.hintText, testDecoration.hintText);
      expect(textField.decoration?.isDense, testDecoration.isDense);
      expect(textField.decoration?.border, testDecoration.border);
      expect(
        textField.decoration?.contentPadding,
        testDecoration.contentPadding,
      );
    },
  );

  testWidgets('reuses controller across rebuilds and preserves selection', (
    WidgetTester tester,
  ) async {
    const key = ValueKey('readonly');
    const initialValue = 'https://api.apidash.dev/v1/users';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReadOnlyTextField(key: key, initialValue: initialValue),
        ),
      ),
    );

    final firstController = tester
        .widget<TextField>(find.byType(TextField))
        .controller!;

    await tester.tap(find.byType(TextField));
    await tester.pump();

    firstController.selection = const TextSelection(
      baseOffset: 0,
      extentOffset: 5,
    );
    await tester.pump();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReadOnlyTextField(key: key, initialValue: initialValue),
        ),
      ),
    );

    final secondController = tester
        .widget<TextField>(find.byType(TextField))
        .controller!;

    expect(identical(firstController, secondController), isTrue);
    expect(secondController.selection.baseOffset, 0);
    expect(secondController.selection.extentOffset, 5);
  });

  testWidgets('updates text when initialValue changes including null', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ReadOnlyTextField(initialValue: 'first value')),
      ),
    );

    expect(find.text('first value'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ReadOnlyTextField(initialValue: 'second value')),
      ),
    );
    await tester.pump();

    expect(find.text('second value'), findsOneWidget);
    expect(find.text('first value'), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ReadOnlyTextField(initialValue: null)),
      ),
    );
    await tester.pump();

    final controller = tester
        .widget<TextField>(find.byType(TextField))
        .controller!;
    expect(controller.text, '');
  });
}
