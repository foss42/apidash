import 'package:apidash/consts.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/screens/common_widgets/code_pane.dart';
import 'package:apidash/utils/utils.dart';
import 'package:apidash/widgets/widgets.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:apidash_design_system/apidash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  HistoryRequestModel historyEntry(
    String id,
    APIType apiType, {
    WebSocketRequestModel? ws,
    MQTTRequestModel? mqtt,
  }) => HistoryRequestModel(
    historyId: id,
    metaData: HistoryMetaModel(
      historyId: id,
      requestId: 'req-$id',
      timeStamp: DateTime.now(),
      method: HTTPVerb.get,
      url: 'example.com',
      apiType: apiType,
      responseStatus: 200,
    ),
    wsRequestModel: ws,
    mqttRequestModel: mqtt,
  );

  Future<void> pumpHistoryCodePane(
    WidgetTester tester,
    HistoryRequestModel entry,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedHistoryRequestModelProvider.overrideWith((ref) => entry),
        ],
        child: const MaterialApp(
          home: Scaffold(body: CodePane(isHistoryRequest: true)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('editor WebSocket code pane keeps the not-available card', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedRequestModelProvider.overrideWith(
            (ref) => RequestModel(
              id: 'ws-1',
              apiType: APIType.websocket,
              wsRequestModel: const WebSocketRequestModel(url: 'wss://a.b'),
            ),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: CodePane())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(kMsgCodegenWebSocketNotAvailable), findsOneWidget);
    expect(find.text('Raise Issue'), findsOneWidget);
    expect(find.text(kLabelGenerateCodeDashbot), findsNothing);
  });

  testWidgets('history WebSocket code pane offers DashBot codegen', (
    tester,
  ) async {
    await pumpHistoryCodePane(
      tester,
      historyEntry(
        'h-ws',
        APIType.websocket,
        ws: const WebSocketRequestModel(url: 'wss://a.b'),
      ),
    );

    expect(
      find.text('Code for WebSocket requests is generated with DashBot.'),
      findsOneWidget,
    );
    expect(find.text(kLabelGenerateCodeDashbot), findsOneWidget);
    expect(find.text('Raise Issue'), findsNothing);
  });

  testWidgets('history MQTT code pane offers DashBot codegen', (tester) async {
    await pumpHistoryCodePane(
      tester,
      historyEntry(
        'h-mqtt',
        APIType.mqtt,
        mqtt: const MQTTRequestModel(brokerUrl: 'broker.example'),
      ),
    );

    expect(find.text(APIType.mqtt.codegenViaDashbotMessage), findsOneWidget);
    expect(find.text(kLabelGenerateCodeDashbot), findsOneWidget);
    expect(find.text('Raise Issue'), findsNothing);
  });

  testWidgets('editor REST code pane resolves env vars and static auth', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          codegenLanguageStateProvider.overrideWith(
            (ref) => CodegenLanguage.curl,
          ),
          activeEnvironmentIdStateProvider.overrideWith((ref) => 'env-1'),
          availableEnvironmentVariablesStateProvider.overrideWith(
            (ref) => {
              'env-1': const [
                EnvironmentVariableModel(
                  key: 'API_TOKEN',
                  value: 'resolved-secret',
                  enabled: true,
                ),
              ],
            },
          ),
          selectedRequestModelProvider.overrideWith(
            (ref) => const RequestModel(
              id: 'rest-auth-1',
              apiType: APIType.rest,
              httpRequestModel: HttpRequestModel(
                method: HTTPVerb.get,
                url: 'https://httpbin.org/bearer',
                authModel: AuthModel(
                  type: APIAuthType.bearer,
                  bearer: AuthBearerModel(token: '{{API_TOKEN}}'),
                ),
              ),
            ),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: CodePane())),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    final previewer = tester.widget<CodeGenPreviewer>(
      find.byType(CodeGenPreviewer),
    );
    expect(
      previewer.code,
      contains("--header 'Authorization: Bearer resolved-secret'"),
    );
  });

  testWidgets('history REST code pane falls back to HistoryRequestModel auth', (
    tester,
  ) async {
    final entry = HistoryRequestModel(
      historyId: 'h-rest-auth',
      metaData: HistoryMetaModel(
        historyId: 'h-rest-auth',
        requestId: 'req-rest-auth',
        timeStamp: DateTime.now(),
        method: HTTPVerb.get,
        url: 'https://httpbin.org/bearer',
        apiType: APIType.rest,
        responseStatus: 200,
      ),
      httpRequestModel: const HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://httpbin.org/bearer',
      ),
      authModel: const AuthModel(
        type: APIAuthType.bearer,
        bearer: AuthBearerModel(token: 'history-secret'),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          codegenLanguageStateProvider.overrideWith(
            (ref) => CodegenLanguage.curl,
          ),
          availableEnvironmentVariablesStateProvider.overrideWith((ref) => {}),
          activeEnvironmentIdStateProvider.overrideWith((ref) => null),
          selectedHistoryRequestModelProvider.overrideWith((ref) => entry),
        ],
        child: const MaterialApp(
          home: Scaffold(body: CodePane(isHistoryRequest: true)),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    final previewer = tester.widget<CodeGenPreviewer>(
      find.byType(CodeGenPreviewer),
    );
    expect(
      previewer.code,
      contains("--header 'Authorization: Bearer history-secret'"),
    );
  });
}
