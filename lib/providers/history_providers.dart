import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:apidash/models/models.dart';
import '../services/services.dart' show hiveHandler, HiveHandler;
import '../utils/history_utils.dart';

final selectedHistoryIdStateProvider = StateProvider<String?>((ref) => null);

final selectedRequestGroupIdStateProvider = StateProvider<String?>((ref) {
  final selectedHistoryId = ref.watch(selectedHistoryIdStateProvider);
  final historyMetaState = ref.read(historyMetaStateNotifier);
  if (selectedHistoryId == null) {
    return null;
  }
  return getHistoryRequestKey(historyMetaState![selectedHistoryId]!);
});

final selectedHistoryRequestModelProvider = StateProvider<HistoryRequestModel?>(
  (ref) => null,
);

final historySequenceProvider =
    StateProvider<Map<DateTime, List<HistoryMetaModel>>?>((ref) {
      final historyMetas = ref.watch(historyMetaStateNotifier);
      return getTemporalGroups(historyMetas?.values.toList());
    });

final StateNotifierProvider<
  HistoryMetaStateNotifier,
  Map<String, HistoryMetaModel>?
>
historyMetaStateNotifier = StateNotifierProvider(
  (ref) => HistoryMetaStateNotifier(ref, hiveHandler),
);

class HistoryMetaStateNotifier
    extends StateNotifier<Map<String, HistoryMetaModel>?> {
  HistoryMetaStateNotifier(this.ref, this.hiveHandler) : super(null) {
    var status = loadHistoryMetas();
    Future.microtask(() {
      if (status && _selectionVersion == 0) {
        final temporalGroups = getTemporalGroups(state?.values.toList());
        final latestRequestId = getLatestRequestId(temporalGroups);
        if (latestRequestId != null) {
          loadHistoryRequest(latestRequestId);
        }
      }
    });
  }

  final Ref ref;
  final HiveHandler hiveHandler;
  int _selectionVersion = 0;
  String? _pendingHistoryId;
  int _pendingVersion = 0;

  bool loadHistoryMetas() {
    List<String>? historyIds = hiveHandler.getHistoryIds();
    if (historyIds == null || historyIds.isEmpty) {
      state = null;
      return false;
    } else {
      Map<String, HistoryMetaModel> historyMetaMap = {};
      for (var historyId in historyIds) {
        var jsonModel = hiveHandler.getHistoryMeta(historyId);
        if (jsonModel != null) {
          var jsonMap = Map<String, Object?>.from(jsonModel);
          var historyMetaModelFromJson = HistoryMetaModel.fromJson(jsonMap);
          historyMetaMap[historyId] = historyMetaModelFromJson;
        }
      }
      state = historyMetaMap;
      return true;
    }
  }

  Future<void> loadHistoryRequest(String id) async {
    final version = ++_selectionVersion;
    _pendingHistoryId = id;
    _pendingVersion = version;
    var jsonModel = await hiveHandler.getHistoryRequest(id);
    if (_pendingVersion == version) {
      _pendingHistoryId = null;
    }
    if (mounted && version == _selectionVersion && jsonModel != null) {
      var jsonMap = Map<String, Object?>.from(jsonModel);
      var historyRequestModelFromJson = HistoryRequestModel.fromJson(jsonMap);
      ref.read(selectedHistoryRequestModelProvider.notifier).state =
          historyRequestModelFromJson;
    ref.read(selectedHistoryIdStateProvider.notifier).state = id;
    }
  }

  Future<void> addHistoryRequest(HistoryRequestModel model) async {
    final id = model.historyId;
    state = {...state ?? {}, id: model.metaData};
    ++_selectionVersion;
    _pendingHistoryId = null;
    ref.read(selectedHistoryRequestModelProvider.notifier).state = model;
    ref.read(selectedHistoryIdStateProvider.notifier).state = id;
    await Future.wait([
      hiveHandler.setHistoryIds(state!.keys.toList()),
      hiveHandler.setHistoryMeta(id, model.metaData.toJson()),
      hiveHandler.setHistoryRequest(id, model.toJson()),
    ]);
  }

  Future<void> editHistoryRequest(HistoryRequestModel model) async {
    final id = model.historyId;
    final isNew = !(state?.containsKey(id) ?? false);
    state = {...state ?? {}, id: model.metaData};
    if (_pendingHistoryId == id) {
      // The entry being opened just got a newer update, so the pending
      // disk read is stale. Show the update instead of the old copy.
      ++_selectionVersion;
      _pendingHistoryId = null;
      ref.read(selectedHistoryRequestModelProvider.notifier).state = model;
      ref.read(selectedHistoryIdStateProvider.notifier).state = id;
    } else if (ref.read(selectedHistoryIdStateProvider) == id) {
      // Update the shown entry, but do not cancel a pending load of a
      // different entry the user just tapped.
      ref.read(selectedHistoryRequestModelProvider.notifier).state = model;
    }
    await Future.wait([
      if (isNew) hiveHandler.setHistoryIds(state!.keys.toList()),
      hiveHandler.setHistoryMeta(id, model.metaData.toJson()),
      hiveHandler.setHistoryRequest(id, model.toJson()),
    ]);
  }

  Future<void> clearAllHistory() async {
    ++_selectionVersion;
    _pendingHistoryId = null;
    await hiveHandler.clearAllHistory();
    ref.read(selectedHistoryIdStateProvider.notifier).state = null;
    ref.read(selectedHistoryRequestModelProvider.notifier).state = null;
    loadHistoryMetas();
  }
}
