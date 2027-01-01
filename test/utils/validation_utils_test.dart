import 'package:apidash/utils/validation_utils.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('getValidationResult', () {
    test('returns error when url is empty', () {
      const req = HttpRequestModel(url: '   ');
      final result = getValidationResult(req);
      expect(result, 'Request URL is empty. Please provide a valid URL.');
    });

    test('returns error when GET request has body', () {
      const req = HttpRequestModel(
        url: 'https://api.test.com',
        method: HTTPVerb.get,
        bodyContentType: ContentType.text,
        body: 'Hello',
      );
      final result = getValidationResult(req);
      expect(result, 'GET request contains a body. This is not supported.');
    });

    test('returns error when JSON body is invalid', () {
      const req = HttpRequestModel(
        url: 'https://api.test.com',
        method: HTTPVerb.post,
        bodyContentType: ContentType.json,
        body: '{invalid_json}',
      );
      final result = getValidationResult(req);
      expect(result, startsWith('Invalid JSON in request body:'));
    });

    test('returns null when valid JSON', () {
      const req = HttpRequestModel(
        url: 'https://api.test.com',
        method: HTTPVerb.post,
        bodyContentType: ContentType.json,
        body: '{"key": "value"}',
      );
      final result = getValidationResult(req);
      expect(result, isNull);
    });

    test('returns null when valid request without body', () {
      const req = HttpRequestModel(
        url: 'https://api.test.com',
        method: HTTPVerb.get,
      );
      final result = getValidationResult(req);
      expect(result, isNull);
    });

    test('returns error for duplicate enabled single-value headers', () {
      const req = HttpRequestModel(
        url: 'https://api.test.com',
        method: HTTPVerb.get,
        headers: [
          NameValueModel(name: 'Content-Type', value: 'text/plain'),
          NameValueModel(name: 'content-type', value: 'application/json'),
        ],
        isHeaderEnabledList: [true, true],
      );
      final result = getValidationResult(req);
      expect(result, 'Duplicate request header: content-type');
    });

    test('returns null when duplicate single-value header is disabled', () {
      const req = HttpRequestModel(
        url: 'https://api.test.com',
        method: HTTPVerb.get,
        headers: [
          NameValueModel(name: 'Content-Type', value: 'text/plain'),
          NameValueModel(name: 'content-type', value: 'application/json'),
        ],
        isHeaderEnabledList: [false, true],
      );
      final result = getValidationResult(req);
      expect(result, isNull);
    });

    test('returns null for duplicate combinable headers', () {
      const req = HttpRequestModel(
        url: 'https://api.test.com',
        method: HTTPVerb.get,
        headers: [
          NameValueModel(name: 'X-Test', value: 'first'),
          NameValueModel(name: 'x-test', value: 'second'),
          NameValueModel(name: 'Cookie', value: 'a=1'),
          NameValueModel(name: 'cookie', value: 'b=2'),
        ],
        isHeaderEnabledList: [true, true, true, true],
      );
      final result = getValidationResult(req);
      expect(result, isNull);
    });

    test(
      'returns null when one manual Authorization row accompanies bearer auth',
      () {
        const req = HttpRequestModel(
          url: 'https://api.test.com',
          method: HTTPVerb.get,
          headers: [
            NameValueModel(name: 'Authorization', value: 'Bearer manual'),
          ],
          isHeaderEnabledList: [true],
          authModel: AuthModel(
            type: APIAuthType.bearer,
            bearer: AuthBearerModel(token: 'tab-token'),
          ),
        );
        final result = getValidationResult(req);
        expect(result, isNull);
      },
    );
  });
}
