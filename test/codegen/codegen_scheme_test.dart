import 'package:apidash/codegen/codegen.dart';
import 'package:apidash/consts.dart';
import 'package:apidash/models/models.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final codegen = Codegen();

  String? curlFor(
    String url, {
    SupportedUriSchemes defaultUriScheme = SupportedUriSchemes.https,
  }) {
    final requestModel = RequestModel(
      id: 'test-id',
      httpRequestModel: HttpRequestModel(url: url),
    );
    return codegen.getCode(
      CodegenLanguage.curl,
      requestModel,
      defaultUriScheme,
    );
  }

  group('Codegen URI scheme resolution (#2095)', () {
    test('uses http for localhost without scheme even when default is https', () {
      expect(
        curlFor('localhost:8080/api'),
        contains("curl --url 'http://localhost:8080/api'"),
      );
    });

    test('uses http for IPv4 without scheme even when default is https', () {
      expect(
        curlFor('127.0.0.1:18765/'),
        contains("curl --url 'http://127.0.0.1:18765/'"),
      );
    });

    test('trims whitespace before resolving localhost/IPv4 scheme', () {
      expect(
        curlFor('  127.0.0.1:18765/  '),
        contains("curl --url 'http://127.0.0.1:18765/'"),
      );
    });

    test('uses default scheme for regular domains without scheme', () {
      expect(
        curlFor('api.example.com/v1'),
        contains("curl --url 'https://api.example.com/v1'"),
      );
      expect(
        curlFor(
          'api.example.com/v1',
          defaultUriScheme: SupportedUriSchemes.http,
        ),
        contains("curl --url 'http://api.example.com/v1'"),
      );
    });

    test('preserves explicitly specified schemes', () {
      expect(
        curlFor('https://localhost:8443/secure'),
        contains("curl --url 'https://localhost:8443/secure'"),
      );
      expect(
        curlFor('http://api.example.com/v1'),
        contains("curl --url 'http://api.example.com/v1'"),
      );
    });
  });
}
