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

  group('HistoryMetaStateNotifier.addHistoryRequest', () {
    test('persists each historyId only once', () async {
      when(
        () => mockHiveHandler.getHistoryRequest('historyId1'),
      ).thenAnswer((_) async => historyRequestModelJson1);
      when(
        () => mockHiveHandler.getHistoryRequest('historyId2'),
      ).thenAnswer((_) async => historyRequestModelJson2);

      final container = createHistoryContainer();
      final notifier = container.read(historyMetaStateNotifier.notifier);

      notifier.addHistoryRequest(historyRequestModel1);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(historyMetaStateNotifier)?.keys.toList(), [
        'historyId1',
      ]);
      verify(() => mockHiveHandler.setHistoryIds(['historyId1'])).called(1);

      notifier.addHistoryRequest(historyRequestModel2);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(historyMetaStateNotifier)?.keys.toList(), [
        'historyId1',
        'historyId2',
      ]);
      verify(
        () => mockHiveHandler.setHistoryIds(['historyId1', 'historyId2']),
      ).called(1);
    });
  });

  group('HistoryMetaStateNotifier.editHistoryRequest', () {
    test('persists historyIds when editing an id missing from state', () async {
      when(
        () => mockHiveHandler.getHistoryRequest('historyId1'),
      ).thenAnswer((_) async => historyRequestModelJson1);
      when(
        () => mockHiveHandler.getHistoryRequest('historyId2'),
      ).thenAnswer((_) async => historyRequestModelJson2);

      final container = createHistoryContainer();
      final notifier = container.read(historyMetaStateNotifier.notifier);

      notifier.addHistoryRequest(historyRequestModel1);
      await Future<void>.delayed(Duration.zero);

      notifier.editHistoryRequest(historyRequestModel2);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(historyMetaStateNotifier)?.keys.toList(), [
        'historyId1',
        'historyId2',
      ]);
      verify(
        () => mockHiveHandler.setHistoryIds(['historyId1', 'historyId2']),
      ).called(1);
    });

    test('does not rewrite historyIds when editing an existing id', () async {
      when(
        () => mockHiveHandler.getHistoryRequest('historyId1'),
      ).thenAnswer((_) async => historyRequestModelJson1);

      final container = createHistoryContainer();
      final notifier = container.read(historyMetaStateNotifier.notifier);

      notifier.addHistoryRequest(historyRequestModel1);
      await Future<void>.delayed(Duration.zero);

      final updatedModel = historyRequestModel1.copyWith(
        metaData: historyMetaModel1.copyWith(responseStatus: 201),
      );
      notifier.editHistoryRequest(updatedModel);
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(historyMetaStateNotifier)?['historyId1']?.responseStatus,
        201,
      );
      verify(() => mockHiveHandler.setHistoryIds(any())).called(1);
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
    });
  });

  group('selectedRequestGroupIdStateProvider', () {
    test('returns null when selected id has no metadata', () async {
      final container = createHistoryContainer();

      container.read(selectedHistoryIdStateProvider.notifier).state =
          'missingId';
      expect(container.read(selectedRequestGroupIdStateProvider), isNull);

      when(
        () => mockHiveHandler.getHistoryRequest('historyId1'),
      ).thenAnswer((_) async => historyRequestModelJson1);
      final notifier = container.read(historyMetaStateNotifier.notifier);
      notifier.addHistoryRequest(historyRequestModel1);
      await Future<void>.delayed(Duration.zero);

      container.read(selectedHistoryIdStateProvider.notifier).state =
          'missingId';
      expect(container.read(selectedRequestGroupIdStateProvider), isNull);
    });

    test('returns the request group key for a known history id', () async {
      when(
        () => mockHiveHandler.getHistoryRequest('historyId1'),
      ).thenAnswer((_) async => historyRequestModelJson1);

      final container = createHistoryContainer();
      final notifier = container.read(historyMetaStateNotifier.notifier);
      notifier.addHistoryRequest(historyRequestModel1);
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(selectedRequestGroupIdStateProvider),
        getHistoryRequestKey(historyMetaModel1),
      );
    });
  });
}
