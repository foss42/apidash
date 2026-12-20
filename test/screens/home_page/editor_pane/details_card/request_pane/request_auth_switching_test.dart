import 'package:apidash/models/models.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/screens/common_widgets/auth/auth_page.dart';
import 'package:apidash/screens/common_widgets/env_trigger_field.dart';
import 'package:apidash/screens/common_widgets/envfield_auth.dart';
import 'package:apidash/screens/history/history_widgets/his_request_pane.dart';
import 'package:apidash/screens/home_page/editor_pane/details_card/request_pane/request_auth.dart';
import 'package:apidash/screens/home_page/editor_pane/details_card/request_pane/request_auth_grpc.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_portal/flutter_portal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../providers/helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await testSetUpTempDirForHive();
  });

  Finder tokenField() => find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is EnvAuthField && (w.title ?? w.hintText) == 'Token',
    ),
    matching: find.byType(EnvironmentTriggerField),
  );

  String fieldText(WidgetTester tester, Finder f) =>
      tester.state<EnvironmentTriggerFieldState>(f).controller.text;

  Future<void> typeInto(WidgetTester tester, Finder f, String text) async {
    final st = tester.state<EnvironmentTriggerFieldState>(f);
    final w = tester.widget<EnvironmentTriggerField>(f);
    st.controller.text = text;
    w.onChanged?.call(text);
    await tester.pump();
  }

  Future<ProviderContainer> pumpWithChild(
    WidgetTester tester,
    Widget child,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Portal(child: Scaffold(body: child)),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Portal)),
    );
    container.read(collectionStateNotifierProvider.notifier);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'EditAuthType updates displayed credentials when switching requests with same Auth type and isolates edits',
    (WidgetTester tester) async {
      final container = await pumpWithChild(tester, const EditAuthType());
      final notifier = container.read(collectionStateNotifierProvider.notifier);

      final idA = container.read(selectedIdStateProvider)!;
      notifier.update(
        id: idA,
        authModel: const AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'token-A'),
        ),
      );
      await tester.pumpAndSettle();
      expect(fieldText(tester, tokenField()), 'token-A');

      notifier.add();
      final idB = container.read(selectedIdStateProvider)!;
      notifier.update(
        id: idB,
        authModel: const AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'token-B'),
        ),
      );
      await tester.pumpAndSettle();
      expect(fieldText(tester, tokenField()), 'token-B');

      // Typing on Request B preserves field state and isolates edits from Request A.
      final stateBeforeEdit = tester.state<EnvironmentTriggerFieldState>(
        tokenField(),
      );
      await typeInto(tester, tokenField(), 'token-B-edited ');
      final stateAfterEdit = tester.state<EnvironmentTriggerFieldState>(
        tokenField(),
      );
      expect(identical(stateBeforeEdit, stateAfterEdit), isTrue);
      expect(fieldText(tester, tokenField()), 'token-B-edited ');
      expect(
        notifier
            .getRequestModel(idA)
            ?.httpRequestModel
            ?.authModel
            ?.bearer
            ?.token,
        'token-A',
      );
      expect(
        notifier
            .getRequestModel(idB)
            ?.httpRequestModel
            ?.authModel
            ?.bearer
            ?.token,
        'token-B-edited',
      );

      // Switching back to Request A immediately shows Request A's token.
      container.read(selectedIdStateProvider.notifier).state = idA;
      await tester.pumpAndSettle();
      expect(fieldText(tester, tokenField()), 'token-A');

      // Passing null to updateAuthData persists APIAuthType.none instead of null.
      final authPage = tester.widget<AuthPage>(find.byType(AuthPage));
      authPage.updateAuthData?.call(null);
      await tester.pumpAndSettle();
      expect(
        notifier.getRequestModel(idA)?.httpRequestModel?.authModel,
        const AuthModel(type: APIAuthType.none),
      );
    },
  );

  testWidgets(
    'EditGrpcRequestAuth updates displayed credentials when switching gRPC requests with same Auth type',
    (WidgetTester tester) async {
      final container = await pumpWithChild(
        tester,
        const EditGrpcRequestAuth(),
      );
      final notifier = container.read(collectionStateNotifierProvider.notifier);

      final idA = container.read(selectedIdStateProvider)!;
      notifier.update(id: idA, apiType: APIType.grpc);
      notifier.update(
        id: idA,
        grpcRequestModel: const GrpcRequestModel(
          url: 'grpc://a.example.com',
          authModel: AuthModel(
            type: APIAuthType.bearer,
            bearer: AuthBearerModel(token: 'grpc-token-A'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(fieldText(tester, tokenField()), 'grpc-token-A');

      notifier.add();
      final idB = container.read(selectedIdStateProvider)!;
      notifier.update(id: idB, apiType: APIType.grpc);
      notifier.update(
        id: idB,
        grpcRequestModel: const GrpcRequestModel(
          url: 'grpc://b.example.com',
          authModel: AuthModel(
            type: APIAuthType.bearer,
            bearer: AuthBearerModel(token: 'grpc-token-B'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(fieldText(tester, tokenField()), 'grpc-token-B');

      await typeInto(tester, tokenField(), 'grpc-token-B-edited');
      expect(
        notifier
            .getRequestModel(idA)
            ?.grpcRequestModel
            ?.authModel
            ?.bearer
            ?.token,
        'grpc-token-A',
      );
      expect(
        notifier
            .getRequestModel(idB)
            ?.grpcRequestModel
            ?.authModel
            ?.bearer
            ?.token,
        'grpc-token-B-edited',
      );
    },
  );

  testWidgets(
    'HistoryRequestPane updates AuthPage when switching history entries with same Auth type',
    (WidgetTester tester) async {
      final now = DateTime(2026, 12, 20, 12, 0);
      final entryA = HistoryRequestModel(
        historyId: 'hist-a',
        metaData: HistoryMetaModel(
          historyId: 'hist-a',
          requestId: 'req-a',
          apiType: APIType.rest,
          name: 'Req A',
          url: 'https://a.example.com',
          method: HTTPVerb.get,
          responseStatus: 200,
          timeStamp: now,
        ),
        httpRequestModel: const HttpRequestModel(url: 'https://a.example.com'),
        authModel: const AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'hist-token-A'),
        ),
      );
      final entryB = HistoryRequestModel(
        historyId: 'hist-b',
        metaData: HistoryMetaModel(
          historyId: 'hist-b',
          requestId: 'req-b',
          apiType: APIType.rest,
          name: 'Req B',
          url: 'https://b.example.com',
          method: HTTPVerb.get,
          responseStatus: 200,
          timeStamp: now,
        ),
        httpRequestModel: const HttpRequestModel(url: 'https://b.example.com'),
        authModel: const AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'hist-token-B'),
        ),
      );

      final container = await pumpWithChild(tester, const HistoryRequestPane());
      container.read(selectedHistoryIdStateProvider.notifier).state = 'hist-a';
      container.read(selectedHistoryRequestModelProvider.notifier).state =
          entryA;
      await tester.pumpAndSettle();

      await tester.tap(find.text('Auth'));
      await tester.pumpAndSettle();
      expect(fieldText(tester, tokenField()), 'hist-token-A');

      container.read(selectedHistoryIdStateProvider.notifier).state = 'hist-b';
      container.read(selectedHistoryRequestModelProvider.notifier).state =
          entryB;
      await tester.pumpAndSettle();
      expect(fieldText(tester, tokenField()), 'hist-token-B');
    },
  );
}
