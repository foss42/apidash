import 'package:apidash/dashbot/constants.dart';
import 'package:apidash/dashbot/models/models.dart' show ChatMessage;
import 'package:apidash/dashbot/providers/providers.dart';
import 'package:apidash/dashbot/repository/repository.dart';
import 'package:apidash/dashbot/services/agent/prompt_builder.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../providers/helpers.dart';

class _MockRepo extends ChatRemoteRepository {
  @override
  Future<String?> sendChat({required AIRequestModel request}) async =>
      '{"explanation":"ok","actions":[]}';
}

class _PromptCapture extends PromptBuilder {
  String? lastSystemPrompt;

  @override
  String buildSystemPrompt(
    RequestModel? req,
    ChatMessageType type, {
    String? overrideLanguage,
    List<ChatMessage> history = const [],
  }) {
    return lastSystemPrompt = super.buildSystemPrompt(
      req,
      type,
      overrideLanguage: overrideLanguage,
      history: history,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await testSetUpTempDirForHive();
  });

  test('on the History page DashBot tasks use the selected history entry',
      () async {
    const wsUrl = 'wss://history.example.com/ws';
    final history = HistoryRequestModel(
      historyId: 'his-ws-1',
      metaData: HistoryMetaModel(
        historyId: 'his-ws-1',
        requestId: 'req-1',
        timeStamp: DateTime.now(),
        method: HTTPVerb.get,
        url: wsUrl,
        apiType: APIType.websocket,
        responseStatus: 101,
      ),
      wsRequestModel: const WebSocketRequestModel(url: wsUrl),
    );
    final promptCapture = _PromptCapture();
    final container = createContainer(
      overrides: [
        chatRepositoryProvider.overrideWithValue(_MockRepo()),
        settingsProvider.overrideWith(
          (ref) => ThemeStateNotifier(
            settingsModel: const SettingsModel(
              defaultAIModel: {
                'modelApiProvider': 'openai',
                'model': 'gpt-test',
                'apiKey': 'sk-test',
                'system_prompt': '',
                'user_prompt': '',
                'model_configs': [],
                'stream': false,
              },
            ),
          ),
        ),
        promptBuilderProvider.overrideWith((ref) => promptCapture),
        selectedRequestModelProvider.overrideWith((ref) => null),
        selectedHistoryRequestModelProvider.overrideWith((ref) => history),
        navRailIndexStateProvider.overrideWith((ref) => 2),
      ],
    );

    final vm = container.read(chatViewmodelProvider.notifier);
    await vm.sendTaskMessage(ChatMessageType.generateWsCode);

    expect(container.read(chatViewmodelProvider).chatSessions.keys,
        contains('his-ws-1'));
    expect(promptCapture.lastSystemPrompt, contains(wsUrl));
  });

  group('REST history entry vs the request selected in the editor', () {
    const historyUrl = 'https://history.example.com/orders';
    const editorUrl = 'https://editor.example.com/users';
    const substitutedEditorUrl = 'https://substituted.example.com/users';

    final history = HistoryRequestModel(
      historyId: 'his-rest-1',
      metaData: HistoryMetaModel(
        historyId: 'his-rest-1',
        requestId: 'req-old',
        timeStamp: DateTime.now(),
        method: HTTPVerb.post,
        url: historyUrl,
        apiType: APIType.rest,
        responseStatus: 500,
      ),
      httpRequestModel: const HttpRequestModel(
        method: HTTPVerb.post,
        url: historyUrl,
        body: '{"from":"HISTORY"}',
      ),
      httpResponseModel: const HttpResponseModel(
        statusCode: 500,
        body: 'HISTORY_500_BODY',
      ),
    );
    const editorRequest = RequestModel(
      id: 'req-editor',
      httpRequestModel: HttpRequestModel(
        method: HTTPVerb.get,
        url: editorUrl,
      ),
    );

    /// Runs the "Debug error" task and returns the system prompt DashBot built.
    Future<String?> debugErrorPrompt({
      required int navRailIndex,
      RequestModel? editorSelection,
      HistoryRequestModel? historySelection,
      HttpRequestModel? substitutedEditorRequest,
    }) async {
      final promptCapture = _PromptCapture();
      final container = createContainer(
        overrides: [
          chatRepositoryProvider.overrideWithValue(_MockRepo()),
          settingsProvider.overrideWith(
            (ref) => ThemeStateNotifier(
              settingsModel: const SettingsModel(
                defaultAIModel: {
                  'modelApiProvider': 'openai',
                  'model': 'gpt-test',
                  'apiKey': 'sk-test',
                  'system_prompt': '',
                  'user_prompt': '',
                  'model_configs': [],
                  'stream': false,
                },
              ),
            ),
          ),
          promptBuilderProvider.overrideWith((ref) => promptCapture),
          selectedRequestModelProvider.overrideWith((ref) => editorSelection),
          selectedSubstitutedHttpRequestModelProvider
              .overrideWith((ref) => substitutedEditorRequest),
          selectedHistoryRequestModelProvider
              .overrideWith((ref) => historySelection),
          navRailIndexStateProvider.overrideWith((ref) => navRailIndex),
        ],
      );
      await container
          .read(chatViewmodelProvider.notifier)
          .sendTaskMessage(ChatMessageType.debugError);
      return promptCapture.lastSystemPrompt;
    }

    test('History page uses the history entry request, not the editor request',
        () async {
      final prompt = await debugErrorPrompt(
        navRailIndex: 2,
        editorSelection: editorRequest,
        historySelection: history,
        substitutedEditorRequest: editorRequest.httpRequestModel,
      );

      expect(prompt, contains(historyUrl));
      expect(prompt, contains('HISTORY_500_BODY'));
      expect(prompt, isNot(contains(editorUrl)));
    });

    test('History page keeps the history entry URL when the editor is empty',
        () async {
      final prompt = await debugErrorPrompt(
        navRailIndex: 2,
        historySelection: history,
      );

      expect(prompt, contains(historyUrl));
    });

    test('editor page still uses the substituted editor request', () async {
      final prompt = await debugErrorPrompt(
        navRailIndex: 0,
        editorSelection: editorRequest,
        historySelection: history,
        substitutedEditorRequest: const HttpRequestModel(
          method: HTTPVerb.get,
          url: substitutedEditorUrl,
        ),
      );

      expect(prompt, contains(substitutedEditorUrl));
      expect(prompt, isNot(contains(historyUrl)));
    });

    test('History page without a selected entry falls back to the editor',
        () async {
      final prompt = await debugErrorPrompt(
        navRailIndex: 2,
        editorSelection: editorRequest,
        substitutedEditorRequest: const HttpRequestModel(
          method: HTTPVerb.get,
          url: substitutedEditorUrl,
        ),
      );

      expect(prompt, contains(substitutedEditorUrl));
    });
  });
}
