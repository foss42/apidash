import 'package:apidash/codegen/codegen.dart';
import 'package:apidash/consts.dart';
import 'package:apidash/models/request_model.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:test/test.dart';

void main() {
  final codeGen = Codegen();

  group('URL scheme resolution in code generation', () {
    final testCases = {
      'localhost:3000': 'http://localhost:3000',
      '127.0.0.1:18765/': 'http://127.0.0.1:18765/',
      'localhost:3000/users': 'http://localhost:3000/users',
      'example.com': 'https://example.com',
      'http://example.com': 'http://example.com',
      'https://localhost:3000': 'https://localhost:3000',
      'http://127.0.0.1:8080': 'http://127.0.0.1:8080',
      '  localhost:3000  ': 'http://localhost:3000',
      '  127.0.0.1:18765/  ': 'http://127.0.0.1:18765/',
      '  example.com  ': 'https://example.com',
    };

    for (final entry in testCases.entries) {
      test('resolves ${entry.key} correctly', () {
        final requestModel = RequestModel(
          id: 'test',
          httpRequestModel: HttpRequestModel(url: entry.key),
        );

        final generatedCode = codeGen.getCode(
          CodegenLanguage.curl,
          requestModel,
          SupportedUriSchemes.https,
        );

        expect(generatedCode, "curl --url '${entry.value}'");
      });
    }

    test('respects custom HTTP default scheme', () {
      const requestModel = RequestModel(
        id: 'test',
        httpRequestModel: HttpRequestModel(url: 'example.com'),
      );

      final generatedCode = codeGen.getCode(
        CodegenLanguage.curl,
        requestModel,
        SupportedUriSchemes.http,
      );

      expect(generatedCode, "curl --url 'http://example.com'");
    });
  });
}
