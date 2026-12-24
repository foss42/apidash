import 'dart:async';
import 'dart:io';

import 'package:apidash/providers/providers.dart';
import 'package:apidash/services/hive_services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

// Allow real loopback traffic only in this test's zone.
class _LoopbackOverrides extends HttpOverrides {}

class _PausedClear extends HiveHandler {
  final resume = Completer<void>();

  @override
  Future<void> clear() async {
    await resume.future;
    await super.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(testSetUpTempDirForHive);

  for (final action in ['delete', 'clear', 'clear in progress']) {
    test('a late HTTP result cannot restore a tab after $action', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final received = Completer<HttpRequest>();
        server.listen(received.complete);
        final paused = action == 'clear in progress' ? _PausedClear() : null;
        final container = createContainer(
          overrides: [
            if (paused != null)
              collectionStateNotifierProvider.overrideWith(
                (ref) => CollectionStateNotifier(ref, paused),
              ),
          ],
        );
        final notifier = container.read(
          collectionStateNotifierProvider.notifier,
        );
        // Let the collection select its initial tab.
        await Future<void>.delayed(Duration.zero);
        final id = container.read(selectedIdStateProvider)!;
        notifier.update(id: id, url: 'http://127.0.0.1:${server.port}/slow');

        final pending = notifier.sendRequest();
        final request = await received.future.timeout(
          const Duration(seconds: 5),
        );
        final inFlight = notifier.getRequestModel(id);
        Future<void>? clearing;
        if (action == 'delete') {
          notifier.remove(id: id);
        } else {
          clearing = notifier.clearData();
          if (paused == null) await clearing;
        }

        request.response.write('late response');
        await request.response.close().catchError((Object error) {
          if (error is! SocketException) throw error;
        });
        await pending.timeout(const Duration(seconds: 5));
        await Future<void>.delayed(Duration.zero);

        if (paused != null) {
          // The old ID still exists until Hive finishes. No callback may
          // publish a cancellation or late response to that existing tab.
          expect(notifier.getRequestModel(id), same(inFlight));
          paused.resume.complete();
          await clearing;
        }
        expect(notifier.hasId(id), isFalse);
        expect(container.read(requestSequenceProvider), isNot(contains(id)));
        expect(container.read(selectedIdStateProvider), isNull);
      }, _LoopbackOverrides());
    });
  }
}
