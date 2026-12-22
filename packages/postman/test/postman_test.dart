import 'package:postman/postman.dart';
import 'package:test/test.dart';

import 'collection_examples/collection_apidash.dart';
import 'models/collection_apidash_model.dart';

void main() {
  group('Postman URL fields', () {
    const raw = 'https://example.com/items/42';
    const host = ['example', 'com'];
    const path = ['items', '42'];

    for (final (label, hostInput, pathInput) in [
      ('string host', 'example.com', path),
      ('string path', host, 'items/42'),
      ('both strings', 'example.com', '/items/42'),
      ('both arrays', host, path),
    ]) {
      test('imports a request with $label', () {
        final collection = PostmanCollection.fromJson({
          'item': [
            {
              'request': {
                'method': 'GET',
                'url': {'raw': raw, 'host': hostInput, 'path': pathInput},
              },
            },
          ],
        });
        final url = collection.item!.single.request!.url!;
        expect(url, const Url(raw: raw, host: host, path: path));
        expect(Url.fromJson(url.toJson()), url);
      });
    }

    test('preserves encoded slashes and empty path segments', () {
      final url = Url.fromJson({'path': '/a%2Fb//c/'});
      expect(url.path, ['a%2Fb', '', 'c', '']);
      expect(url.host, isNull);
    });

    test('empty and root paths have no segments', () {
      expect(Url.fromJson({'path': ''}).path, isEmpty);
      expect(Url.fromJson({'path': '/'}).path, isEmpty);
    });
  });

  group('Postman tests', () {
    test('API Dash Postman collection from Json String', () {
      expect(
        postmanCollectionFromJsonStr(collectionApiDashJsonStr),
        collectionApiDashModel,
      );
    });

    test('API Dash Postman collection from Json', () {
      expect(
        PostmanCollection.fromJson(collectionApiDashJson),
        collectionApiDashModel,
      );
    });

    test('API Dash Postman collection to Json String', () {
      expect(
        postmanCollectionToJsonStr(collectionApiDashModel),
        collectionApiDashJsonStr,
      );
    });

    test('API Dash Postman collection to Json', () {
      expect(collectionApiDashModel.toJson(), collectionApiDashJson);
    });
  });
}
