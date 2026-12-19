import 'package:apidash/utils/utils.dart';
import 'package:apidash/widgets/widgets.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

Future<void> pumpHttpMethodDropdown(
  WidgetTester tester, {
  HTTPVerb? method,
  void Function(HTTPVerb?)? onChanged,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? kThemeDataLight,
      home: Scaffold(
        body: Center(
          child: DropdownButtonHttpMethod(method: method, onChanged: onChanged),
        ),
      ),
    ),
  );
}

Future<void> openHttpMethodDropdown(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.unfold_more_rounded));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

EdgeInsets httpMethodItemPadding(WidgetTester tester, int index) {
  final item = tester.widget<DropdownMenuItem<HTTPVerb>>(
    find.byType(DropdownMenuItem<HTTPVerb>, skipOffstage: false).at(index),
  );
  return (item.child as Padding).padding as EdgeInsets;
}

void main() {
  testWidgets('Testing Dropdown for Http Method', (tester) async {
    dynamic changedValue;
    await tester.pumpWidget(
      MaterialApp(
        title: 'Dropdown Http method testing',
        theme: kThemeDataLight,
        home: Scaffold(
          body: Center(
            child: Column(
              children: [
                DropdownButtonHttpMethod(
                  method: HTTPVerb.post,
                  onChanged: (value) {
                    changedValue = value!;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.unfold_more_rounded), findsOneWidget);
    expect(find.byType(DropdownButton<HTTPVerb>), findsOneWidget);
    expect(
      (tester.widget(find.byType(DropdownButton<HTTPVerb>)) as DropdownButton)
          .value,
      equals(HTTPVerb.post),
    );

    await tester.tap(find.text('POST'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('PUT').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(changedValue, HTTPVerb.put);
  });

  group('DropdownButtonHttpMethod', () {
    testWidgets('renders the selected method and every method option', (
      tester,
    ) async {
      await pumpHttpMethodDropdown(tester, method: HTTPVerb.get);

      final dropdown = tester.widget<DropdownButton<HTTPVerb>>(
        find.byType(DropdownButton<HTTPVerb>),
      );
      expect(dropdown.value, HTTPVerb.get);

      for (final verb in HTTPVerb.values) {
        expect(
          find.text(verb.name.toUpperCase(), skipOffstage: false),
          findsOneWidget,
        );
      }
    });

    testWidgets('reports the selected method through onChanged', (
      tester,
    ) async {
      HTTPVerb? changedValue;
      await pumpHttpMethodDropdown(
        tester,
        method: HTTPVerb.get,
        onChanged: (value) => changedValue = value,
      );

      await openHttpMethodDropdown(tester);

      await tester.tap(find.text('DELETE').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(changedValue, HTTPVerb.delete);
    });

    testWidgets('allows a selection when no method is initially set', (
      tester,
    ) async {
      HTTPVerb? changedValue;
      await pumpHttpMethodDropdown(
        tester,
        onChanged: (value) => changedValue = value,
      );

      final dropdown = tester.widget<DropdownButton<HTTPVerb>>(
        find.byType(DropdownButton<HTTPVerb>),
      );
      expect(dropdown.value, isNull);

      await openHttpMethodDropdown(tester);

      await tester.tap(find.text('POST').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(changedValue, HTTPVerb.post);
    });

    testWidgets('styles every option with the method color for the theme', (
      tester,
    ) async {
      for (final theme in [kThemeDataLight, kThemeDataDark]) {
        await pumpHttpMethodDropdown(
          tester,
          method: HTTPVerb.get,
          theme: theme,
        );
        await tester.pumpAndSettle();

        for (final verb in HTTPVerb.values) {
          final text = tester.widget<Text>(
            find.text(verb.name.toUpperCase(), skipOffstage: false),
          );
          expect(text.style?.fontWeight, FontWeight.bold);
          expect(
            text.style?.color,
            getAPIColor(
              APIType.rest,
              method: verb,
              brightness: theme.brightness,
            ),
          );
        }
      }
    });

    testWidgets('uses a wider item padding on medium and larger windows', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await pumpHttpMethodDropdown(tester);
      expect(httpMethodItemPadding(tester, 0).left, 8);

      tester.view.physicalSize = const Size(1000, 800);
      await tester.pump();

      expect(httpMethodItemPadding(tester, 0).left, 16);
    });
  });
}
