import 'package:apidash/consts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apidash/widgets/editor.dart';
import '../test_consts.dart';

void main() {
  testWidgets('Testing Editor', (tester) async {
    dynamic changedValue;
    await tester.pumpWidget(
      MaterialApp(
        title: 'Editor',
        theme: kThemeDataLight,
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: TextFieldEditor(
                  fieldKey: '2',
                  onChanged: (value) {
                    changedValue = value;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byKey(const Key("2")), findsOneWidget);
    expect(find.text(kHintContent), findsOneWidget);
    var txtForm = find.byKey(const Key("2"));
    await tester.enterText(txtForm, 'entering 123 for testing content body');
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.tap(txtForm);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    await tester.pump();
    await tester.pumpAndSettle();
    expect(changedValue, 'entering 123 for testing content body  ');
  });
  testWidgets('Testing Editor Dark theme', (tester) async {
    dynamic changedValue;
    await tester.pumpWidget(
      MaterialApp(
        title: 'Editor Dark',
        theme: kThemeDataDark,
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: TextFieldEditor(
                  fieldKey: '2',
                  onChanged: (value) {
                    changedValue = value;
                  },
                  initialValue: 'initial',
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('initial'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byKey(const Key("2")), findsOneWidget);
    expect(find.text(kHintContent), findsOneWidget);
    var txtForm = find.byKey(const Key("2"));
    await tester.enterText(txtForm, 'entering 123 for testing content body');
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.tap(txtForm);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    await tester.pump();
    await tester.pumpAndSettle();
    expect(changedValue, 'entering 123 for testing content body  ');

    // Test onTapOutside
    await tester.tapAt(
      const Offset(10, 10),
    ); // Tap somewhere outside the editor if possible
    await tester.pumpAndSettle();
  });

  testWidgets('Testing Editor onTapOutside', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const SizedBox(
                height: 100,
                width: 100,
                child: TextFieldEditor(fieldKey: 'editor_key'),
              ),
              GestureDetector(
                key: const Key('outside'),
                onTap: () {},
                child: const SizedBox(
                  height: 100,
                  width: 100,
                  child: Text('Outside'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('editor_key')));
    await tester.pumpAndSettle();

    // Tap outside to trigger onTapOutside
    await tester.tap(find.byKey(const Key('outside')));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Typing in the middle preserves cursor position when parent rebuilds with initialValue',
    (tester) async {
      String textValue = 'Hello World';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return TextFieldEditor(
                  fieldKey: 'cursor_preserve_key',
                  initialValue: textValue,
                  onChanged: (value) {
                    setState(() {
                      textValue = value;
                    });
                  },
                );
              },
            ),
          ),
        ),
      );

      final textFormFinder = find.byKey(const Key('cursor_preserve_key'));
      await tester.tap(textFormFinder);
      await tester.pump();

      final editable = tester.widget<EditableText>(
        find.descendant(
          of: textFormFinder,
          matching: find.byType(EditableText),
        ),
      );
      editable.controller.selection = const TextSelection.collapsed(offset: 6);
      await tester.pump();

      void typeCharAtCursor(String ch) {
        final current = editable.controller.value;
        final sel = current.selection;
        final nextText = current.text.replaceRange(sel.start, sel.end, ch);
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: nextText,
            selection: TextSelection.collapsed(offset: sel.start + ch.length),
          ),
        );
      }

      for (final ch in ['1', '2', '3']) {
        typeCharAtCursor(ch);
        await tester.pump();
      }

      expect(textValue, 'Hello 123World');
      expect(editable.controller.text, 'Hello 123World');
      expect(
        editable.controller.selection,
        const TextSelection.collapsed(offset: 9),
      );
    },
  );

  testWidgets(
    'Unrelated parent rebuild with unchanged initialValue does not overwrite active edits',
    (tester) async {
      late StateSetter parentSetState;
      String hintText = 'Hint A';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                parentSetState = setState;
                return TextFieldEditor(
                  fieldKey: 'unchanged_initial_key',
                  initialValue: 'foo',
                  hintText: hintText,
                );
              },
            ),
          ),
        ),
      );

      final textFormFinder = find.byKey(const Key('unchanged_initial_key'));
      await tester.enterText(textFormFinder, 'bar');
      await tester.pump();
      expect(find.text('bar'), findsOneWidget);

      parentSetState(() {
        hintText = 'Hint B';
      });
      await tester.pump();

      expect(find.text('bar'), findsOneWidget);
      expect(find.text('foo'), findsNothing);
    },
  );
}
