import 'package:apidash/codegen/codegen.dart';
import 'package:apidash/consts.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:test/test.dart';

void main() {
  final codeGen = Codegen();

  const basicAuthRequest = RequestModel(
    id: 'auth_basic',
    apiType: APIType.rest,
    httpRequestModel: HttpRequestModel(
      method: HTTPVerb.get,
      url: 'https://api.apidash.dev/echo',
      authModel: AuthModel(
        type: APIAuthType.basic,
        basic: AuthBasicAuthModel(username: 'apidash', password: 'secret'),
      ),
    ),
  );

  const bearerAuthRequest = RequestModel(
    id: 'auth_bearer',
    apiType: APIType.rest,
    httpRequestModel: HttpRequestModel(
      method: HTTPVerb.get,
      url: 'https://api.apidash.dev/echo',
      headers: [NameValueModel(name: 'User-Agent', value: 'Test Agent')],
      authModel: AuthModel(
        type: APIAuthType.bearer,
        bearer: AuthBearerModel(token: 'my-token'),
      ),
    ),
  );

  const apiKeyHeaderRequest = RequestModel(
    id: 'auth_apikey_header',
    apiType: APIType.rest,
    httpRequestModel: HttpRequestModel(
      method: HTTPVerb.get,
      url: 'https://api.apidash.dev/echo',
      authModel: AuthModel(
        type: APIAuthType.apiKey,
        apikey: AuthApiKeyModel(
          key: 'abc123',
          name: 'x-api-key',
          location: 'header',
        ),
      ),
    ),
  );

  const apiKeyQueryRequest = RequestModel(
    id: 'auth_apikey_query',
    apiType: APIType.rest,
    httpRequestModel: HttpRequestModel(
      method: HTTPVerb.get,
      url: 'https://api.apidash.dev/echo',
      authModel: AuthModel(
        type: APIAuthType.apiKey,
        apikey: AuthApiKeyModel(
          key: 'abc123',
          name: 'api_key',
          location: 'query',
        ),
      ),
    ),
  );

  const jwtHeaderRequest = RequestModel(
    id: 'auth_jwt_header',
    apiType: APIType.rest,
    httpRequestModel: HttpRequestModel(
      method: HTTPVerb.get,
      url: 'https://api.apidash.dev/echo',
      authModel: AuthModel(
        type: APIAuthType.jwt,
        jwt: AuthJwtModel(
          secret: 'my-secret',
          payload: '{"sub":"user1","iat":1700000000}',
          addTokenTo: 'header',
          algorithm: 'HS256',
          isSecretBase64Encoded: false,
          headerPrefix: 'Bearer',
          queryParamKey: 'token',
          header: '{}',
        ),
      ),
    ),
  );

  const invalidJwtRequest = RequestModel(
    id: 'auth_jwt_invalid',
    apiType: APIType.rest,
    httpRequestModel: HttpRequestModel(
      method: HTTPVerb.get,
      url: 'https://api.apidash.dev/echo',
      authModel: AuthModel(
        type: APIAuthType.jwt,
        jwt: AuthJwtModel(
          secret: '',
          privateKey: 'not-a-valid-pem',
          payload: '{}',
          addTokenTo: 'header',
          algorithm: 'RS256',
          isSecretBase64Encoded: false,
          headerPrefix: 'Bearer',
          queryParamKey: 'token',
          header: '{}',
        ),
      ),
    ),
  );

  group('Codegen with static auth', () {
    test('Basic Auth is added as Authorization header in cURL', () {
      const expectedCode = r"""curl --url 'https://api.apidash.dev/echo' \
  --header 'Authorization: Basic YXBpZGFzaDpzZWNyZXQ='""";
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          basicAuthRequest,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });

    test(
      'Bearer Token preserves existing headers even with null enabled list',
      () {
        const expectedCode = r"""curl --url 'https://api.apidash.dev/echo' \
  --header 'User-Agent: Test Agent' \
  --header 'Authorization: Bearer my-token'""";
        expect(
          codeGen.getCode(
            CodegenLanguage.curl,
            bearerAuthRequest,
            SupportedUriSchemes.https,
          ),
          expectedCode,
        );
      },
    );

    test('Bearer Token is included in Python (requests) and JS (fetch)', () {
      final pythonCode = codeGen.getCode(
        CodegenLanguage.pythonRequests,
        bearerAuthRequest,
        SupportedUriSchemes.https,
      );
      expect(pythonCode, contains('"Authorization": "Bearer my-token"'));

      final jsCode = codeGen.getCode(
        CodegenLanguage.jsFetch,
        bearerAuthRequest,
        SupportedUriSchemes.https,
      );
      expect(jsCode, contains('"Authorization": "Bearer my-token"'));
    });

    test('API Key is added as header or query param across generators', () {
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          apiKeyHeaderRequest,
          SupportedUriSchemes.https,
        ),
        r"""curl --url 'https://api.apidash.dev/echo' \
  --header 'x-api-key: abc123'""",
      );

      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          apiKeyQueryRequest,
          SupportedUriSchemes.https,
        ),
        r"""curl --url 'https://api.apidash.dev/echo?api_key=abc123'""",
      );

      final harCode = codeGen.getCode(
        CodegenLanguage.har,
        apiKeyQueryRequest,
        SupportedUriSchemes.https,
      );
      expect(
        harCode,
        contains('"url": "https://api.apidash.dev/echo?api_key=abc123"'),
      );
    });

    test(
      'JWT Bearer token is generated and included in Authorization header',
      () {
        final code = codeGen.getCode(
          CodegenLanguage.curl,
          jwtHeaderRequest,
          SupportedUriSchemes.https,
        );
        expect(code, contains("--header 'Authorization: Bearer eyJ"));
      },
    );

    test('invalid JWT key falls back cleanly without throwing', () {
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          invalidJwtRequest,
          SupportedUriSchemes.https,
        ),
        r"""curl --url 'https://api.apidash.dev/echo'""",
      );
    });
  });
}
