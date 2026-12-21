import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:apidash/utils/har_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:apidash/models/models.dart';
import '../models/request_models.dart';

void main() {
  group("Testing HAR Utils", () {
    test(
      'Test requestModelToHARJsonRequest exportMode=true preserves duplicate headers',
      () {
        const requestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://example.com',
          headers: [
            NameValueModel(name: 'X-Custom', value: 'first'),
            NameValueModel(name: 'X-Custom', value: 'second'),
            NameValueModel(name: 'X-Custom', value: 'third'),
          ],
          isHeaderEnabledList: [true, false, true],
        );

        final result = requestModelToHARJsonRequest(
          requestModel,
          exportMode: true,
        );

        expect(result['headers'], [
          {
            'name': 'X-Custom',
            'value': 'first',
            'comment': '',
            'disabled': false,
          },
          {
            'name': 'X-Custom',
            'value': 'second',
            'comment': '',
            'disabled': true,
          },
          {
            'name': 'X-Custom',
            'value': 'third',
            'comment': '',
            'disabled': false,
          },
        ]);
      },
    );

    test(
      'Test requestModelToHARJsonRequest exportMode=true preserves duplicate query parameters',
      () {
        const requestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://example.com',
          params: [
            NameValueModel(name: 'tag', value: 'flutter'),
            NameValueModel(name: 'tag', value: 'dart'),
            NameValueModel(name: 'tag', value: 'testing'),
          ],
          isParamEnabledList: [true, false, true],
        );

        final result = requestModelToHARJsonRequest(
          requestModel,
          exportMode: true,
        );

        expect(result['queryString'], [
          {'name': 'tag', 'value': 'flutter', 'comment': '', 'disabled': false},
          {'name': 'tag', 'value': 'dart', 'comment': '', 'disabled': true},
          {'name': 'tag', 'value': 'testing', 'comment': '', 'disabled': false},
        ]);
      },
    );

    test('exportMode=true preserves interleaved query parameter row order', () {
      const requestModel = HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://example.com',
        params: [
          NameValueModel(name: 'k', value: 'one'),
          NameValueModel(name: 'b', value: 'two'),
          NameValueModel(name: 'k', value: 'three'),
        ],
        isParamEnabledList: [true, false, true],
      );

      final result = requestModelToHARJsonRequest(
        requestModel,
        exportMode: true,
      );

      expect(
        result['queryString']
            .map((row) => [row['name'], row['value'], row['disabled']])
            .toList(),
        [
          ['k', 'one', false],
          ['b', 'two', true],
          ['k', 'three', false],
        ],
      );
    });

    test(
      'exportMode=true avoids duplicating URL query parameters in params',
      () {
        const requestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://example.com?k=one&b=two&k=three',
          params: [
            NameValueModel(name: 'k', value: 'one'),
            NameValueModel(name: 'b', value: 'two'),
            NameValueModel(name: 'k', value: 'three'),
          ],
          isParamEnabledList: [true, false, true],
        );

        final result = requestModelToHARJsonRequest(
          requestModel,
          exportMode: true,
        );

        expect(result['queryString'].length, 3);
        expect(result['queryString'].map((row) => row['name']).toList(), [
          'k',
          'b',
          'k',
        ]);
      },
    );

    test('exportMode=true preserves URL-only query parameters once', () {
      const requestModel = HttpRequestModel(
        method: HTTPVerb.get,
        url: 'https://example.com?k=one&b=two&k=three',
      );

      final result = requestModelToHARJsonRequest(
        requestModel,
        exportMode: true,
      );

      expect(
        result['queryString']
            .map((row) => [row['name'], row['value'], row['disabled']])
            .toList(),
        [
          ['k', 'one', false],
          ['b', 'two', false],
          ['k', 'three', false],
        ],
      );
    });

    test(
      'HAR export and import round trip preserves duplicate and disabled rows',
      () {
        const requestModel = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'https://example.com',
          headers: [
            NameValueModel(name: 'X-Test', value: 'one'),
            NameValueModel(name: 'X-Test', value: 'two'),
          ],
          params: [
            NameValueModel(name: 'k', value: 'one'),
            NameValueModel(name: 'b', value: 'two'),
            NameValueModel(name: 'k', value: 'three'),
          ],
          isHeaderEnabledList: [true, false],
          isParamEnabledList: [false, true, false],
        );

        final exported = requestModelToHARJsonRequest(
          requestModel,
          exportMode: true,
        );
        final content = jsonEncode({
          'log': {
            'entries': [
              {'request': exported},
            ],
          },
        });
        final imported = HarParserIO()
            .getHttpRequestModelList(content)!
            .single
            .$2;

        expect(imported.headers, requestModel.headers);
        expect(imported.params, requestModel.params);
        expect(imported.isHeaderEnabledList, [true, false]);
        expect(imported.isParamEnabledList, [false, true, false]);
      },
    );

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
                  {
                    'name': 'raw',
                    'value': 'true',
                    'comment': '',
                    'disabled': false,
                  },
                ],
                'headers': [
                  {
                    'name': 'User-Agent',
                    'value': 'Test Agent',
                    'comment': '',
                    'disabled': false,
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
                    'https://api.apidash.dev/humanize/social?num=8700000&digits=3&system=SS&add_space=true',
                'httpVersion': 'HTTP/1.1',
                'queryString': [
                  {
                    'name': 'num',
                    'value': '8700000',
                    'comment': '',
                    'disabled': false,
                  },
                  {
                    'name': 'digits',
                    'value': '3',
                    'comment': '',
                    'disabled': false,
                  },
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
                  {
                    'name': 'User-Agent',
                    'value': 'Test Agent',
                    'comment': '',
                    'disabled': false,
                  },
                  {
                    'name': 'Content-Type',
                    'value': 'application/json',
                    'comment': '',
                    'disabled': true,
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
                    'disabled': false,
                  },
                  {
                    'name': 'User-Agent',
                    'value': 'Test Agent',
                    'comment': '',
                    'disabled': false,
                  },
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
          {'name': 'raw', 'value': 'true', 'comment': '', 'disabled': false},
        ],
        'headers': [
          {
            'name': 'User-Agent',
            'value': 'Test Agent',
            'comment': '',
            'disabled': false,
          },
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
          {
            'name': 'Content-Type',
            'value': 'application/json',
            'comment': '',
            'disabled': false,
          },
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
