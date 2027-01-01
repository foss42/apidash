import 'dart:convert';

import 'package:test/test.dart';
import 'package:apidash_core/apidash_core.dart';

void main() {
  group('InsomniaIO request body import', () {
    HttpRequestModel importRequest(Map<String, dynamic> resource) {
      final content = jsonEncode({
        '_type': 'export',
        '__export_format': 4,
        'resources': [
          {
            '_id': 'req_1',
            '_type': 'request',
            'name': 'Token',
            'method': 'POST',
            'url': 'https://api.apidash.dev/token',
            ...resource,
          },
        ],
      });
      return InsomniaIO().getHttpRequestModelList(content)!.single.$2;
    }

    test('preserves x-www-form-urlencoded params as an encoded body', () {
      final request = importRequest({
        'body': {
          'mimeType': 'application/x-www-form-urlencoded',
          'params': [
            {'name': 'grant_type', 'value': 'client_credentials'},
            {'name': 'client_id', 'value': 'abc'},
            {'name': 'scope', 'value': 'read write&admin'},
            {'name': 'tag', 'value': 'one'},
            {'name': 'tag', 'value': 'two'},
          ],
        },
      });

      expect(request.bodyContentType, ContentType.text);
      expect(
        request.body,
        'grant_type=client_credentials&client_id=abc'
        '&scope=read+write%26admin&tag=one&tag=two',
      );
      expect(request.formData, isNull);
      expect(
        request.enabledHeadersMap['Content-Type'],
        'application/x-www-form-urlencoded',
      );
    });

    test('keeps urlencoded body when mimeType has a charset and does not '
        'duplicate an existing Content-Type header', () {
      final request = importRequest({
        'headers': [
          {
            'name': 'Content-Type',
            'value': 'application/x-www-form-urlencoded',
          },
        ],
        'body': {
          'mimeType': 'application/x-www-form-urlencoded; charset=UTF-8',
          'params': [
            {'name': 'grant_type', 'value': 'client_credentials'},
          ],
        },
      });

      expect(request.body, 'grant_type=client_credentials');
      expect(
        request.headers!
            .where((h) => h.name.toLowerCase() == 'content-type')
            .length,
        1,
      );
    });

    test('falls back to body text for urlencoded bodies without params', () {
      final request = importRequest({
        'body': {
          'mimeType': 'application/x-www-form-urlencoded',
          'text': 'grant_type=client_credentials',
        },
      });

      expect(request.body, 'grant_type=client_credentials');
      expect(
        request.enabledHeadersMap['Content-Type'],
        'application/x-www-form-urlencoded',
      );
    });

    test('still imports multipart bodies as form data rows', () {
      final request = importRequest({
        'body': {
          'mimeType': 'multipart/form-data',
          'params': [
            {'name': 'text', 'value': 'API', 'type': 'text'},
          ],
        },
      });

      expect(request.bodyContentType, ContentType.formdata);
      expect(request.formData, const [
        FormDataModel(name: 'text', value: 'API', type: FormDataType.text),
      ]);
      expect(request.body, isNull);
    });

    test('does not send disabled urlencoded params', () {
      final request = importRequest({
        'body': {
          'mimeType': 'application/x-www-form-urlencoded',
          'params': [
            {'name': 'grant_type', 'value': 'client_credentials'},
            {'name': 'debug', 'value': '1', 'disabled': true},
          ],
        },
      });

      expect(request.body, 'grant_type=client_credentials');
    });

    test('does not import disabled multipart params', () {
      final request = importRequest({
        'body': {
          'mimeType': 'multipart/form-data',
          'params': [
            {'name': 'text', 'value': 'API', 'type': 'text'},
            {'name': 'debug', 'value': '1', 'type': 'text', 'disabled': true},
          ],
        },
      });

      expect(request.formData, const [
        FormDataModel(name: 'text', value: 'API', type: FormDataType.text),
      ]);
    });

    test('still imports JSON bodies as raw text', () {
      final request = importRequest({
        'body': {'mimeType': 'application/json', 'text': '{"text": "API"}'},
      });

      expect(request.bodyContentType, ContentType.json);
      expect(request.body, '{"text": "API"}');
      expect(request.formData, isNull);
    });
  });
}
