import 'package:apidash/providers/history_providers.dart';
import 'package:apidash/services/hive_services.dart';
import 'package:apidash/utils/history_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../models/history_models.dart';
import 'helpers.dart';

class MockHiveHandler extends Mock implements HiveHandler {}

void main() {
  late MockHiveHandler mockHiveHandler;

  setUp(() {
    mockHiveHandler = MockHiveHandler();
    when(() => mockHiveHandler.getHistoryIds()).thenReturn(null);
    when(() => mockHiveHandler.getHistoryMeta(any())).thenReturn(null);
    when(() => mockHiveHandler.setHistoryIds(any())).thenAnswer((_) async {});
    when(
      () => mockHiveHandler.setHistoryMeta(any(), any()),
    ).thenAnswer((_) async {});
    when(
      () => mockHiveHandler.setHistoryRequest(any(), any()),
    ).thenAnswer((_) async {});
    when(
      () => mockHiveHandler.getHistoryRequest(any()),
    ).thenAnswer((_) async => null);
    when(() => mockHiveHandler.clearAllHistory()).thenAnswer((_) async {});
  });

  group('HistoryMetaStateNotifier & selectedRequestGroupIdStateProvider', () {
    test(
      'addHistoryRequest persists each historyId only once in setHistoryIds',
      () async {
        final container = createContainer(
          overrides: [
            historyMetaStateNotifier.overrideWith(
              (ref) => HistoryMetaStateNotifier(ref, mockHiveHandler),
            ),
          ],
        );

        final notifier = container.read(historyMetaStateNotifier.notifier);

        await notifier.addHistoryRequest(historyRequestModel1);
        verify(
          () => mockHiveHandler.setHistoryIds([historyRequestModel1.historyId]),
        ).called(1);

        await notifier.addHistoryRequest(historyRequestModel2);
        verify(
          () => mockHiveHandler.setHistoryIds([
            historyRequestModel1.historyId,
            historyRequestModel2.historyId,
          ]),
        ).called(1);

        // Re-adding an existing historyId should still not duplicate it.
        await notifier.addHistoryRequest(historyRequestModel1);
        verify(
          () => mockHiveHandler.setHistoryIds([
            historyRequestModel1.historyId,
            historyRequestModel2.historyId,
          ]),
        ).called(1);
      },
    );

    test(
      'editHistoryRequest persists missing historyId when not already in state',
      () async {
        final container = createContainer(
          overrides: [
            historyMetaStateNotifier.overrideWith(
              (ref) => HistoryMetaStateNotifier(ref, mockHiveHandler),
            ),
          ],
        );

        final notifier = container.read(historyMetaStateNotifier.notifier);

        // Editing when state is null should persist [historyId1].
        await notifier.editHistoryRequest(historyRequestModel1);
        verify(
          () => mockHiveHandler.setHistoryIds([historyRequestModel1.historyId]),
        ).called(1);

        // Editing a second missing key should persist [historyId1, historyId2].
        await notifier.editHistoryRequest(historyRequestModel2);
        verify(
          () => mockHiveHandler.setHistoryIds([
            historyRequestModel1.historyId,
            historyRequestModel2.historyId,
          ]),
        ).called(1);

        // Editing an already-existing key should not redundantly rewrite historyIds.
        clearInteractions(mockHiveHandler);
        await notifier.editHistoryRequest(historyRequestModel1);
        verifyNever(() => mockHiveHandler.setHistoryIds(any()));
      },
    );

    test(
      'selectedRequestGroupIdStateProvider returns null safely for missing metadata and updates reactively',
      () async {
        final container = createContainer(
          overrides: [
            historyMetaStateNotifier.overrideWith(
              (ref) => HistoryMetaStateNotifier(ref, mockHiveHandler),
            ),
          ],
        );

        // Initially null selection -> null group ID.
        expect(container.read(selectedRequestGroupIdStateProvider), isNull);

        // Selecting an ID not yet present in historyMetaState should not throw.
        container.read(selectedHistoryIdStateProvider.notifier).state =
            historyRequestModel1.historyId;
        expect(container.read(selectedRequestGroupIdStateProvider), isNull);

        // Adding metadata later should reactively update selectedRequestGroupIdStateProvider.
        await container
            .read(historyMetaStateNotifier.notifier)
            .addHistoryRequest(historyRequestModel1);
        expect(
          container.read(selectedRequestGroupIdStateProvider),
          getHistoryRequestKey(historyRequestModel1.metaData),
        );

        // Clearing history resets back to null without throwing.
        await container
            .read(historyMetaStateNotifier.notifier)
            .clearAllHistory();
        expect(container.read(selectedRequestGroupIdStateProvider), isNull);
      },
    );
  });
}
