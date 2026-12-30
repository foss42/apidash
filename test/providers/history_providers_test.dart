import 'package:apidash/providers/history_providers.dart';
import 'package:apidash/services/hive_services.dart';
import 'package:apidash/utils/history_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../models/history_models.dart';
import 'helpers.dart';

class MockHiveHandler extends Mock implements HiveHandler {}

void main() {
  late MockHiveHandler mockHiveHandler;

  ProviderContainer createHistoryContainer() {
    return createContainer(
      overrides: [
        historyMetaStateNotifier.overrideWith(
          (ref) => HistoryMetaStateNotifier(ref, mockHiveHandler),
        ),
      ],
    );
  }

  setUp(() {
    mockHiveHandler = MockHiveHandler();
    when(() => mockHiveHandler.getHistoryIds()).thenReturn(null);
    when(() => mockHiveHandler.getHistoryMeta(any())).thenReturn(null);
    when(
      () => mockHiveHandler.getHistoryRequest(any()),
    ).thenAnswer((_) async => null);
    when(() => mockHiveHandler.setHistoryIds(any())).thenAnswer((_) async {});
    when(
      () => mockHiveHandler.setHistoryMeta(any(), any()),
    ).thenAnswer((_) async {});
    when(
      () => mockHiveHandler.setHistoryRequest(any(), any()),
    ).thenAnswer((_) async {});
    when(() => mockHiveHandler.clearAllHistory()).thenAnswer((_) async {});
  });

  group('HistoryMetaStateNotifier initialization & loadHistoryMetas', () {
    test('starts with null state when no history ids exist', () async {
      final container = createHistoryContainer();

      expect(container.read(historyMetaStateNotifier), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(selectedHistoryIdStateProvider), isNull);
      expect(container.read(selectedHistoryRequestModelProvider), isNull);
      expect(container.read(selectedRequestGroupIdStateProvider), isNull);
    });

    test('loads metadata from Hive and auto-selects latest request', () async {
      final olderJson = {
        ...historyMetaModelJson1,
        'timeStamp': '2024-01-01T10:00:00.000',
      };
      final newerJson = {
        ...historyMetaModelJson2,
        'timeStamp': '2024-01-02T10:00:00.000',
      };

      // Hive may return List<dynamic> on deserialization.
      when(
        () => mockHiveHandler.getHistoryIds(),
      ).thenReturn(<dynamic>['historyId1', 'historyId2', 'missingMetaId']);
      when(
        () => mockHiveHandler.getHistoryMeta('historyId1'),
      ).thenReturn(olderJson);
      when(
        () => mockHiveHandler.getHistoryMeta('historyId2'),
      ).thenReturn(newerJson);
      when(
        () => mockHiveHandler.getHistoryRequest('historyId2'),
      ).thenAnswer((_) async => historyRequestModelJson2);

      final container = createHistoryContainer();
      final metas = container.read(historyMetaStateNotifier);

      expect(metas, isNotNull);
      expect(metas!.keys, containsAll(['historyId1', 'historyId2']));
      expect(metas.containsKey('missingMetaId'), isFalse);

      await Future<void>.delayed(Duration.zero);

      expect(container.read(selectedHistoryIdStateProvider), 'historyId2');
      expect(
        container.read(selectedHistoryRequestModelProvider)?.historyId,
        'historyId2',
      );
    });
  });

  group('HistoryMetaStateNotifier.addHistoryRequest', () {
    test(
      'persists historyIds without duplicating the newly added id',
      () async {
        when(
          () => mockHiveHandler.getHistoryRequest('historyId1'),
        ).thenAnswer((_) async => historyRequestModelJson1);
        when(
          () => mockHiveHandler.getHistoryRequest('historyId2'),
        ).thenAnswer((_) async => historyRequestModelJson2);

        final container = createHistoryContainer();
        final notifier = container.read(historyMetaStateNotifier.notifier);

        await notifier.addHistoryRequest(historyRequestModel1);

        expect(container.read(historyMetaStateNotifier)?.keys.toList(), [
          'historyId1',
        ]);
        verify(() => mockHiveHandler.setHistoryIds(['historyId1'])).called(1);
        verify(
          () => mockHiveHandler.setHistoryMeta(
            'historyId1',
            historyRequestModel1.metaData.toJson(),
          ),
        ).called(1);
        verify(
          () => mockHiveHandler.setHistoryRequest(
            'historyId1',
            historyRequestModel1.toJson(),
          ),
        ).called(1);
        expect(container.read(selectedHistoryIdStateProvider), 'historyId1');

        await notifier.addHistoryRequest(historyRequestModel2);

        expect(container.read(historyMetaStateNotifier)?.keys.toList(), [
          'historyId1',
          'historyId2',
        ]);
        verify(
          () => mockHiveHandler.setHistoryIds(['historyId1', 'historyId2']),
        ).called(1);
        expect(container.read(selectedHistoryIdStateProvider), 'historyId2');
      },
    );

    test(
      'does not duplicate id when re-adding an existing historyId',
      () async {
        when(
          () => mockHiveHandler.getHistoryRequest('historyId1'),
        ).thenAnswer((_) async => historyRequestModelJson1);

        final container = createHistoryContainer();
        final notifier = container.read(historyMetaStateNotifier.notifier);

        await notifier.addHistoryRequest(historyRequestModel1);
        await notifier.addHistoryRequest(historyRequestModel1);

        verify(() => mockHiveHandler.setHistoryIds(['historyId1'])).called(2);
      },
    );
  });

  group('HistoryMetaStateNotifier.editHistoryRequest', () {
    test(
      'updates existing entry without redundantly rewriting historyIds',
      () async {
        when(() => mockHiveHandler.getHistoryIds()).thenReturn(['historyId1']);
        when(
          () => mockHiveHandler.getHistoryMeta('historyId1'),
        ).thenReturn(historyMetaModelJson1);
        when(
          () => mockHiveHandler.getHistoryRequest('historyId1'),
        ).thenAnswer((_) async => historyRequestModelJson1);

        final container = createHistoryContainer();
        final notifier = container.read(historyMetaStateNotifier.notifier);
        await Future<void>.delayed(Duration.zero);

        final updatedModel = historyRequestModel1.copyWith(
          metaData: historyMetaModel1.copyWith(responseStatus: 201),
        );
        await notifier.editHistoryRequest(updatedModel);

        expect(
          container
              .read(historyMetaStateNotifier)?['historyId1']
              ?.responseStatus,
          201,
        );
        verifyNever(() => mockHiveHandler.setHistoryIds(any()));
        verify(
          () => mockHiveHandler.setHistoryMeta(
            'historyId1',
            updatedModel.metaData.toJson(),
          ),
        ).called(1);
        verify(
          () => mockHiveHandler.setHistoryRequest(
            'historyId1',
            updatedModel.toJson(),
          ),
        ).called(1);
      },
    );

    test('persists historyIds when editing an id not yet in state', () async {
      when(
        () => mockHiveHandler.getHistoryRequest('historyId2'),
      ).thenAnswer((_) async => historyRequestModelJson2);

      final container = createHistoryContainer();
      final notifier = container.read(historyMetaStateNotifier.notifier);

      await notifier.editHistoryRequest(historyRequestModel2);

      expect(container.read(historyMetaStateNotifier)?.keys.toList(), [
        'historyId2',
      ]);
      verify(() => mockHiveHandler.setHistoryIds(['historyId2'])).called(1);
      verify(
        () => mockHiveHandler.setHistoryMeta(
          'historyId2',
          historyRequestModel2.metaData.toJson(),
        ),
      ).called(1);
      verify(
        () => mockHiveHandler.setHistoryRequest(
          'historyId2',
          historyRequestModel2.toJson(),
        ),
      ).called(1);
    });
  });

  group('HistoryMetaStateNotifier.clearAllHistory & derived providers', () {
    test('clears all history state and selection', () async {
      when(
        () => mockHiveHandler.getHistoryRequest('historyId1'),
      ).thenAnswer((_) async => historyRequestModelJson1);

      final container = createHistoryContainer();
      final notifier = container.read(historyMetaStateNotifier.notifier);

      await notifier.addHistoryRequest(historyRequestModel1);
      expect(
        container.read(selectedRequestGroupIdStateProvider),
        getHistoryRequestKey(historyMetaModel1),
      );
      expect(container.read(historySequenceProvider), isNotEmpty);

      when(() => mockHiveHandler.getHistoryIds()).thenReturn(null);
      await notifier.clearAllHistory();

      verify(() => mockHiveHandler.clearAllHistory()).called(1);
      expect(container.read(historyMetaStateNotifier), isNull);
      expect(container.read(selectedHistoryIdStateProvider), isNull);
      expect(container.read(selectedHistoryRequestModelProvider), isNull);
      expect(container.read(selectedRequestGroupIdStateProvider), isNull);
      expect(container.read(historySequenceProvider), isEmpty);
    });

    test(
      'selectedRequestGroupIdStateProvider returns null safely when selected id is missing from metadata',
      () {
        final container = createHistoryContainer();

        container.read(selectedHistoryIdStateProvider.notifier).state =
            'missingId';

        expect(container.read(selectedRequestGroupIdStateProvider), isNull);
      },
    );
  });
}
