import 'dart:convert';

import 'package:better_networking/better_networking.dart';
import 'package:better_networking/utils/auth/oauth1_utils.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

Map<String, String> _parseOAuthHeader(String header) {
  expect(header, startsWith('OAuth '));
  final body = header.substring('OAuth '.length);
  final result = <String, String>{};
  for (final part in body.split(',')) {
    final idx = part.indexOf('=');
    final key = part.substring(0, idx);
    final rawVal = part.substring(idx + 1);
    final unquoted = rawVal.substring(1, rawVal.length - 1);
    result[key] = Uri.decodeComponent(unquoted);
  }
  return result;
}

String _computeExpectedHmacSha1Signature({
  required String method,
  required String baseUri,
  required List<(String, String)> sortedEncodedParams,
  required String consumerSecret,
  String tokenSecret = '',
}) {
  final paramString = sortedEncodedParams
      .map((p) => '${p.$1}=${p.$2}')
      .join('&');
  final baseString =
      '${method.toUpperCase()}&'
      '${Uri.encodeComponent(baseUri)}&'
      '${Uri.encodeComponent(paramString)}';
  final signingKey =
      '${Uri.encodeComponent(consumerSecret)}&'
      '${Uri.encodeComponent(tokenSecret)}';
  final hmac = Hmac(sha1, utf8.encode(signingKey));
  return base64Encode(hmac.convert(utf8.encode(baseString)).bytes);
}

void main() {
  const oauth1Model = AuthOAuth1Model(
    consumerKey: 'dpf43f3p2l4k3l03',
    consumerSecret: 'kd94hf93k423kf44',
    accessToken: 'nnch734d00sl2jdk',
    tokenSecret: 'pfkkdhi9sl3r4s00',
    signatureMethod: OAuth1SignatureMethod.hmacSha1,
  );

  group('OAuth 1.0 Signature Tests', () {
    test(
      'includes enabled Params-tab query parameters and excludes disabled ones',
      () {
        const request = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.example.com/resource',
          params: [
            NameValueModel(name: 'page', value: '2'),
            NameValueModel(name: 'ignored', value: 'no'),
          ],
          isParamEnabledList: [true, false],
        );

        final header = generateOAuth1AuthHeader(oauth1Model, request);
        final parsed = _parseOAuthHeader(header);

        final params = <(String, String)>[
          ('oauth_consumer_key', oauth1Model.consumerKey),
          ('oauth_nonce', parsed['oauth_nonce']!),
          ('oauth_signature_method', 'HMAC-SHA1'),
          ('oauth_timestamp', parsed['oauth_timestamp']!),
          ('oauth_token', oauth1Model.accessToken!),
          ('oauth_version', oauth1Model.version),
          ('page', '2'),
        ]..sort((a, b) => a.$1.compareTo(b.$1));

        final expectedSig = _computeExpectedHmacSha1Signature(
          method: 'GET',
          baseUri: 'https://api.example.com/resource',
          sortedEncodedParams: params,
          consumerSecret: oauth1Model.consumerSecret,
          tokenSecret: oauth1Model.tokenSecret!,
        );

        expect(parsed['oauth_signature'], equals(expectedSig));
      },
    );

    test(
      'preserves repeated URL query parameters and sorts by key then value',
      () {
        const request = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.example.com/r?tag=b&tag=a',
        );

        final header = generateOAuth1AuthHeader(oauth1Model, request);
        final parsed = _parseOAuthHeader(header);

        final params =
            <(String, String)>[
              ('oauth_consumer_key', oauth1Model.consumerKey),
              ('oauth_nonce', parsed['oauth_nonce']!),
              ('oauth_signature_method', 'HMAC-SHA1'),
              ('oauth_timestamp', parsed['oauth_timestamp']!),
              ('oauth_token', oauth1Model.accessToken!),
              ('oauth_version', oauth1Model.version),
              ('tag', 'a'),
              ('tag', 'b'),
            ]..sort((a, b) {
              final kc = a.$1.compareTo(b.$1);
              return kc != 0 ? kc : a.$2.compareTo(b.$2);
            });

        final expectedSig = _computeExpectedHmacSha1Signature(
          method: 'GET',
          baseUri: 'https://api.example.com/r',
          sortedEncodedParams: params,
          consumerSecret: oauth1Model.consumerSecret,
          tokenSecret: oauth1Model.tokenSecret!,
        );

        expect(parsed['oauth_signature'], equals(expectedSig));
      },
    );

    test('combines repeated URL query parameters with Params-tab rows', () {
      const request = HttpRequestModel(
        method: HTTPVerb.post,
        url: 'https://api.example.com/r?tag=b',
        params: [
          NameValueModel(name: 'tag', value: 'a'),
          NameValueModel(name: 'page', value: '2'),
        ],
        isParamEnabledList: [true, true],
      );

      final header = generateOAuth1AuthHeader(oauth1Model, request);
      final parsed = _parseOAuthHeader(header);

      final params =
          <(String, String)>[
            ('oauth_consumer_key', oauth1Model.consumerKey),
            ('oauth_nonce', parsed['oauth_nonce']!),
            ('oauth_signature_method', 'HMAC-SHA1'),
            ('oauth_timestamp', parsed['oauth_timestamp']!),
            ('oauth_token', oauth1Model.accessToken!),
            ('oauth_version', oauth1Model.version),
            ('page', '2'),
            ('tag', 'a'),
            ('tag', 'b'),
          ]..sort((a, b) {
            final kc = a.$1.compareTo(b.$1);
            return kc != 0 ? kc : a.$2.compareTo(b.$2);
          });

      final expectedSig = _computeExpectedHmacSha1Signature(
        method: 'POST',
        baseUri: 'https://api.example.com/r',
        sortedEncodedParams: params,
        consumerSecret: oauth1Model.consumerSecret,
        tokenSecret: oauth1Model.tokenSecret!,
      );

      expect(parsed['oauth_signature'], equals(expectedSig));
    });

    test(
      'handleAuth resolves scheme-less URL and signs Params-tab rows',
      () async {
        const request = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'api.example.com/v1/items',
          params: [NameValueModel(name: 'limit', value: '10')],
          isParamEnabledList: [true],
        );
        const authModel = AuthModel(
          type: APIAuthType.oauth1,
          oauth1: oauth1Model,
        );

        final authed = await handleAuth(request, authModel);
        final authHeader = authed.headers!
            .firstWhere((h) => h.name == 'Authorization')
            .value;
        final parsed = _parseOAuthHeader(authHeader);

        final params = <(String, String)>[
          ('limit', '10'),
          ('oauth_consumer_key', oauth1Model.consumerKey),
          ('oauth_nonce', parsed['oauth_nonce']!),
          ('oauth_signature_method', 'HMAC-SHA1'),
          ('oauth_timestamp', parsed['oauth_timestamp']!),
          ('oauth_token', oauth1Model.accessToken!),
          ('oauth_version', oauth1Model.version),
        ]..sort((a, b) => a.$1.compareTo(b.$1));

        final expectedSig = _computeExpectedHmacSha1Signature(
          method: 'GET',
          baseUri: 'https://api.example.com/v1/items',
          sortedEncodedParams: params,
          consumerSecret: oauth1Model.consumerSecret,
          tokenSecret: oauth1Model.tokenSecret!,
        );

        expect(parsed['oauth_signature'], equals(expectedSig));
      },
    );
  });
}
