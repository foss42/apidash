import 'package:apidash/services/hive_services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../providers/helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    await testSetUpTempDirForHive();
  });

  test('removeUnused keeps WebSocket templates and removes orphans', () async {
    const templates = [
      {'name': 'Template 1', 'data': '{"ping": 1}'},
    ];
    await hiveHandler.setIds(['kept']);
    await hiveHandler.setRequestModel('kept', {'id': 'kept'});
    await hiveHandler.setRequestModel('orphan', {'id': 'orphan'});
    await hiveHandler.setWsTemplates(templates);

    await hiveHandler.removeUnused();

    expect(hiveHandler.getWsTemplates(), templates);
    expect(hiveHandler.getRequestModel('kept'), isNotNull);
    expect(hiveHandler.getRequestModel('orphan'), isNull);
  });
}
