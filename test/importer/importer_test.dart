import 'package:apidash/consts.dart';
import 'package:apidash/importer/importer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Importer', () {
    test('getHttpRequestModelList returns null for invalid import', () async {
      final importer = Importer();
      final result = await importer.getHttpRequestModelList(
        ImportFormat.curl,
        'invalid content',
      );
      expect(result, isNull);
    });

    test('getHttpRequestModelList handles valid curl', () async {
      final importer = Importer();
      final result = await importer.getHttpRequestModelList(
        ImportFormat.curl,
        'curl -X GET https://api.test.com',
      );
      expect(result, isNotNull);
      expect(result!.length, 1);
      expect(result[0].$2.url, 'https://api.test.com');
    });

    test('keeps multipart headers scoped to each imported request', () async {
      const supplied = 'multipart/form-data; boundary=caller';
      final requests = await Importer().getHttpRequestModelList(
        ImportFormat.curl,
        "curl https://example.test/a -H 'CoNtEnT-TyPe: $supplied' -F 'a=1'\n"
        "curl https://example.test/b -F 'b=2'",
      );

      expect(requests?.map((request) => request.$2.headersMap).toList(), [
        {'CoNtEnT-TyPe': supplied},
        {'Content-Type': 'multipart/form-data'},
      ]);
    });
  });
}
