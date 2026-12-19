import 'package:apidash/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

Widget cellFieldApp(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? kThemeDataLight,
    home: Scaffold(body: child),
  );
}

void main() {
  group('CellField', () {
    testWidgets('renders the initial value with keyId as the field key', (
      tester,
    ) async {
      await tester.pumpWidget(
        cellFieldApp(
          const CellField(
            keyId: 'cell-1',
            initialValue: 'initial value',
            hintText: 'Enter a value',
          ),
        ),
      );

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.byKey(const Key('cell-1')), findsOneWidget);
      expect(find.text('initial value'), findsOneWidget);
    });

    testWidgets('shows the hint text when there is no initial value', (
      tester,
    ) async {
      await tester.pumpWidget(
        cellFieldApp(
          const CellField(keyId: 'cell-2', hintText: 'Enter a value'),
        ),
      );

      expect(find.text('Enter a value'), findsOneWidget);
    });

    testWidgets('calls onChanged with the typed text', (tester) async {
      String? changedValue;
      await tester.pumpWidget(
        cellFieldApp(
          CellField(
            keyId: 'cell-3',
            onChanged: (value) => changedValue = value,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('cell-3')), 'typed text');
      await tester.pump();

      expect(changedValue, 'typed text');
    });

    testWidgets('rebuilds the field when initialValue changes', (tester) async {
      await tester.pumpWidget(
        cellFieldApp(const CellField(keyId: 'cell-4', initialValue: 'first')),
      );
      expect(find.text('first'), findsOneWidget);

      await tester.pumpWidget(
        cellFieldApp(const CellField(keyId: 'cell-4', initialValue: 'second')),
      );
      await tester.pump();

      expect(find.text('first'), findsNothing);
      expect(find.text('second'), findsOneWidget);
    });

    testWidgets('forwards hint text and sizes it from the theme bodySmall', (
      tester,
    ) async {
      await tester.pumpWidget(
        cellFieldApp(
          const CellField(keyId: 'cell-5', hintText: 'Hint from theme'),
        ),
      );

      final context = tester.element(find.byType(CellField));
      final bodySmallSize = Theme.of(context).textTheme.bodySmall?.fontSize;
      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.decoration?.hintText, 'Hint from theme');
      expect(textField.decoration?.hintStyle?.fontSize, bodySmallSize);
    });

    testWidgets('uses the provided colorScheme for text styling', (
      tester,
    ) async {
      final customScheme = ColorScheme.fromSeed(seedColor: Colors.deepOrange);
      await tester.pumpWidget(
        cellFieldApp(
          CellField(
            keyId: 'cell-6',
            initialValue: 'themed',
            colorScheme: customScheme,
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.style?.color, customScheme.onSurface);
    });

    testWidgets('renders with both light and dark themes', (tester) async {
      for (final theme in [kThemeDataLight, kThemeDataDark]) {
        await tester.pumpWidget(
          cellFieldApp(
            const CellField(keyId: 'cell-7', initialValue: 'themed value'),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('themed value'), findsOneWidget);
        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(textField.style?.color, theme.colorScheme.onSurface);
      }
    });

    testWidgets('fills narrow and wide layouts without overflowing', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        cellFieldApp(const CellField(keyId: 'cell-8', initialValue: 'narrow')),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TextFormField)).width, 320);

      tester.view.physicalSize = const Size(1200, 800);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TextFormField)).width, 1200);
    });
  });
}
