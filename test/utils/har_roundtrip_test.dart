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
  });
}
