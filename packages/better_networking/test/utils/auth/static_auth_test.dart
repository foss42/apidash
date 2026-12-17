import 'package:better_networking/better_networking.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:test/test.dart';

void main() {
  const baseRequest = HttpRequestModel(
    method: HTTPVerb.get,
    url: 'https://api.apidash.dev/echo',
  );

  group('handleStaticAuth', () {
    test('returns request unchanged when auth is null or none', () {
      expect(handleStaticAuth(baseRequest, null), baseRequest);
      expect(
        handleStaticAuth(baseRequest, const AuthModel(type: APIAuthType.none)),
        baseRequest,
      );
    });

    test('adds Basic Authorization header', () {
      final result = handleStaticAuth(
        baseRequest,
        const AuthModel(
          type: APIAuthType.basic,
          basic: AuthBasicAuthModel(username: 'apidash', password: 'secret'),
        ),
      );
      expect(
        result.enabledHeadersMap['Authorization'],
        'Basic YXBpZGFzaDpzZWNyZXQ=',
      );
      expect(result.isHeaderEnabledList, [true]);
    });

    test(
      'adds Bearer Authorization header and aligns null isHeaderEnabledList',
      () {
        const reqWithHeader = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://api.apidash.dev/echo',
          headers: [NameValueModel(name: 'User-Agent', value: 'API-Dash')],
        );
        final result = handleStaticAuth(
          reqWithHeader,
          const AuthModel(
            type: APIAuthType.bearer,
            bearer: AuthBearerModel(token: 'my-token'),
          ),
        );
        expect(result.headers?.length, 2);
        expect(result.isHeaderEnabledList, [true, true]);
        expect(result.enabledHeadersMap, {
          'User-Agent': 'API-Dash',
          'Authorization': 'Bearer my-token',
        });
      },
    );

    test('preserves disabled existing headers when appending Bearer token', () {
      const reqWithDisabledHeader = HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://api.apidash.dev/echo',
        headers: [NameValueModel(name: 'X-Disabled', value: '0')],
        isHeaderEnabledList: [false],
      );
      final result = handleStaticAuth(
        reqWithDisabledHeader,
        const AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'my-token'),
        ),
      );
      expect(result.isHeaderEnabledList, [false, true]);
      expect(result.enabledHeadersMap, {'Authorization': 'Bearer my-token'});
    });

    test('adds API Key header and query param, and skips empty key name', () {
      final headerResult = handleStaticAuth(
        baseRequest,
        const AuthModel(
          type: APIAuthType.apiKey,
          apikey: AuthApiKeyModel(
            key: 'abc123',
            name: 'x-api-key',
            location: 'header',
          ),
        ),
      );
      expect(headerResult.enabledHeadersMap['x-api-key'], 'abc123');

      const reqWithNullParamFlags = HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://api.apidash.dev/echo',
        params: [NameValueModel(name: 'foo', value: 'bar')],
      );
      final queryResult = handleStaticAuth(
        reqWithNullParamFlags,
        const AuthModel(
          type: APIAuthType.apiKey,
          apikey: AuthApiKeyModel(
            key: 'abc123',
            name: 'api_key',
            location: 'query',
          ),
        ),
      );
      expect(queryResult.isParamEnabledList, [true, true]);
      expect(queryResult.enabledParamsMap, {
        'foo': ['bar'],
        'api_key': ['abc123'],
      });

      final emptyNameResult = handleStaticAuth(
        baseRequest,
        const AuthModel(
          type: APIAuthType.apiKey,
          apikey: AuthApiKeyModel(key: 'abc123', name: '', location: 'header'),
        ),
      );
      expect(emptyNameResult, baseRequest);
    });

    test('adds JWT in header or query param', () {
      final headerResult = handleStaticAuth(
        baseRequest,
        const AuthModel(
          type: APIAuthType.jwt,
          jwt: AuthJwtModel(
            secret: 'super-secret-key',
            payload: '{"sub":"123","iat":1700000000}',
            addTokenTo: 'header',
            algorithm: 'HS256',
            isSecretBase64Encoded: false,
            headerPrefix: 'Bearer',
            queryParamKey: 'token',
            header: '{}',
          ),
        ),
      );
      final authHeader = headerResult.enabledHeadersMap['Authorization'];
      expect(authHeader, startsWith('Bearer '));
      final jwt = JWT.verify(
        authHeader!.substring('Bearer '.length),
        SecretKey('super-secret-key'),
      );
      expect(jwt.payload['sub'], '123');

      final queryResult = handleStaticAuth(
        baseRequest,
        const AuthModel(
          type: APIAuthType.jwt,
          jwt: AuthJwtModel(
            secret: 'super-secret-key',
            payload: '{"sub":"123","iat":1700000000}',
            addTokenTo: 'query',
            algorithm: 'HS256',
            isSecretBase64Encoded: false,
            headerPrefix: 'Bearer',
            queryParamKey: 'jwt_token',
            header: '{}',
          ),
        ),
      );
      final paramToken = queryResult.enabledParamsMap['jwt_token']?.single;
      expect(paramToken, isNotNull);
      final queryJwt = JWT.verify(paramToken!, SecretKey('super-secret-key'));
      expect(queryJwt.payload['sub'], '123');
    });

    test('returns request unchanged for digest, oauth1, and oauth2', () {
      const digestModel = AuthModel(
        type: APIAuthType.digest,
        digest: AuthDigestModel(
          username: 'u',
          password: 'p',
          realm: '',
          nonce: '',
          algorithm: 'MD5',
          qop: 'auth',
          opaque: '',
        ),
      );
      const oauth1Model = AuthModel(
        type: APIAuthType.oauth1,
        oauth1: AuthOAuth1Model(consumerKey: 'ck', consumerSecret: 'cs'),
      );
      const oauth2Model = AuthModel(
        type: APIAuthType.oauth2,
        oauth2: AuthOAuth2Model(
          grantType: OAuth2GrantType.clientCredentials,
          authorizationUrl: 'https://example.com/auth',
          accessTokenUrl: 'https://example.com/token',
          clientId: 'cid',
          clientSecret: 'csec',
        ),
      );
      expect(handleStaticAuth(baseRequest, digestModel), baseRequest);
      expect(handleStaticAuth(baseRequest, oauth1Model), baseRequest);
      expect(handleStaticAuth(baseRequest, oauth2Model), baseRequest);
    });
  });

  group('handleAuth delegation', () {
    test(
      'delegates static auth types identically to handleStaticAuth',
      () async {
        const auth = AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'delegated-token'),
        );
        final asyncResult = await handleAuth(baseRequest, auth);
        final syncResult = handleStaticAuth(baseRequest, auth);
        expect(asyncResult, syncResult);
      },
    );
  });
}
