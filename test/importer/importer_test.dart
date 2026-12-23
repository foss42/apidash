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

    test('uses a slash for a cURL URL without a path', () async {
      final importer = Importer();
      final result = await importer.getHttpRequestModelList(
        ImportFormat.curl,
        'curl -X GET https://api.test.com',
      );
      expect(result, isNotNull);
      expect(result!.length, 1);
      expect(result.single.$1, 'GET /');
      expect(result[0].$2.url, 'https://api.test.com');
    });

    test('names each cURL request by its full method and path', () async {
      final result = await Importer().getHttpRequestModelList(
        ImportFormat.curl,
        """
curl -X POST https://api.test.com/login
curl -X DELETE 'https://api.test.com/users/42?notify=true'
""",
      );

      expect(result!.map((entry) => entry.$1), [
        'POST /login',
        'DELETE /users/42',
      ]);
      expect(result.last.$2.paramsMap, {
        'notify': ['true'],
      });
    });

    test(
      'HAR names omit the host, query and fragment but keep encoded paths',
      () async {
        final result = await Importer().getHttpRequestModelList(
          ImportFormat.har,
          """
        {"log":{"entries":[{"request":{
          "method":"PATCH",
          "url":"https://api.test.com/files/a%2Fb?revision=2#details",
          "queryString":[{"name":"revision","value":"2"}]
        }}]}}
        """,
        );

        expect(result!.single.$1, 'PATCH /files/a%2Fb');
        expect(result.single.$2.url, 'https://api.test.com/files/a%2Fb');
        expect(result.single.$2.paramsMap, {
          'revision': ['2'],
        });
      },
    );

    test('preserves the name supplied by a Postman collection', () async {
      final result = await Importer().getHttpRequestModelList(
        ImportFormat.postman,
        """
        {"item":[{"name":"List users","request":{
          "method":"GET","url":{"raw":"https://api.test.com/users"}
        }}]}
        """,
      );

      expect(result!.single.$1, 'List users');
    });

    test('preserves the name supplied by an Insomnia collection', () async {
      final result = await Importer().getHttpRequestModelList(
        ImportFormat.insomnia,
        """
        {"resources":[{"_type":"request","name":"Fetch account",
          "method":"GET","url":"https://api.test.com/account"
        }]}
        """,
      );

      expect(result!.single.$1, 'Fetch account');
    });
  });
}
