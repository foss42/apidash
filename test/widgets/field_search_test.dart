import 'package:apidash/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

Widget searchFieldApp(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? kThemeDataLight,
    home: Scaffold(body: child),
  );
}

BoxDecoration searchFieldDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.descendant(
      of: find.byType(SearchField),
      matching: find.byType(Container),
    ),
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  group('SearchField', () {
    testWidgets('renders the default hint and search icon', (tester) async {
      await tester.pumpWidget(searchFieldApp(const SearchField()));

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('renders a custom hint text', (tester) async {
      await tester.pumpWidget(
        searchFieldApp(const SearchField(hintText: 'Find a request')),
      );

      expect(find.text('Find a request'), findsOneWidget);
    });

    testWidgets('uses the default height and honours a custom height', (
      tester,
    ) async {
      await tester.pumpWidget(searchFieldApp(const SearchField()));
      expect(tester.getSize(find.byType(SearchField)).height, 36);

      await tester.pumpWidget(searchFieldApp(const SearchField(height: 48)));
      expect(tester.getSize(find.byType(SearchField)).height, 48);
    });

    testWidgets('draws the container border and padding from the theme', (
      tester,
    ) async {
      await tester.pumpWidget(searchFieldApp(const SearchField()));

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(SearchField),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration! as BoxDecoration;

      expect(container.padding, const EdgeInsets.symmetric(horizontal: 8));
      expect(decoration.borderRadius, BorderRadius.circular(8));
      expect(
        (decoration.border! as Border).top.color,
        kThemeDataLight.colorScheme.surfaceContainerHighest,
      );
    });

    testWidgets('calls onChanged with the typed text', (tester) async {
      String? changedValue;
      await tester.pumpWidget(
        searchFieldApp(SearchField(onChanged: (value) => changedValue = value)),
      );

      await tester.enterText(find.byType(TextField), 'query');
      await tester.pump();

      expect(changedValue, 'query');
    });

    testWidgets('keeps the provided controller in sync', (tester) async {
      final controller = TextEditingController(text: 'preset');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        searchFieldApp(SearchField(controller: controller)),
      );

      expect(find.text('preset'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'typed');
      await tester.pump();

      expect(controller.text, 'typed');
    });

    testWidgets('removes focus when tapping outside', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        searchFieldApp(
          Column(
            children: [
              Focus(focusNode: focusNode, child: const SearchField()),
              const Text('Outside'),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      final gesture = await tester.createGesture();
      await gesture.down(tester.getCenter(find.text('Outside')));
      await tester.pump();

      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('renders with both light and dark themes', (tester) async {
      for (final theme in [kThemeDataLight, kThemeDataDark]) {
        await tester.pumpWidget(
          searchFieldApp(const SearchField(), theme: theme),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.search), findsOneWidget);
        expect(find.text('Search'), findsOneWidget);
        expect(
          (searchFieldDecoration(tester).border! as Border).top.color,
          theme.colorScheme.surfaceContainerHighest,
        );
        final context = tester.element(find.byType(SearchField));
        expect(
          tester.widget<TextField>(find.byType(TextField)).style,
          Theme.of(context).textTheme.bodyMedium,
        );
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

      await tester.pumpWidget(searchFieldApp(const SearchField()));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SearchField)).width, 320);

      tester.view.physicalSize = const Size(1200, 800);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SearchField)).width, 1200);
    });
  });
}
