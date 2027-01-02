import 'package:flutter_test/flutter_test.dart';
import 'package:apidash/utils/har_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:apidash/models/models.dart';
import '../models/request_models.dart';

void main() {
  group("Testing HAR Utils", () {
    test('Test collectionToHAR', () async {
      Map<String, dynamic> expectedResult = {
        'log': {
          'creator': {
            'comment':
                'For support, check out API Dash repo - https://github.com/foss42/apidash',
            'version': '1.0',
            'name': 'API Dash',
          },
          'entries': [
            {
              'startedDateTime': 'ABC',
              'comment': 'id:get6',
              'serverIPAddress': '',
              'time': 0,
              'timings': {
                'connect': -1,
                'comment': '',
                'blocked': -1,
                'dns': -1,
                'receive': 0,
                'send': 0,
                'wait': 0,
                'ssl': -1,
              },
              'response': {
                'status': 200,
                'statusText': 'OK',
                'httpVersion': 'HTTP/1.1',
                'cookies': [],
                'headers': [],
                'content': {
                  'size': 0,
                  'mimeType': '',
                  'comment': '',
                  'text': '',
                },
                'redirectURL': '',
                'headersSize': 0,
                'bodySize': 0,
                'comment': '',
              },
              'request': {
                'method': 'GET',
                'url': 'https://api.github.com/repos/foss42/apidash?raw=true',
                'httpVersion': 'HTTP/1.1',
                'queryString': [
                  {'name': 'raw', 'value': 'true', 'comment': ''},
                ],
                'headers': [
                  {'name': 'User-Agent', 'value': 'Test Agent', 'comment': ''},
                ],
                'comment': '',
                'cookies': [],
                'headersSize': -1,
                'bodySize': 0,
              },
              'cache': {},
            },
            {
              'startedDateTime': 'ABC',
              'comment': 'id:get11',
              'serverIPAddress': '',
              'time': 0,
              'timings': {
                'connect': -1,
                'comment': '',
                'blocked': -1,
                'dns': -1,
                'receive': 0,
                'send': 0,
                'wait': 0,
                'ssl': -1,
              },
              'response': {
                'status': 200,
                'statusText': 'OK',
                'httpVersion': 'HTTP/1.1',
                'cookies': [],
                'headers': [],
                'content': {
                  'size': 0,
                  'mimeType': '',
                  'comment': '',
                  'text': '',
                },
                'redirectURL': '',
                'headersSize': 0,
                'bodySize': 0,
                'comment': '',
              },
              'request': {
                'method': 'GET',
                'url':
                    'https://api.apidash.dev/humanize/social?num=8700000&digits=3',
                'httpVersion': 'HTTP/1.1',
                'queryString': [
                  {'name': 'num', 'value': '8700000', 'comment': ''},
                  {'name': 'digits', 'value': '3', 'comment': ''},
                  {
                    'name': 'system',
                    'value': 'SS',
                    'comment': '',
                    'disabled': true,
                  },
                  {
                    'name': 'add_space',
                    'value': 'true',
                    'comment': '',
                    'disabled': true,
                  },
                ],
                'headers': [
                  {'name': 'User-Agent', 'value': 'Test Agent', 'comment': ''},
                  {
                    'name': 'Content-Type',
                    'value': 'application/json',
                    'disabled': true,
                    'comment': '',
                  },
                ],
                'comment': '',
                'cookies': [],
                'headersSize': -1,
                'bodySize': 0,
              },
              'cache': {},
            },
            {
              'startedDateTime': 'ABC',
              'comment': 'id:post3',
              'serverIPAddress': '',
              'time': 0,
              'timings': {
                'connect': -1,
                'comment': '',
                'blocked': -1,
                'dns': -1,
                'receive': 0,
                'send': 0,
                'wait': 0,
                'ssl': -1,
              },
              'response': {
                'status': 200,
                'statusText': 'OK',
                'httpVersion': 'HTTP/1.1',
                'cookies': [],
                'headers': [],
                'content': {
                  'size': 0,
                  'mimeType': '',
                  'comment': '',
                  'text': '',
                },
                'redirectURL': '',
                'headersSize': 0,
                'bodySize': 0,
                'comment': '',
              },
              'request': {
                'method': 'POST',
                'url': 'https://api.apidash.dev/case/lower',
                'httpVersion': 'HTTP/1.1',
                'queryString': [],
                'headers': [
                  {
                    'name': 'Content-Type',
                    'value': 'application/json',
                    'comment': '',
                  },
                  {'name': 'User-Agent', 'value': 'Test Agent', 'comment': ''},
                ],
                'postData': {
                  'mimeType': 'application/json',
                  'text':
                      '{\n'
                      '"text": "I LOVE Flutter"\n'
                      '}',
                  'comment': '',
                },
                'comment': '',
                'cookies': [],
                'headersSize': -1,
                'bodySize': 28,
              },
              'cache': {},
            },
          ],
          'comment': '',
          'browser': {'version': '1.0', 'comment': '', 'name': 'API Dash'},
          'version': '1.2',
        },
      };
      PackageInfo.setMockInitialValues(
        appName: "apidash",
        packageName: "dev.apidash.apidash",
        version: "1.0",
        buildNumber: "3",
        buildSignature: "XYZ",
      );
      var result = await collectionToHAR([
        requestModelGet6,
        requestModelGet11,
        requestModelPost3,
      ]);
      result['log']['entries'][0]['startedDateTime'] = 'ABC';
      result['log']['entries'][1]['startedDateTime'] = 'ABC';
      result['log']['entries'][2]['startedDateTime'] = 'ABC';
      expect(result, expectedResult);
    });

    test(
      'collection URL excludes disabled values but keeps same-name URL values',
      () {
        final entry = entryToHAR(
          const RequestModel(
            id: 'same-key',
            httpRequestModel: HttpRequestModel(
              url: 'https://example.com/?api_key=original',
              params: [
                NameValueModel(name: 'api_key', value: 'disabled'),
                NameValueModel(name: 'api_key', value: 'enabled'),
              ],
              isParamEnabledList: [false, true],
            ),
          ),
        );
        final request = entry['request'];
        expect(
          request['url'],
          'https://example.com/?api_key=original&api_key=enabled',
        );
        expect(request['queryString'], [
          {'name': 'api_key', 'value': 'original', 'comment': ''},
          {
            'name': 'api_key',
            'value': 'disabled',
            'comment': '',
            'disabled': true,
          },
          {'name': 'api_key', 'value': 'enabled', 'comment': ''},
        ]);
      },
    );

    test('Test requestModelToHARJsonRequest', () {
      Map<String, dynamic> expectedResult = {
        'method': 'GET',
        'url': 'https://api.github.com/repos/foss42/apidash?raw=true',
        'httpVersion': 'HTTP/1.1',
        'queryString': [
          {'name': 'raw', 'value': 'true'},
        ],
        'headers': [
          {'name': 'User-Agent', 'value': 'Test Agent'},
        ],
      };
      expect(
        requestModelToHARJsonRequest(requestModelGet6.httpRequestModel),
        expectedResult,
      );
    });

    test('Test requestModelToHARJsonRequest exportMode=true', () {
      Map<String, dynamic> expectedResult = {
        'method': 'GET',
        'url': 'https://api.github.com/repos/foss42/apidash?raw=true',
        'httpVersion': 'HTTP/1.1',
        'queryString': [
          {'name': 'raw', 'value': 'true', 'comment': ''},
        ],
        'headers': [
          {'name': 'User-Agent', 'value': 'Test Agent', 'comment': ''},
        ],
        'comment': '',
        'cookies': [],
        'headersSize': -1,
        'bodySize': 0,
      };
      expect(
        requestModelToHARJsonRequest(
          requestModelGet6.httpRequestModel,
          exportMode: true,
        ),
        expectedResult,
      );
    });

    test('Test requestModelToHARJsonRequest with form data null boundary', () {
      final req = const HttpRequestModel(
        method: HTTPVerb.post,
        url: "https://api.foss42.com/submit",
        bodyContentType: ContentType.formdata,
        formData: [
          FormDataModel(
            name: "field1",
            value: "value1",
            type: FormDataType.text,
          ),
        ],
      );
      final result = requestModelToHARJsonRequest(req);

      expect(result['method'], 'POST');
      expect(result['url'], 'https://api.foss42.com/submit');
      expect(
        result['postData']['mimeType'],
        startsWith('multipart/form-data; boundary='),
      );
      expect(result['postData']['params'].length, 1);
      expect(result['postData']['params'][0]['name'], 'field1');
      expect(result['postData']['params'][0]['value'], 'value1');
    });

    test('Test requestModelToHARJsonRequest exportMode=true', () {
      Map<String, dynamic> expectedResult = {
        'method': 'POST',
        'url': 'https://api.apidash.dev/case/lower',
        'httpVersion': 'HTTP/1.1',
        'queryString': [],
        'headers': [
          {'name': 'Content-Type', 'value': 'application/json', 'comment': ''},
        ],
        'postData': {
          'mimeType': 'application/json',
          'text':
              '{\n'
              '"text": "I LOVE Flutter",\n'
              '"flag": null,\n'
              '"male": true,\n'
              '"female": false,\n'
              '"no": 1.2,\n'
              '"arr": ["null", "true", "false", null]\n'
              '}',
          'comment': '',
        },
        'comment': '',
        'cookies': [],
        'headersSize': -1,
        'bodySize': 124,
      };
      expect(
        requestModelToHARJsonRequest(
          requestModelPost2.httpRequestModel,
          exportMode: true,
        ),
        expectedResult,
      );
    });

    test('Test requestModelToHARJsonRequest useEnabled=false', () {
      Map<String, dynamic> expectedResult = {
        'method': 'GET',
        'url':
            'https://api.apidash.dev/humanize/social?num=8700000&digits=3&system=SS&add_space=true',
        'httpVersion': 'HTTP/1.1',
        'queryString': [
          {'name': 'num', 'value': '8700000'},
          {'name': 'digits', 'value': '3'},
          {'name': 'system', 'value': 'SS'},
          {'name': 'add_space', 'value': 'true'},
        ],
        'headers': [
          {'name': 'User-Agent', 'value': 'Test Agent'},
          {'name': 'Content-Type', 'value': 'application/json'},
        ],
      };
      expect(
        requestModelToHARJsonRequest(requestModelGet11.httpRequestModel),
        expectedResult,
      );
    });

    test('Test requestModelToHARJsonRequest useEnabled=true', () {
      Map<String, dynamic> expectedResult = {
        'method': 'GET',
        'url': 'https://api.apidash.dev/humanize/social?num=8700000&digits=3',
        'httpVersion': 'HTTP/1.1',
        'queryString': [
          {'name': 'num', 'value': '8700000'},
          {'name': 'digits', 'value': '3'},
        ],
        'headers': [
          {'name': 'User-Agent', 'value': 'Test Agent'},
        ],
      };
      expect(
        requestModelToHARJsonRequest(
          requestModelGet11.httpRequestModel,
          useEnabled: true,
        ),
        expectedResult,
      );
    });
    test('Test entryToHAR with null httpRequestModel', () {
      final requestModel = RequestModel(
        id: '1',
        name: 'Test',
        apiType: APIType.rest,
      );
      final result = entryToHAR(requestModel);
      expect(result['request'], {});
    });

    test('Test requestModelToHARJsonRequest with URL ending in ?', () {
      final requestModel = HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://example.com?',
      );
      final result = requestModelToHARJsonRequest(requestModel);
      expect(result['url'], 'https://example.com');
    });

    test('Test requestModelToHARJsonRequest with form data and exportMode', () {
      final requestModel = HttpRequestModel(
        method: HTTPVerb.post,
        url: 'https://example.com',
        bodyContentType: ContentType.formdata,
        formData: [
          FormDataModel(name: 'field', value: 'value', type: FormDataType.text),
          FormDataModel(
            name: 'file',
            value: '/tmp/file.txt',
            type: FormDataType.file,
          ),
        ],
      );
      final result = requestModelToHARJsonRequest(
        requestModel,
        exportMode: true,
        boundary: 'test-boundary',
      );
      expect(result['postData']['comment'], '');
      expect(
        result['postData']['mimeType'],
        'multipart/form-data; boundary=test-boundary',
      );
      expect(result['postData']['params'][0]['comment'], '');
      expect(result['postData']['params'][1]['fileName'], 'file.txt');
    });
  });
}
