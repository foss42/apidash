import 'package:apidash/consts.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/screens/envvar/editor_pane/variables_pane.dart';
import 'package:apidash/services/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHiveHandler extends Mock implements HiveHandler {}

void main() {
  testWidgets(
    'Typing continuously into Add Variable keeps focus and enters full variable name',
    (tester) async {
      final mockHiveHandler = MockHiveHandler();
      when(() => mockHiveHandler.getEnvironmentIds()).thenReturn(null);

      final container = ProviderContainer(
        overrides: [
          environmentsStateNotifierProvider.overrideWith(
            (ref) => EnvironmentsStateNotifier(ref, mockHiveHandler),
          ),
          environmentSequenceProvider.overrideWith(
            (ref) => [kGlobalEnvironmentId],
          ),
          selectedEnvironmentIdStateProvider.overrideWith(
            (ref) => kGlobalEnvironmentId,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: EditEnvironmentVariables()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addVariableFinder = find.widgetWithText(
        TextFormField,
        kHintAddVariable,
      );
      expect(addVariableFinder, findsOneWidget);

      await tester.tap(addVariableFinder);
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isTrue);

      // Type 'B' without re-tapping; a new trailing row is added.
      tester.testTextInput.enterText('B');
      await tester.pump();

      // The first row's field must keep focus and an active text input client.
      final firstField = find.byType(TextFormField).first;
      final editable = tester.widget<EditableText>(
        find.descendant(of: firstField, matching: find.byType(EditableText)),
      );
      expect(tester.testTextInput.hasAnyClients, isTrue);
      expect(editable.focusNode.hasFocus, isTrue);
      expect(editable.controller.text, 'B');

      // Continue typing 'ASE_URL' into the active input client without re-tapping.
      tester.testTextInput.enterText('${editable.controller.text}ASE_URL');
      await tester.pump();

      expect(editable.focusNode.hasFocus, isTrue);
      expect(find.text('BASE_URL'), findsOneWidget);
      final env = container.read(selectedEnvironmentModelProvider);
      expect(env?.values.first.key, 'BASE_URL');
    },
  );
}
