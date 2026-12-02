import 'dart:convert';

import 'package:better_networking/better_networking.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

/// Percent-encodes [param] following RFC 5849, mirroring the encoding used
/// by the signature base string builder.
String _encodeParam(String param) {
  return Uri.encodeComponent(param)
      .replaceAll('!', '%21')
      .replaceAll('*', '%2A')
      .replaceAll("'", '%27')
      .replaceAll('(', '%28')
      .replaceAll(')', '%29');
}

/// Parses an `OAuth ...` Authorization header into a map of decoded
/// parameter names to values.
Map<String, String> _parseOAuthHeader(String header) {
  final params = <String, String>{};
  final body = header.startsWith('OAuth ') ? header.substring(6) : header;
  for (final pair in body.split(',')) {
    final match = RegExp(r'(\w+)="([^"]*)"').firstMatch(pair.trim());
    if (match != null) {
      params[match.group(1)!] = Uri.decodeComponent(match.group(2)!);
    }
  }
  return params;
}

/// Recomputes the OAuth 1.0a HMAC-SHA1 signature the way a server would:
/// over the request method, the base URI, and every name/value pair that
/// is sent (OAuth parameters plus all query parameters, including
/// repeated names).
String _expectedSignature({
  required String method,
  required Uri uri,
  required Map<String, String> oauthParams,
  required String consumerSecret,
  required String tokenSecret,
}) {
  final encodedParams = <(String, String)>[];

  void addParam(String name, String value) {
    encodedParams.add((_encodeParam(name), _encodeParam(value)));
  }

  oauthParams.forEach((k, v) {
    if (k != 'oauth_signature' && k != 'realm') {
      addParam(k, v);
    }
  });
  uri.queryParametersAll.forEach((k, values) {
    for (final v in values) {
      addParam(k, v);
    }
  });

  encodedParams.sort((a, b) {
    final nameComparison = a.$1.compareTo(b.$1);
    return nameComparison != 0 ? nameComparison : a.$2.compareTo(b.$2);
  });

  final baseParams = encodedParams.map((p) => '${p.$1}=${p.$2}').join('&');
  final baseUri = uri.origin + uri.path;
  final baseString =
      '${method.toUpperCase()}&${Uri.encodeComponent(baseUri)}&'
      '${Uri.encodeComponent(baseParams)}';

  final signingKey =
      '${Uri.encodeComponent(consumerSecret)}&${Uri.encodeComponent(tokenSecret)}';
  final hmac = Hmac(sha1, utf8.encode(signingKey));
  return base64Encode(hmac.convert(utf8.encode(baseString)).bytes);
}

Future<void> _expectValidSignature(
  HttpRequestModel requestModel,
  AuthOAuth1Model oauth1Model,
) async {
  // Resolve the URI exactly like the HTTP service does before signing:
  // Params tab rows are merged into the query string first.
  final (uri, uriError) = getValidRequestUri(
    requestModel.url,
    requestModel.enabledParams,
  );
  expect(uriError, isNull);
  expect(uri, isNotNull);

  final authModel = AuthModel(type: APIAuthType.oauth1, oauth1: oauth1Model);
  final result = await handleAuth(requestModel, authModel, requestUri: uri);

  final authHeader = result.headers
      ?.firstWhere((h) => h.name.toLowerCase() == 'authorization')
      .value;
  expect(authHeader, isNotNull);
  expect(authHeader, startsWith('OAuth '));

  final oauthParams = _parseOAuthHeader(authHeader!);
  final expected = _expectedSignature(
    method: requestModel.method.name,
    uri: uri!,
    oauthParams: oauthParams,
    consumerSecret: oauth1Model.consumerSecret,
    tokenSecret: oauth1Model.tokenSecret ?? '',
  );

  expect(oauthParams['oauth_signature'], expected);
}

void main() {
  group('OAuth 1.0 signature base string', () {
    const oauth1Model = AuthOAuth1Model(
      consumerKey: 'test-consumer-key',
      consumerSecret: 'test-consumer-secret',
      accessToken: 'test-access-token',
      tokenSecret: 'test-token-secret',
    );

    test('given a query param added via the Params tab '
        'when signing then the param is covered by the signature', () async {
      const requestModel = HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://api.example.com/resource',
        params: [NameValueModel(name: 'page', value: '2')],
        isParamEnabledList: [true],
      );

      await _expectValidSignature(requestModel, oauth1Model);
    });

    test('given repeated query param names in the URL '
        'when signing then every value is covered by the signature', () async {
      const requestModel = HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://api.example.com/resource?tag=a&tag=b',
      );

      await _expectValidSignature(requestModel, oauth1Model);
    });

    test(
      'given URL query params merged with Params tab rows '
      'when signing then all sent params are covered by the signature',
      () async {
        const requestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.example.com/resource?filter=active&tag=a&tag=b',
          params: [
            NameValueModel(name: 'page', value: '2'),
            NameValueModel(name: 'tag', value: 'c'),
          ],
          isParamEnabledList: [true, true],
        );

        await _expectValidSignature(requestModel, oauth1Model);
      },
    );
  });
}
