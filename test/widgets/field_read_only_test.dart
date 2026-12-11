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

  testWidgets(
    'ReadOnlyTextField reuses controller, updates on initialValue change, and disposes on unmount',
    (WidgetTester tester) async {
      Widget buildHarness(String? value, {TextStyle? style}) {
        return MaterialApp(
          home: Scaffold(
            body: ReadOnlyTextField(initialValue: value, style: style),
          ),
        );
      }

      await tester.pumpWidget(buildHarness('Initial Value'));

      final initialController = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(initialController.text, 'Initial Value');

      // Simulate user text selection and trigger a parent rebuild with the same value.
      initialController.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 7,
      );
      await tester.pumpWidget(
        buildHarness('Initial Value', style: const TextStyle(fontSize: 16)),
      );

      final rebuiltController = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(identical(rebuiltController, initialController), isTrue);
      expect(
        rebuiltController.selection,
        const TextSelection(baseOffset: 0, extentOffset: 7),
      );

      // Updating initialValue updates the controller text.
      await tester.pumpWidget(buildHarness('Updated Value'));
      expect(rebuiltController.text, 'Updated Value');
      expect(find.text('Updated Value'), findsOneWidget);

      // Updating initialValue to null clears the controller text.
      await tester.pumpWidget(buildHarness(null));
      expect(rebuiltController.text, '');

      // Unmounting disposes the controller.
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      expect(() => rebuiltController.addListener(() {}), throwsFlutterError);
    },
  );
}
