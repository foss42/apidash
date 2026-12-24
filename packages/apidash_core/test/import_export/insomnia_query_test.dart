import 'dart:convert';

import 'package:apidash_core/apidash_core.dart';
import 'package:test/test.dart';

void main() {
  HttpRequestModel importRequest(
    String url, {
    List<Map<String, Object>>? rows,
  }) {
    final content = jsonEncode({
      '_type': 'export',
      '__export_format': 4,
      'resources': [
        {'_type': 'request', 'method': 'GET', 'url': url, 'parameters': ?rows},
      ],
    });
    return InsomniaIO().getHttpRequestModelList(content)!.single.$2;
  }

  test('imports inline query rows in order and decodes each value once', () {
    final request = importRequest(
      'https://example.com/search?tag=a%2Bb&q=hello+world&tag=b%26c&empty=#top',
      rows: [],
    );

    expect(request.url, 'https://example.com/search');
    expect(request.enabledParams?.map((row) => (row.name, row.value)), [
      ('tag', 'a+b'),
      ('q', 'hello world'),
      ('tag', 'b&c'),
      ('empty', ''),
    ]);
    final (uri, error) = getValidRequestUri(request.url, request.enabledParams);
    expect(error, isNull);
    expect(uri!.queryParametersAll['tag'], ['a+b', 'b&c']);
  });

  test('accepts a missing parameters array and a templated base URL', () {
    final request = importRequest('{{ _.base_url }}/items?page=2');
    expect(request.url, '{{ _.base_url }}/items');
    expect(request.paramsMap, {
      'page': ['2'],
    });
  });

  test('explicit rows win, including disabled and repeated entries', () {
    final request = importRequest(
      'https://example.com/items?tag=old&debug=true&page=2',
      rows: [
        {'name': 'debug', 'value': 'true', 'disabled': true},
        {'name': 'tag', 'value': 'a'},
        {'name': 'tag', 'value': 'b'},
      ],
    );

    expect(request.isParamEnabledList, [false, true, true, true]);
    final (uri, error) = getValidRequestUri(request.url, request.enabledParams);
    expect(error, isNull);
    expect(uri!.queryParametersAll, {
      'tag': ['a', 'b'],
      'page': ['2'],
    });
  });

  test('isolates malformed values and ignores query-like fragments', () {
    final request = importRequest(
      'https://example.com/items?bad=%FF&ok=1#details?debug=true',
    );
    expect(request.paramsMap, {
      'ok': ['1'],
    });
  });
}
