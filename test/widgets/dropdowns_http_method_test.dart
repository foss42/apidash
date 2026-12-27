import 'package:apidash_core/apidash_core.dart';
import 'package:apidash_design_system/apidash_design_system.dart'
    show GoogleFonts, kCodeStyle;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apidash/widgets/widgets.dart';
import '../test_consts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Load the menu font before the first test to avoid a late relayout.
    await GoogleFonts.pendingFonts([kCodeStyle]);
  });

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
    await tester.pumpAndSettle();

    await tester.tap(find.text('PUT').last);
    await tester.pumpAndSettle();

    expect(changedValue, HTTPVerb.put);
  });

  testWidgets(
    'HTTP method menu shows full verbs and reports the selected verb',
    (tester) async {
      final changes = <HTTPVerb?>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: kThemeDataDark,
          home: Scaffold(
            body: Center(
              child: DropdownButtonHttpMethod(
                method: HTTPVerb.get,
                onChanged: changes.add,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('GET'));
      await tester.pumpAndSettle();

      // The closed button also contains offstage items. Check the open menu.
      for (final verb in HTTPVerb.values) {
        expect(
          find.text(verb.name.toUpperCase()).hitTestable(),
          findsOneWidget,
        );
      }
      expect(changes, isEmpty);

      await tester.tap(find.text('OPTIONS').hitTestable());
      await tester.pumpAndSettle();
      expect(changes, [HTTPVerb.options]);
    },
  );
}
