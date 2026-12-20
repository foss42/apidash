import 'dart:convert';

import 'package:better_networking/better_networking.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

void main() {
  group('Authentication Handling Tests', () {
    test(
      'given sendHttpRequest when no authentication is provided then it should not throw any error',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        final result = await sendHttpRequest(
          'test-request',
          APIType.rest,
          httpRequestModel,
        );

        expect(
          result.$1?.request?.url.toString(),
          equals('https://api.apidash.dev/users'),
        );
      },
    );
    test(
      'given handleAuth when no authentication is provided then it should return the same httpRequestModel',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        final result = await handleAuth(httpRequestModel, null);

        expect(result.headers, isNull);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when none authentication type is provided then it should add any headers or throw errors',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.none);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNull);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when basic authentication fields are provided then it should add an authorization header',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const basicAuth = AuthBasicAuthModel(
          username: 'testuser',
          password: 'testpass',
        );
        const authModel = AuthModel(type: APIAuthType.basic, basic: basicAuth);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'authorization'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when handle bearer authentication fields are provided then it should add an authorization header',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const bearerAuth = AuthBearerModel(token: 'bearer-token-123');
        const authModel = AuthModel(
          type: APIAuthType.bearer,
          bearer: bearerAuth,
        );

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'authorization'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when API key authentication fields are provided then it should add an authorization header',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const apiKeyAuth = AuthApiKeyModel(
          key: 'api-key-123',
          location: 'header',
          name: 'X-API-Key',
        );
        const authModel = AuthModel(
          type: APIAuthType.apiKey,
          apikey: apiKeyAuth,
        );

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'x-api-key'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when API key authentication fields are provided then it should add an authorization query',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const apiKeyAuth = AuthApiKeyModel(
          key: 'api-key-123',
          location: 'query',
          name: 'apikey',
        );
        const authModel = AuthModel(
          type: APIAuthType.apiKey,
          apikey: apiKeyAuth,
        );

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.params, isNotEmpty);
        expect(result.params?.any((p) => p.name == 'apikey'), isTrue);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when JWT authentication fields are provided then it should add an authorization header',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const jwtAuth = AuthJwtModel(
          secret: 'jwt-secret',
          payload: '{"sub": "1234567890"}',
          addTokenTo: 'header',
          algorithm: 'HS256',
          isSecretBase64Encoded: false,
          headerPrefix: 'Bearer',
          queryParamKey: 'token',
          header: 'Authorization',
        );
        const authModel = AuthModel(type: APIAuthType.jwt, jwt: jwtAuth);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'authorization'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when digest authentication fields are provided then it should add an authorization header',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const digestAuth = AuthDigestModel(
          username: 'digestuser',
          password: 'digestpass',
          realm: 'test-realm',
          nonce: 'test-nonce',
          algorithm: 'MD5',
          qop: 'auth',
          opaque: 'test-opaque',
        );
        const authModel = AuthModel(
          type: APIAuthType.digest,
          digest: digestAuth,
        );

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'authorization'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when multiple headers are provided then it should add an authorization header to the existing headers',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
          headers: [
            NameValueModel(name: 'Content-Type', value: 'application/json'),
            NameValueModel(name: 'Accept', value: 'application/json'),
          ],
        );

        const bearerAuth = AuthBearerModel(token: 'bearer-token-123');
        const authModel = AuthModel(
          type: APIAuthType.bearer,
          bearer: bearerAuth,
        );

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(result.headers?.any((h) => h.name == 'Content-Type'), isTrue);
        expect(result.headers?.any((h) => h.name == 'Accept'), isTrue);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'authorization'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when multiple params are provided then it should add it to the existing params',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
          params: [
            NameValueModel(name: 'limit', value: '10'),
            NameValueModel(name: 'offset', value: '0'),
          ],
        );

        const apiKeyAuth = AuthApiKeyModel(
          key: 'api-key-123',
          location: 'query',
          name: 'apikey',
        );
        const authModel = AuthModel(
          type: APIAuthType.apiKey,
          apikey: apiKeyAuth,
        );

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.params, isNotEmpty);
        expect(result.params?.any((p) => p.name == 'limit'), isTrue);
        expect(result.params?.any((p) => p.name == 'offset'), isTrue);
        expect(result.params?.any((p) => p.name == 'apikey'), isTrue);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when special characters are provided it should not throw an error',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const basicAuth = AuthBasicAuthModel(
          username: 'user@domain.com',
          password: r'P@ssw0rd!@#$%^&*()',
        );
        const authModel = AuthModel(type: APIAuthType.basic, basic: basicAuth);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'authorization'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when no values are provided it should not throw an error',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const basicAuth = AuthBasicAuthModel(username: '', password: '');
        const authModel = AuthModel(type: APIAuthType.basic, basic: basicAuth);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        expect(
          result.headers?.any((h) => h.name.toLowerCase() == 'authorization'),
          isTrue,
        );
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when JWT authentication with query parameter is provided then it should add to query params',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const jwtAuth = AuthJwtModel(
          secret: 'jwt-secret',
          payload: '{"sub": "1234567890"}',
          addTokenTo: 'query',
          algorithm: 'HS256',
          isSecretBase64Encoded: false,
          headerPrefix: 'Bearer',
          queryParamKey: 'access_token',
          header: 'Authorization',
        );
        const authModel = AuthModel(type: APIAuthType.jwt, jwt: jwtAuth);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.params, isNotEmpty);
        expect(result.params?.any((p) => p.name == 'access_token'), isTrue);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when JWT authentication with empty query param key then it should use default "token"',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const jwtAuth = AuthJwtModel(
          secret: 'jwt-secret',
          payload: '{"sub": "1234567890"}',
          addTokenTo: 'query',
          algorithm: 'HS256',
          isSecretBase64Encoded: false,
          headerPrefix: 'Bearer',
          queryParamKey: '',
          header: 'Authorization',
        );
        const authModel = AuthModel(type: APIAuthType.jwt, jwt: jwtAuth);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.params, isNotEmpty);
        expect(result.params?.any((p) => p.name == 'token'), isTrue);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when JWT authentication with empty header prefix then it should not add prefix',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const jwtAuth = AuthJwtModel(
          secret: 'jwt-secret',
          payload: '{"sub": "1234567890"}',
          addTokenTo: 'header',
          algorithm: 'HS256',
          isSecretBase64Encoded: false,
          headerPrefix: '',
          queryParamKey: 'token',
          header: 'Authorization',
        );
        const authModel = AuthModel(type: APIAuthType.jwt, jwt: jwtAuth);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isNotEmpty);
        final authHeader = result.headers?.firstWhere(
          (h) => h.name.toLowerCase() == 'authorization',
        );
        expect(authHeader?.value, isNotNull);
        expect(authHeader?.value?.startsWith('Bearer '), isFalse);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when OAuth1 authentication is provided but oauth1 data is null then it should not add headers',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.oauth1);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isEmpty);
        expect(result.isHeaderEnabledList, isEmpty);
      },
    );

    // Regression tests for #1968: the OAuth 1.0 signature must cover the
    // enabled Params-tab rows and every value of a repeated query key.
    // The nonce/timestamp are random, so each test reads them back from the
    // Authorization header and recomputes the expected HMAC-SHA1 signature
    // over the parameter string that RFC 5849 requires.
    String expectedOAuth1Signature(
      String authorizationHeader, {
      required String baseUri,
      required List<(String, String)> queryParams,
    }) {
      String headerValue(String name) {
        final match = RegExp('$name="([^"]*)"').firstMatch(authorizationHeader);
        expect(match, isNotNull, reason: '$name missing from header');
        return Uri.decodeComponent(match!.group(1)!);
      }

      String encode(String s) => Uri.encodeComponent(s)
          .replaceAll('!', '%21')
          .replaceAll('*', '%2A')
          .replaceAll("'", '%27')
          .replaceAll('(', '%28')
          .replaceAll(')', '%29');

      final pairs =
          <(String, String)>[
            ('oauth_consumer_key', 'consumer-key'),
            ('oauth_nonce', headerValue('oauth_nonce')),
            ('oauth_signature_method', 'HMAC-SHA1'),
            ('oauth_timestamp', headerValue('oauth_timestamp')),
            ('oauth_version', '1.0'),
            ...queryParams,
          ].map((p) => (encode(p.$1), encode(p.$2))).toList()..sort((a, b) {
            final byKey = a.$1.compareTo(b.$1);
            return byKey != 0 ? byKey : a.$2.compareTo(b.$2);
          });
      final baseParams = pairs.map((p) => '${p.$1}=${p.$2}').join('&');
      final baseString = 'GET&${encode(baseUri)}&${encode(baseParams)}';
      final digest = Hmac(
        sha1,
        utf8.encode('consumer-secret&'),
      ).convert(utf8.encode(baseString)).bytes;
      return base64Encode(digest);
    }

    Future<String> oauth1AuthorizationHeader(HttpRequestModel request) async {
      const authModel = AuthModel(
        type: APIAuthType.oauth1,
        oauth1: AuthOAuth1Model(
          consumerKey: 'consumer-key',
          consumerSecret: 'consumer-secret',
        ),
      );
      final result = await handleAuth(request, authModel);
      final header = result.headers?.firstWhere(
        (h) => h.name.toLowerCase() == 'authorization',
      );
      expect(header?.value, isNotNull);
      return header!.value!;
    }

    String signatureOf(String authorizationHeader) {
      final match = RegExp(
        r'oauth_signature="([^"]*)"',
      ).firstMatch(authorizationHeader);
      expect(match, isNotNull);
      return Uri.decodeComponent(match!.group(1)!);
    }

    test(
      'given handleAuth when OAuth1 request has Params-tab rows then signature covers them and ignores disabled rows',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users?code=IND',
          params: [
            NameValueModel(name: 'q', value: 'search term'),
            NameValueModel(name: 'debug', value: '1'),
          ],
          isParamEnabledList: [true, false],
        );

        final header = await oauth1AuthorizationHeader(httpRequestModel);

        expect(
          signatureOf(header),
          equals(
            expectedOAuth1Signature(
              header,
              baseUri: 'https://api.apidash.dev/users',
              queryParams: [('code', 'IND'), ('q', 'search term')],
            ),
          ),
        );
      },
    );

    test(
      'given handleAuth when OAuth1 request repeats a query key then signature covers every value',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users?tag=b&tag=a',
          params: [NameValueModel(name: 'tag', value: 'c')],
          isParamEnabledList: [true],
        );

        final header = await oauth1AuthorizationHeader(httpRequestModel);

        expect(
          signatureOf(header),
          equals(
            expectedOAuth1Signature(
              header,
              baseUri: 'https://api.apidash.dev/users',
              queryParams: [('tag', 'a'), ('tag', 'b'), ('tag', 'c')],
            ),
          ),
        );
      },
    );

    test(
      'given handleAuth when OAuth2 authentication is provided but oauth2 data is null then it should throw Exception',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.oauth2);

        expect(
          () async => await handleAuth(httpRequestModel, authModel),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains('Failed to get OAuth2 Data'),
            ),
          ),
        );
      },
    );

    test(
      'given handleAuth when basic auth model is null then it should not add headers',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.basic, basic: null);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isEmpty);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when bearer auth model is null then it should not add headers',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.bearer, bearer: null);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isEmpty);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when JWT auth model is null then it should not add headers',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.jwt, jwt: null);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isEmpty);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when API key auth model is null then it should not add headers or params',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.apiKey, apikey: null);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isEmpty);
        expect(result.params, isEmpty);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );

    test(
      'given handleAuth when digest auth model is null then it should not add headers',
      () async {
        const httpRequestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/users',
        );

        const authModel = AuthModel(type: APIAuthType.digest, digest: null);

        final result = await handleAuth(httpRequestModel, authModel);

        expect(result.headers, isEmpty);
        expect(result.url, equals('https://api.apidash.dev/users'));
      },
    );
  });
}
