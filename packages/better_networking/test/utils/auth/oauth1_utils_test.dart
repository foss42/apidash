import 'dart:convert';

import 'package:better_networking/better_networking.dart';
import 'package:better_networking/utils/auth/oauth1_utils.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

import '../../models/auth/auth_models.dart';

/// Percent-encodes per RFC 5849 (same rules as the implementation under test,
/// kept independent so encoding regressions are still caught).
String _encodeParam(String param) {
  return Uri.encodeComponent(param)
      .replaceAll('!', '%21')
      .replaceAll('*', '%2A')
      .replaceAll("'", '%27')
      .replaceAll('(', '%28')
      .replaceAll(')', '%29');
}

/// Parses `OAuth key="value",key2="value2"` into a raw name -> value map.
Map<String, String> _parseOAuthHeader(String header) {
  final result = <String, String>{};
  for (final match in RegExp(r'(\w+)="([^"]*)"').allMatches(header)) {
    result[match.group(1)!] = Uri.decodeComponent(match.group(2)!);
  }
  return result;
}

/// Recomputes the expected HMAC-SHA1 signature for [headerParams] plus the
/// given extra name/value pairs that must be covered by the signature.
String _expectedSignature({
  required String method,
  required Uri uri,
  required Map<String, String> headerParams,
  required List<List<String>> extraPairs,
  required String consumerSecret,
  String? tokenSecret,
}) {
  final pairs = <List<String>>[];
  void addPair(String name, String value) {
    pairs.add([_encodeParam(name), _encodeParam(value)]);
  }

  headerParams.forEach((k, v) {
    if (k != 'oauth_signature') addPair(k, v);
  });
  uri.queryParametersAll.forEach((k, values) {
    for (final v in values) {
      addPair(k, v);
    }
  });
  for (final pair in extraPairs) {
    addPair(pair[0], pair[1]);
  }
  pairs.removeWhere((p) => p[0] == 'realm');
  pairs.sort((a, b) {
    final c = a[0].compareTo(b[0]);
    return c != 0 ? c : a[1].compareTo(b[1]);
  });

  final baseParams = pairs.map((p) => '${p[0]}=${p[1]}').join('&');
  final baseUri = uri.origin + uri.path;
  final baseString =
      '${method.toUpperCase()}&${Uri.encodeComponent(baseUri)}&'
      '${Uri.encodeComponent(baseParams)}';

  final key =
      '${Uri.encodeComponent(consumerSecret)}&'
      '${Uri.encodeComponent(tokenSecret ?? '')}';
  final hmac = Hmac(sha1, utf8.encode(key));
  return base64Encode(hmac.convert(utf8.encode(baseString)).bytes);
}

void main() {
  group('OAuth1 signature parameter coverage', () {
    test(
      'signature covers query params added via the Params tab',
      () async {
        const request = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.example.com/resource',
          params: [NameValueModel(name: 'page', value: '2')],
        );

        final result = await handleAuth(request, authModel6);
        final authHeader = result.headers!
            .firstWhere((h) => h.name == 'Authorization')
            .value!;
        final oauthParams = _parseOAuthHeader(authHeader);

        expect(
          oauthParams['oauth_signature'],
          _expectedSignature(
            method: 'GET',
            uri: Uri.parse('https://api.example.com/resource'),
            headerParams: oauthParams,
            extraPairs: [
              ['page', '2'],
            ],
            consumerSecret: authOAuth1Model1.consumerSecret,
            tokenSecret: authOAuth1Model1.tokenSecret,
          ),
        );
      },
    );

    test(
      'signature covers every repeated query parameter in the URL',
      () async {
        const request = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.example.com/r?tag=a&tag=b',
        );

        final result = await handleAuth(request, authModel6);
        final authHeader = result.headers!
            .firstWhere((h) => h.name == 'Authorization')
            .value!;
        final oauthParams = _parseOAuthHeader(authHeader);

        expect(
          oauthParams['oauth_signature'],
          _expectedSignature(
            method: 'GET',
            uri: Uri.parse('https://api.example.com/r'),
            headerParams: oauthParams,
            extraPairs: [
              ['tag', 'a'],
              ['tag', 'b'],
            ],
            consumerSecret: authOAuth1Model1.consumerSecret,
            tokenSecret: authOAuth1Model1.tokenSecret,
          ),
        );
      },
    );

    test(
      'signature covers Params tab rows together with URL query params',
      () async {
        const request = HttpRequestModel(
          method: HTTPVerb.post,
          url: 'https://api.example.com/r?tag=a&tag=b',
          params: [NameValueModel(name: 'page', value: '2')],
        );

        final result = await handleAuth(request, authModel6);
        final authHeader = result.headers!
            .firstWhere((h) => h.name == 'Authorization')
            .value!;
        final oauthParams = _parseOAuthHeader(authHeader);

        expect(
          oauthParams['oauth_signature'],
          _expectedSignature(
            method: 'POST',
            uri: Uri.parse('https://api.example.com/r'),
            headerParams: oauthParams,
            extraPairs: [
              ['tag', 'a'],
              ['tag', 'b'],
              ['page', '2'],
            ],
            consumerSecret: authOAuth1Model1.consumerSecret,
            tokenSecret: authOAuth1Model1.tokenSecret,
          ),
        );
      },
    );

    test(
      'disabled Params tab rows are not signed',
      () async {
        const request = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.example.com/resource',
          params: [NameValueModel(name: 'page', value: '2')],
          isParamEnabledList: [false],
        );

        final result = await handleAuth(request, authModel6);
        final authHeader = result.headers!
            .firstWhere((h) => h.name == 'Authorization')
            .value!;
        final oauthParams = _parseOAuthHeader(authHeader);

        expect(
          oauthParams['oauth_signature'],
          _expectedSignature(
            method: 'GET',
            uri: Uri.parse('https://api.example.com/resource'),
            headerParams: oauthParams,
            extraPairs: const [],
            consumerSecret: authOAuth1Model1.consumerSecret,
            tokenSecret: authOAuth1Model1.tokenSecret,
          ),
        );
      },
    );

    test(
      'explicit uri passed to generateOAuth1AuthHeader is used for signing',
      () {
        const request = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.example.com/resource',
        );

        final header = generateOAuth1AuthHeader(
          authOAuth1Model1,
          request,
          uri: Uri.parse('https://api.example.com/resource?page=2'),
        );
        final oauthParams = _parseOAuthHeader(header);

        expect(
          oauthParams['oauth_signature'],
          _expectedSignature(
            method: 'GET',
            uri: Uri.parse('https://api.example.com/resource'),
            headerParams: oauthParams,
            extraPairs: [
              ['page', '2'],
            ],
            consumerSecret: authOAuth1Model1.consumerSecret,
            tokenSecret: authOAuth1Model1.tokenSecret,
          ),
        );
      },
    );
  });
}
