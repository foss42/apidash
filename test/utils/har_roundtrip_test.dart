import 'dart:convert';

import 'package:apidash/models/models.dart';
import 'package:apidash/utils/har_utils.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

const kTestUrl = 'https://api.apidash.dev/test';

typedef Row = (String name, String value, bool enabled);

/// Exports one request as a HAR collection and imports it back.
Future<HttpRequestModel> roundTrip(HttpRequestModel request) async {
  final har = await collectionToHAR([
    RequestModel(id: 'roundtrip', httpRequestModel: request),
  ]);
  final imported = HarParserIO().getHttpRequestModelList(jsonEncode(har));
  return imported!.single.$2;
}

/// Combines rows with their enabled flags. A missing list means all enabled.
List<Row> combine(List<NameValueModel>? rows, List<bool>? enabled) => [
  for (var i = 0; i < (rows?.length ?? 0); i++)
    (rows![i].name, '${rows[i].value}', enabled?[i] ?? true),
];

List<NameValueModel> toModels(List<Row> rows) => [
  for (final r in rows) NameValueModel(name: r.$1, value: r.$2),
];

List<bool> toFlags(List<Row> rows) => [for (final r in rows) r.$3];

/// Checks that both headers and query parameters survive unchanged.
Future<void> expectPreserved(List<Row> headers, List<Row> params) async {
  final result = await roundTrip(
    HttpRequestModel(
      url: kTestUrl,
      headers: toModels(headers),
      isHeaderEnabledList: toFlags(headers),
      params: toModels(params),
      isParamEnabledList: toFlags(params),
    ),
  );

  expect(
    combine(result.headers, result.isHeaderEnabledList),
    headers,
    reason: 'headers',
  );
  expect(
    combine(result.params, result.isParamEnabledList),
    params,
    reason: 'query parameters',
  );
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PackageInfo.setMockInitialValues(
      appName: 'API Dash',
      packageName: 'apidash',
      version: '1.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  group('HAR collection round-trip', () {
    test('keeps mixed enabled and disabled rows', () async {
      await expectPreserved(
        [('X-A', 'one', true), ('X-B', 'two', false)],
        [('k', 'one', true), ('b', 'two', false)],
      );
    });

    test('keeps duplicate header names', () async {
      await expectPreserved([('X-A', 'one', true), ('X-A', 'two', false)], []);
    });

    test('keeps duplicate query names', () async {
      await expectPreserved([], [('k', 'one', true), ('k', 'two', false)]);
    });

    test('keeps query order when a name repeats', () async {
      await expectPreserved([], [
        ('k', 'one', true),
        ('b', 'two', true),
        ('k', 'three', true),
      ]);
    });

    test('keeps order when a disabled name repeats', () async {
      await expectPreserved([], [
        ('k', 'one', false),
        ('b', 'two', true),
        ('k', 'three', true),
      ]);
    });

    test('keeps rows that are all enabled', () async {
      await expectPreserved(
        [('X-A', 'one', true), ('X-B', 'two', true)],
        [('k', 'one', true), ('b', 'two', true)],
      );
    });

    test('keeps rows that are all disabled', () async {
      await expectPreserved(
        [('X-A', 'one', false), ('X-B', 'two', false)],
        [('k', 'one', false), ('b', 'two', false)],
      );
    });

    test('treats a missing enabled list as all enabled', () async {
      final result = await roundTrip(
        const HttpRequestModel(
          url: kTestUrl,
          headers: [NameValueModel(name: 'X-A', value: 'one')],
          params: [NameValueModel(name: 'k', value: 'one')],
        ),
      );

      expect(combine(result.headers, result.isHeaderEnabledList), [
        ('X-A', 'one', true),
      ]);
      expect(combine(result.params, result.isParamEnabledList), [
        ('k', 'one', true),
      ]);
    });

    test('keeps the query string typed into the URL', () async {
      final result = await roundTrip(
        const HttpRequestModel(
          url: '$kTestUrl?u=zero',
          params: [NameValueModel(name: 'k', value: 'one')],
          isParamEnabledList: [true],
        ),
      );

      expect(result.url, kTestUrl);
      expect(combine(result.params, result.isParamEnabledList), [
        ('u', 'zero', true),
        ('k', 'one', true),
      ]);
    });

    test('keeps URL rows before editor rows with the same name', () async {
      final result = await roundTrip(
        const HttpRequestModel(
          url: '$kTestUrl?k=one&b=two+k&k=a%26b',
          params: [
            NameValueModel(name: '', value: ''),
            NameValueModel(name: 'k', value: 'editor'),
          ],
          isParamEnabledList: [true, false],
        ),
      );
      expect(combine(result.params, result.isParamEnabledList), [
        ('k', 'one', true),
        ('b', 'two k', true),
        ('k', 'a&b', true),
        ('k', 'editor', false),
      ]);
    });

    test('keeps a query on a bare IP with a port', () async {
      final result = await roundTrip(
        const HttpRequestModel(url: '127.0.0.1:8080/t?a=1&b=2#fragment'),
      );
      expect(combine(result.params, result.isParamEnabledList), [
        ('a', '1', true),
        ('b', '2', true),
      ]);
    });

    test('combines a bare IP query with editor rows', () async {
      final result = await roundTrip(
        const HttpRequestModel(
          url: '127.0.0.1:8080/t?a=1',
          params: [NameValueModel(name: 'b', value: '2')],
        ),
      );
      expect(combine(result.params, result.isParamEnabledList), [
        ('a', '1', true),
        ('b', '2', true),
      ]);
    });

    test('ignores a question mark inside a URL fragment', () async {
      final result = await roundTrip(
        const HttpRequestModel(url: '127.0.0.1:8080/t#fragment?not=aQuery'),
      );
      expect(combine(result.params, result.isParamEnabledList), isEmpty);
    });

    for (final (query, value) in [
      ('中文', '中文'),
      ('中文%20x+%E2%9C%93', '中文 x ✓'),
      ('100%', '100%'),
      ('%xyz', '%xyz'),
      ('%2526%253D', '%26%3D'),
    ]) {
      test('decodes URL value $query exactly once', () async {
        final result = await roundTrip(
          HttpRequestModel(url: '$kTestUrl?q=$query'),
        );
        expect(combine(result.params, result.isParamEnabledList), [
          ('q', value, true),
        ]);
      });
    }

    test('keeps empty and valueless rows around encoded delimiters', () async {
      final result = await roundTrip(
        const HttpRequestModel(url: '$kTestUrl?k=&a%3Db=x%26y%23z&k'),
      );
      expect(combine(result.params, result.isParamEnabledList), [
        ('k', '', true),
        ('a=b', 'x&y#z', true),
        ('k', '', true),
      ]);
    });

    test(
      'keeps empty query names in URL order and skips empty pairs',
      () async {
        final result = await roundTrip(
          const HttpRequestModel(url: '$kTestUrl?=a&&k=two&=b%26c+d=e&='),
        );
        expect(combine(result.params, result.isParamEnabledList), [
          ('', 'a', true),
          ('k', 'two', true),
          ('', 'b&c d=e', true),
          ('', '', true),
        ]);
      },
    );

    test('ignores mismatched enabled lists like getEnabledRows', () async {
      final result = await roundTrip(
        const HttpRequestModel(
          url: kTestUrl,
          headers: [
            NameValueModel(name: 'X-A', value: 'one'),
            NameValueModel(name: 'X-B', value: 'two'),
          ],
          isHeaderEnabledList: [false],
        ),
      );
      expect(combine(result.headers, result.isHeaderEnabledList), [
        ('X-A', 'one', true),
        ('X-B', 'two', true),
      ]);
    });
  });
}
