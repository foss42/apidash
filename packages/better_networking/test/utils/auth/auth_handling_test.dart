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

    group('OAuth1 URL normalisation', () {
      const oauth1Auth = AuthModel(
        type: APIAuthType.oauth1,
        oauth1: AuthOAuth1Model(
          consumerKey: 'consumer-key',
          consumerSecret: 'consumer-secret',
          signatureMethod: OAuth1SignatureMethod.hmacSha1,
        ),
      );

      for (final url in [
        'api.apidash.dev/users',
        'localhost:8080/users',
        '127.0.0.1:8080/users',
      ]) {
        test(
          'given handleAuth when OAuth1 is used with scheme-less URL $url then it should add an OAuth Authorization header',
          () async {
            final httpRequestModel = HttpRequestModel(
              method: HTTPVerb.get,
              url: url,
            );

            final result = await handleAuth(httpRequestModel, oauth1Auth);

            final header = result.headers?.firstWhere(
              (h) => h.name == 'Authorization',
            );
            expect(header?.value, startsWith('OAuth '));
            expect(header?.value, contains('oauth_signature="'));
          },
        );
      }

      test(
        'given handleAuth when OAuth1 is used with an unsupported scheme then it should throw a descriptive Exception',
        () async {
          const httpRequestModel = HttpRequestModel(
            method: HTTPVerb.get,
            url: 'ftp://api.apidash.dev/users',
          );

          expect(
            () async => await handleAuth(httpRequestModel, oauth1Auth),
            throwsA(
              isA<Exception>().having(
                (e) => e.toString(),
                'message',
                allOf(
                  contains('OAuth 1.0 authentication failed'),
                  contains('Unsupported URL Scheme'),
                ),
              ),
            ),
          );
        },
      );
    });

    group('OAuth1 signed query parameters', () {
      const consumerSecret = 'consumer-secret';
      const oauth1Auth = AuthModel(
        type: APIAuthType.oauth1,
        oauth1: AuthOAuth1Model(
          consumerKey: 'consumer-key',
          consumerSecret: consumerSecret,
          signatureMethod: OAuth1SignatureMethod.hmacSha1,
        ),
      );

      // Independent RFC 5849 section 3.4.1 implementation for the expected value.
      String enc(String v) => Uri.encodeComponent(v)
          .replaceAll('!', '%21')
          .replaceAll('*', '%2A')
          .replaceAll("'", '%27')
          .replaceAll('(', '%28')
          .replaceAll(')', '%29');

      Map<String, String> parseHeader(String header) {
        final matches = RegExp(r'(\w+)="([^"]*)"').allMatches(header);
        return {
          for (final m in matches)
            m.group(1)!: Uri.decodeComponent(m.group(2)!),
        };
      }

      String expectedSignature(
        Map<String, String> oauth,
        String baseUri,
        List<(String, String)> query,
      ) {
        final pairs =
            <(String, String)>[
              for (final e in oauth.entries)
                if (e.key != 'oauth_signature') (enc(e.key), enc(e.value)),
              for (final q in query) (enc(q.$1), enc(q.$2)),
            ]..sort((a, b) {
              final c = a.$1.compareTo(b.$1);
              return c != 0 ? c : a.$2.compareTo(b.$2);
            });
        final params = pairs.map((p) => '${p.$1}=${p.$2}').join('&');
        final base = 'GET&${enc(baseUri)}&${enc(params)}';
        final digest = Hmac(
          sha1,
          utf8.encode('${enc(consumerSecret)}&'),
        ).convert(utf8.encode(base));
        return base64Encode(digest.bytes);
      }

      Future<Map<String, String>> signedHeader(HttpRequestModel model) async {
        final result = await handleAuth(model, oauth1Auth);
        final header = result.headers!.firstWhere(
          (h) => h.name == 'Authorization',
        );
        return parseHeader(header.value);
      }

      test(
        'given handleAuth when OAuth1 is used with enabled Params-tab rows then they should be signed',
        () async {
          const model = HttpRequestModel(
            method: HTTPVerb.get,
            url: 'https://api.apidash.dev/search?q=dash',
            params: [
              NameValueModel(name: 'page', value: '2'),
              NameValueModel(name: 'skipped', value: 'x'),
            ],
            isParamEnabledList: [true, false],
          );

          final oauth = await signedHeader(model);

          expect(
            oauth['oauth_signature'],
            expectedSignature(oauth, 'https://api.apidash.dev/search', [
              ('q', 'dash'),
              ('page', '2'),
            ]),
          );
        },
      );

      test(
        'given handleAuth when OAuth1 is used with a repeated URL query key then every value should be signed',
        () async {
          const model = HttpRequestModel(
            method: HTTPVerb.get,
            url: 'https://api.apidash.dev/items?tag=b&tag=a',
          );

          final oauth = await signedHeader(model);

          expect(
            oauth['oauth_signature'],
            expectedSignature(oauth, 'https://api.apidash.dev/items', [
              ('tag', 'b'),
              ('tag', 'a'),
            ]),
          );
        },
      );
    });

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
