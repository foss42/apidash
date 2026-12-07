import 'package:apidash/widgets/dropdown_http_method.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_consts.dart';

void main() {
  group('DropdownButtonHttpMethod Tests', () {
    testWidgets('renders selected HTTPVerb in uppercase', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataLight,
          home: const Scaffold(
            body: DropdownButtonHttpMethod(method: HTTPVerb.post),
          ),
        ),
      );

      expect(find.text('POST'), findsOneWidget);
    });

    testWidgets('opens dropdown menu with all HTTPVerb options and calls onChanged', (
      tester,
    ) async {
      HTTPVerb? selectedMethod = HTTPVerb.get;

      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataLight,
          home: Scaffold(
            body: DropdownButtonHttpMethod(
              method: selectedMethod,
              onChanged: (value) {
                selectedMethod = value;
              },
            ),
          ),
        ),
      );

      expect(find.text('GET'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonHttpMethod));
      await tester.pumpAndSettle();

      for (final verb in HTTPVerb.values) {
        expect(find.text(verb.name.toUpperCase()), findsWidgets);
      }

      await tester.tap(find.text('DELETE').last);
      await tester.pumpAndSettle();

      expect(selectedMethod, HTTPVerb.delete);
    });

    testWidgets('renders in dark theme and medium window layout', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(600, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataDark,
          home: const Scaffold(
            body: DropdownButtonHttpMethod(method: HTTPVerb.put),
          ),
        ),
      );

      expect(find.text('PUT'), findsOneWidget);
    });
  });
}
