import 'package:apidash/codegen/codegen.dart';
import 'package:apidash/consts.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:test/test.dart';
import '../models/http_request_models.dart';
import '../models/request_models.dart';

void main() {
  final codeGen = Codegen();

  group('Codegen with static auth', () {
    test('Basic Auth is added as an Authorization header', () {
      const expectedCode = r"""curl --url 'https://api.apidash.dev/echo' \
  --header 'Authorization: Basic YXBpZGFzaDpzZWNyZXQ='""";
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          requestModelGetBasicAuth,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });

    test('Bearer Token is added after the existing headers', () {
      const expectedCode = r"""curl --url 'https://api.apidash.dev/echo' \
  --header 'User-Agent: Test Agent' \
  --header 'Authorization: Bearer my-token'""";
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          requestModelGetBearerAuth,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });

    test('Bearer Token is added in Python (requests)', () {
      const expectedCode = r"""import requests

url = 'https://api.apidash.dev/echo'

headers = {
  "User-Agent": "Test Agent",
  "Authorization": "Bearer my-token"
}

response = requests.get(url, headers=headers)

print('Status Code:', response.status_code)
print('Response Body:', response.text)
""";
      expect(
        codeGen.getCode(
          CodegenLanguage.pythonRequests,
          requestModelGetBearerAuth,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });

    test('API Key is added as a header', () {
      const expectedCode = r"""curl --url 'https://api.apidash.dev/echo' \
  --header 'x-api-key: abc123'""";
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          requestModelGetApiKeyHeaderAuth,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });

    test('API Key is added as a query param', () {
      const expectedCode =
          r"""curl --url 'https://api.apidash.dev/echo?api_key=abc123'""";
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          requestModelGetApiKeyQueryAuth,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });

    test('API Key query param is added in HAR', () {
      const expectedCode = r"""{
  "method": "GET",
  "url": "https://api.apidash.dev/echo?api_key=abc123",
  "httpVersion": "HTTP/1.1",
  "queryString": [
    {
      "name": "api_key",
      "value": "abc123"
    }
  ],
  "headers": []
}""";
      expect(
        codeGen.getCode(
          CodegenLanguage.har,
          requestModelGetApiKeyQueryAuth,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });

    // The JWT library sets "iat" to the current time on every signing, so
    // the token differs on each run: check its shape instead of exact text.
    test('JWT is added as a signed Bearer token', () {
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          requestModelGetJwtAuth,
          SupportedUriSchemes.https,
        ),
        matches(
          RegExp(
            r"^curl --url 'https://api\.apidash\.dev/echo' \\\n"
            r"  --header 'Authorization: Bearer "
            r"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9\.[\w-]+\.[\w-]+'$",
          ),
        ),
      );
    });

    test('Digest auth is not added to the generated code', () {
      const expectedCode = r"""curl --url 'https://api.apidash.dev/echo'""";
      expect(
        codeGen.getCode(
          CodegenLanguage.curl,
          requestModelGetDigestAuth,
          SupportedUriSchemes.https,
        ),
        expectedCode,
      );
    });
  });

  group('applyStaticAuth', () {
    test('returns the request unchanged when JWT signing fails', () {
      expect(
        codeGen.applyStaticAuth(httpRequestModelGetInvalidJwtAuth),
        httpRequestModelGetInvalidJwtAuth,
      );
    });
  });
}
