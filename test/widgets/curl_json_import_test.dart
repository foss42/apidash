import 'dart:convert';
import 'dart:typed_data';
import 'package:apidash/consts.dart';
import 'package:apidash/importer/import_dialog.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/widgets/drag_and_drop_area.dart';
import 'package:apidash/screens/home_page/editor_pane/url_card/dropdown_button_http_method.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../screens/home_page/editor_pane/test_utils.dart';

class _RecordingCollectionNotifier extends MockCollectionStateNotifier {
  _RecordingCollectionNotifier() : super(<String, RequestModel>{});
  final List<HttpRequestModel> imported = [];
  @override
  void addRequestModel(HttpRequestModel model, {String? name}) {
    imported.add(model);
    state = {
      'imported': RequestModel(
        id: 'imported',
        name: name ?? '',
        httpRequestModel: model,
      ),
    };
  }
}

void main() {
  testWidgets(
    'cURL import dialog preserves POST method, JSON body and headers for --json',
    (tester) async {
      final collection = _RecordingCollectionNotifier();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            collectionStateNotifierProvider.overrideWith((ref) => collection),
            importFormatStateProvider.overrideWith((ref) => ImportFormat.curl),
            selectedIdStateProvider.overrideWith((ref) => 'imported'),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, child) {
                  return Column(
                    children: [
                      ElevatedButton(
                        onPressed: () => importToCollectionPane(
                          context,
                          ref,
                          ScaffoldMessenger.of(context),
                        ),
                        child: const Text('Import request'),
                      ),
                      if (ref
                              .watch(collectionStateNotifierProvider)
                              ?.containsKey('imported') ==
                          true)
                        const DropdownButtonHTTPMethod(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Import request'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('cURL'), findsOneWidget);
      final command =
          r'''curl 'https://example.com/echo' --json '{"name":"test"}' ''';
      final file = XFile.fromData(
        Uint8List.fromList(utf8.encode(command)),
        name: 'json-request.curl',
      );
      // Simulate the selected file using the same callback invoked by the real dialog.
      tester
          .widget<DragAndDropArea>(find.byType(DragAndDropArea))
          .onFileDropped!(file);
      await tester.pumpAndSettle();
      expect(collection.imported, hasLength(1));
      final model = collection.imported.single;
      expect(model.method, HTTPVerb.post);
      expect(model.url, 'https://example.com/echo');
      expect(model.body, '{"name":"test"}');
      expect(model.bodyContentType, ContentType.json);
      expect(
        model.headersMap.map(
          (name, value) => MapEntry(name.toLowerCase(), value),
        ),
        {'content-type': 'application/json', 'accept': 'application/json'},
      );
      expect(find.text('Successfully imported 1 requests'), findsOneWidget);
      expect(find.byType(DropdownButtonHTTPMethod), findsOneWidget);
      final dropdown = tester.widget<DropdownButton<HTTPVerb>>(
        find.byType(DropdownButton<HTTPVerb>),
      );
      expect(dropdown.value, HTTPVerb.post);
    },
  );
}
