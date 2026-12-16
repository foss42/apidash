import 'package:better_networking/better_networking.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:test/test.dart';

void main() {
  const httpRequestModel = HttpRequestModel(
    method: HTTPVerb.get,
    url: 'https://api.apidash.dev/echo',
  );

  group('handleStaticAuth', () {
    test('returns the request unchanged when auth is null', () {
      expect(handleStaticAuth(httpRequestModel, null), httpRequestModel);
    });

    test('returns the request unchanged for None auth', () {
      expect(
        handleStaticAuth(
          httpRequestModel,
          const AuthModel(type: APIAuthType.none),
        ),
        httpRequestModel,
      );
    });

    test('adds a Basic Authorization header', () {
      final result = handleStaticAuth(
        httpRequestModel,
        const AuthModel(
          type: APIAuthType.basic,
          basic: AuthBasicAuthModel(username: 'apidash', password: 'secret'),
        ),
      );
      expect(result.headers, const [
        NameValueModel(
          name: 'Authorization',
          value: 'Basic YXBpZGFzaDpzZWNyZXQ=',
        ),
      ]);
      expect(result.isHeaderEnabledList, [true]);
    });

    test('adds a Bearer Authorization header', () {
      final result = handleStaticAuth(
        httpRequestModel,
        const AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'my-token'),
        ),
      );
      expect(result.headers, const [
        NameValueModel(name: 'Authorization', value: 'Bearer my-token'),
      ]);
      expect(result.isHeaderEnabledList, [true]);
    });

    test('adds an API Key header with the default name', () {
      final result = handleStaticAuth(
        httpRequestModel,
        const AuthModel(
          type: APIAuthType.apiKey,
          apikey: AuthApiKeyModel(key: 'abc123'),
        ),
      );
      expect(result.headers, const [
        NameValueModel(name: 'x-api-key', value: 'abc123'),
      ]);
    });

    test('adds an API Key query param', () {
      final result = handleStaticAuth(
        httpRequestModel,
        const AuthModel(
          type: APIAuthType.apiKey,
          apikey: AuthApiKeyModel(
            key: 'abc123',
            location: 'query',
            name: 'api_key',
          ),
        ),
      );
      expect(result.params, const [
        NameValueModel(name: 'api_key', value: 'abc123'),
      ]);
      expect(result.isParamEnabledList, [true]);
      expect(result.headers, isEmpty);
    });

    test('adds a signed JWT with the header prefix', () {
      final result = handleStaticAuth(
        httpRequestModel,
        const AuthModel(
          type: APIAuthType.jwt,
          jwt: AuthJwtModel(
            secret: 'secret',
            payload: '{"sub":"1234567890"}',
            addTokenTo: 'header',
            algorithm: 'HS256',
            isSecretBase64Encoded: false,
            headerPrefix: 'Bearer',
            queryParamKey: 'token',
            header: '',
          ),
        ),
      );
      final value = result.headers!.single.value;
      expect(result.headers!.single.name, 'Authorization');
      expect(value, startsWith('Bearer '));
      final jwt = JWT.verify(
        value.substring('Bearer '.length),
        SecretKey('secret'),
      );
      expect(jwt.payload['sub'], '1234567890');
    });

    test('adds a JWT query param named "token" when no key is set', () {
      final result = handleStaticAuth(
        httpRequestModel,
        const AuthModel(
          type: APIAuthType.jwt,
          jwt: AuthJwtModel(
            secret: 'secret',
            payload: '{}',
            addTokenTo: 'query',
            algorithm: 'HS256',
            isSecretBase64Encoded: false,
            headerPrefix: 'Bearer',
            queryParamKey: '',
            header: '',
          ),
        ),
      );
      expect(result.params!.single.name, 'token');
      expect(result.isParamEnabledList, [true]);
    });

    test('keeps existing headers and their enabled state', () {
      final result = handleStaticAuth(
        httpRequestModel.copyWith(
          headers: const [
            NameValueModel(name: 'Accept', value: '*/*'),
            NameValueModel(name: 'X-Debug', value: '1'),
          ],
          isHeaderEnabledList: const [true, false],
        ),
        const AuthModel(
          type: APIAuthType.bearer,
          bearer: AuthBearerModel(token: 'my-token'),
        ),
      );
      expect(result.headers, const [
        NameValueModel(name: 'Accept', value: '*/*'),
        NameValueModel(name: 'X-Debug', value: '1'),
        NameValueModel(name: 'Authorization', value: 'Bearer my-token'),
      ]);
      expect(result.isHeaderEnabledList, [true, false, true]);
    });

    test('does not apply Digest, OAuth 1.0 or OAuth 2.0 auth', () {
      for (final type in [
        APIAuthType.digest,
        APIAuthType.oauth1,
        APIAuthType.oauth2,
      ]) {
        expect(
          handleStaticAuth(httpRequestModel, AuthModel(type: type)),
          httpRequestModel,
        );
      }
    });

    test('handleAuth gives the same result for static auth', () async {
      const auth = AuthModel(
        type: APIAuthType.bearer,
        bearer: AuthBearerModel(token: 'my-token'),
      );
      expect(
        await handleAuth(httpRequestModel, auth),
        handleStaticAuth(httpRequestModel, auth),
      );
    });
  });
}
