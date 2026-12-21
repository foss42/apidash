import 'dart:io';

import 'package:apidash/consts.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash/services/history_service.dart';
import 'package:apidash/services/hive_services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../models/history_models.dart';

void main() {
  group('autoClearHistory', () {
    late Directory workspace;

    setUpAll(() async {
      workspace = await Directory.systemTemp.createTemp('apidash-history-');
      expect(await initHiveBoxes(true, workspace.path), isTrue);
    });

    tearDown(clearHiveBoxes);

    tearDownAll(() async {
      await deleteHiveBoxes();
      await workspace.delete(recursive: true);
    });

    Future<void> saveEntry(String id, int ageInDays) async {
      final meta = historyMetaModel1.copyWith(
        historyId: id,
        timeStamp: DateTime.now().subtract(Duration(days: ageInDays)),
      );
      await hiveHandler.setHistoryMeta(id, meta.toJson());
      await hiveHandler.setHistoryRequest(id, {'historyId': id});
    }

    test(
      'removes expired metadata and requests while preserving recent history in order',
      () async {
        await saveEntry('newest', 1);
        await saveEntry('older', 3);
        await saveEntry('expired', 10);
        await saveEntry('oldest', 40);
        await hiveHandler.setHistoryIds([
          'newest',
          'older',
          'expired',
          'oldest',
        ]);

        await autoClearHistory(
          settingsModel: const SettingsModel(
            historyRetentionPeriod: HistoryRetentionPeriod.oneWeek,
          ),
        );

        expect(hiveHandler.getHistoryIds(), ['newest', 'older']);
        for (final id in ['expired', 'oldest']) {
          expect(hiveHandler.getHistoryMeta(id), isNull);
          expect(await hiveHandler.getHistoryRequest(id), isNull);
        }
        for (final id in ['newest', 'older']) {
          expect(hiveHandler.getHistoryMeta(id), containsPair('historyId', id));
          expect(await hiveHandler.getHistoryRequest(id), {'historyId': id});
        }
      },
    );

    test('keeps old entries when retention is set to forever', () async {
      await saveEntry('old', 365);
      await hiveHandler.setHistoryIds(['old']);

      await autoClearHistory(
        settingsModel: const SettingsModel(
          historyRetentionPeriod: HistoryRetentionPeriod.forever,
        ),
      );

      expect(hiveHandler.getHistoryIds(), ['old']);
      expect(
        hiveHandler.getHistoryMeta('old'),
        containsPair('historyId', 'old'),
      );
      expect(await hiveHandler.getHistoryRequest('old'), {'historyId': 'old'});
    });
  });
}
