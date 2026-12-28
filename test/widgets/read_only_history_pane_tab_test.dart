import 'package:apidash/models/models.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/screens/history/history_widgets/his_request_pane.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:extended_text_field/extended_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_field_editor/json_field_editor.dart';

void main() {
  for (final json in [false, true]) {
    testWidgets(
      'History preserves read-only ${json ? 'JSON' : 'text'} on Tab',
      (tester) async {
        final original = json ? '{"name":"Ada"}' : 'Original request body';
        final history = HistoryRequestModel(
          historyId: '1',
          metaData: HistoryMetaModel(
            historyId: '1',
            requestId: 'req-1',
            timeStamp: DateTime(2026, 12, 27),
            method: HTTPVerb.post,
            url: 'https://example.com',
            apiType: APIType.rest,
            responseStatus: 200,
          ),
          httpRequestModel: HttpRequestModel(
            url: 'https://example.com',
            method: HTTPVerb.post,
            body: original,
            bodyContentType: json ? ContentType.json : ContentType.text,
          ),
          httpResponseModel: HttpResponseModel(statusCode: 200),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              selectedHistoryRequestModelProvider.overrideWith(
                (ref) => history,
              ),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: Column(
                  children: [
                    const Expanded(child: HisRequestBody()),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Next control'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final editable = json
            ? find.byWidgetPredicate(
                (widget) => widget is ExtendedTextField && widget is! JsonField,
              )
            : find.byType(EditableText);
        expect(editable, findsOneWidget);
        await tester.tap(editable);
        await tester.pumpAndSettle();
        final field = tester.widget(editable);
        final controller = json
            ? (field as ExtendedTextField).controller!
            : (field as EditableText).controller;
        final focusNode = json
            ? (field as ExtendedTextField).focusNode!
            : (field as EditableText).focusNode;
        expect(focusNode.hasFocus, isTrue);
        expect(controller.text, original);
        controller.selection = TextSelection.collapsed(offset: original.length);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(controller.text, original);
        expect(focusNode.hasFocus, isFalse);
      },
    );
  }
}
