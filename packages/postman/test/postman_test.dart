import 'package:postman/postman.dart';
import 'package:test/test.dart';

import 'collection_examples/collection_apidash.dart';
import 'models/collection_apidash_model.dart';

void main() {
  group('Postman tests', () {
    test('imports string request URLs and their query parameters', () {
      final collection = postmanCollectionFromJsonStr('''
        {
          "item": [{
            "request": {"url": "{{baseUrl}}/items?tag=one&tag=two%20words"}
          }]
        }
      ''');

      expect(
        collection.item!.single.request!.url,
        const Url(
          raw: '{{baseUrl}}/items?tag=one&tag=two%20words',
          query: [
            Query(key: 'tag', value: 'one'),
            Query(key: 'tag', value: 'two words'),
          ],
        ),
      );
    });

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
