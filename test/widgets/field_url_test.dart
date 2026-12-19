import 'package:apidash/consts.dart';
import 'package:apidash/widgets/widgets.dart';
import 'package:apidash_design_system/apidash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

Widget urlFieldApp(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? kThemeDataLight,
    home: Scaffold(body: child),
  );
}

void main() {
  group('URLField', () {
    testWidgets('renders the default url hint', (tester) async {
      await tester.pumpWidget(urlFieldApp(const URLField(selectedId: '1')));

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text(kHintTextUrlCard), findsOneWidget);
    });

    testWidgets('renders a custom hint and initial value', (tester) async {
      await tester.pumpWidget(
        urlFieldApp(
          const URLField(
            selectedId: '2',
            initialValue: 'https://api.apidash.dev',
            hintText: 'Paste an endpoint',
          ),
        ),
      );

      expect(find.text('https://api.apidash.dev'), findsOneWidget);
      expect(find.text('Paste an endpoint'), findsOneWidget);
    });

    testWidgets('keys the field by selectedId', (tester) async {
      await tester.pumpWidget(urlFieldApp(const URLField(selectedId: 'abc')));

      expect(find.byKey(const Key('url-abc')), findsOneWidget);
      expect(find.byKey(const Key('abc')), findsNothing);
    });

    testWidgets('calls onChanged with the typed text', (tester) async {
      String? changedValue;
      await tester.pumpWidget(
        urlFieldApp(
          URLField(selectedId: '3', onChanged: (value) => changedValue = value),
        ),
      );

      await tester.enterText(find.byKey(const Key('url-3')), 'https://x.dev');
      await tester.pump();

      expect(changedValue, 'https://x.dev');
    });

    testWidgets('calls onFieldSubmitted with the submitted text', (
      tester,
    ) async {
      String? submittedValue;
      await tester.pumpWidget(
        urlFieldApp(
          URLField(
            selectedId: '4',
            onFieldSubmitted: (value) => submittedValue = value,
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('url-4')),
        'https://submit.dev',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(submittedValue, 'https://submit.dev');
    });

    testWidgets('removes focus when tapping outside', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        urlFieldApp(
          Column(
            children: [
              Focus(
                focusNode: focusNode,
                child: const URLField(selectedId: '5'),
              ),
              const Text('Outside'),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('url-5')));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      final gesture = await tester.createGesture();
      await gesture.down(tester.getCenter(find.text('Outside')));
      await tester.pump();

      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('resets the field when selectedId changes', (tester) async {
      await tester.pumpWidget(
        urlFieldApp(
          const URLField(selectedId: '6', initialValue: 'https://first.dev'),
        ),
      );
      expect(find.text('https://first.dev'), findsOneWidget);

      await tester.pumpWidget(
        urlFieldApp(
          const URLField(selectedId: '7', initialValue: 'https://second.dev'),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('url-6')), findsNothing);
      expect(find.byKey(const Key('url-7')), findsOneWidget);
      expect(find.text('https://second.dev'), findsOneWidget);
      expect(find.text('https://first.dev'), findsNothing);
    });

    testWidgets('renders with both light and dark themes', (tester) async {
      for (final theme in [kThemeDataLight, kThemeDataDark]) {
        await tester.pumpWidget(
          urlFieldApp(const URLField(selectedId: '8'), theme: theme),
        );
        await tester.pumpAndSettle();

        final textField = tester.widget<TextField>(find.byType(TextField));

        expect(textField.style, kCodeStyle);
        expect(
          textField.decoration?.hintStyle?.color,
          theme.colorScheme.outlineVariant,
        );
        expect(textField.decoration?.hintStyle?.fontSize, kCodeStyle.fontSize);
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

      await tester.pumpWidget(urlFieldApp(const URLField(selectedId: '9')));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TextFormField)).width, 320);

      tester.view.physicalSize = const Size(1200, 800);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TextFormField)).width, 1200);
    });
  });
}
