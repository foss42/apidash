import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apidash/widgets/widgets.dart';
import 'package:apidash/consts.dart';
import '../test_consts.dart';

void main() {
  testWidgets('Testing URL Field', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'URL Field',
        theme: kThemeDataDark,
        home: const Scaffold(
          body: Column(children: [URLField(selectedId: '2')]),
        ),
      ),
    );

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byKey(const Key("url-2")), findsOneWidget);
    expect(find.byKey(const Key("2")), findsNothing);
    expect(find.text(kHintTextUrlCard), findsOneWidget);
    var txtForm = find.byKey(const Key("url-2"));
    await tester.enterText(txtForm, 'entering 123');
    await tester.pump();
    expect(find.text('entering 123'), findsOneWidget);
  });
  testWidgets('Testing Cell Field', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'CellField',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: Column(
            children: [
              CellField(
                keyId: "4",
                hintText: "Passing some hint text",
                initialValue: '2',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byKey(const Key("4")), findsOneWidget);
    expect(find.text("2"), findsOneWidget);

    var txtField = find.byKey(const Key("4"));
    await tester.enterText(txtField, '');
    await tester.pumpAndSettle();

    expect(find.text("Passing some hint text"), findsOneWidget);
    await tester.enterText(txtField, 'entering 123 for cell field');
    await tester.pumpAndSettle();
    expect(find.text('entering 123 for cell field'), findsOneWidget);
  });

  testWidgets('Cell Field reports each edit, including clearing the value', (
    tester,
  ) async {
    final edits = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CellField(
            keyId: 'variable-value',
            initialValue: 'original',
            onChanged: edits.add,
          ),
        ),
      ),
    );

    final field = find.byKey(const Key('variable-value'));
    await tester.enterText(field, 'updated');
    await tester.enterText(field, '');
    expect(edits, ['updated', '']);
  });

  testWidgets('Cell Field discards a draft when the cell identity changes', (
    tester,
  ) async {
    Future<void> showCell(String keyId) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CellField(keyId: keyId, initialValue: 'shared value'),
        ),
      ),
    );

    await showCell('development');
    await tester.enterText(find.byKey(const Key('development')), 'draft');
    await showCell('development');
    expect(find.text('draft'), findsOneWidget);

    await showCell('production');
    expect(find.text('draft'), findsNothing);
    expect(find.text('shared value'), findsOneWidget);
  });

  testWidgets('Cell Field refreshes when initialValue changes', (tester) async {
    // Build widget with initial value "first value"
    await tester.pumpWidget(
      MaterialApp(
        title: 'CellField',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: Column(
            children: [
              CellField(keyId: "test-field", initialValue: "first value"),
            ],
          ),
        ),
      ),
    );

    // Verify initial value is displayed
    expect(find.text("first value"), findsOneWidget);

    // Rebuild widget with new initialValue "second value"
    await tester.pumpWidget(
      MaterialApp(
        title: 'CellField',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: Column(
            children: [
              CellField(keyId: "test-field", initialValue: "second value"),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify the widget refreshed and displays the new value
    expect(find.text("second value"), findsOneWidget);
    expect(find.text("first value"), findsNothing);
  });

  testWidgets('URL Field sends request on enter keystroke', (tester) async {
    bool wasSubmitCalled = false;

    void testSubmit(String val) {
      wasSubmitCalled = true;
    }

    await tester.pumpWidget(
      MaterialApp(
        title: 'URL Field',
        theme: kThemeDataDark,
        home: Scaffold(
          body: Column(
            children: [URLField(selectedId: '2', onFieldSubmitted: testSubmit)],
          ),
        ),
      ),
    );

    // ensure URLField is blank
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.textContaining('Enter API endpoint '), findsOneWidget);
    expect(wasSubmitCalled, false);

    // modify value and press enter
    var txtForm = find.byKey(const Key("url-2"));
    await tester.enterText(txtForm, 'entering 123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    // check if value was updated
    expect(wasSubmitCalled, true);
  });

  testWidgets('URL Field unfocuses on tap outside', (tester) async {
    final FocusNode focusNode = FocusNode();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Focus(
                focusNode: focusNode,
                child: const URLField(selectedId: '2'),
              ),
              const Text('Outside'),
            ],
          ),
        ),
      ),
    );

    // Focus the URL field
    var txtForm = find.byKey(const Key("url-2"));
    await tester.tap(txtForm);
    await tester.pump();
    expect(focusNode.hasFocus, true);

    // Tap outside
    await tester.tap(find.text('Outside'));
    await tester.pump();

    // Tap outside using PointerDownEvent to specifically trigger onTapOutside logic
    final gesture = await tester.createGesture();
    await gesture.down(tester.getCenter(find.text('Outside')));
    await tester.pump();

    expect(focusNode.hasFocus, false);
  });
}
