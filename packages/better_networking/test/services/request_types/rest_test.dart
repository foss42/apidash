import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:better_networking/better_networking.dart';
import 'package:flutter/material.dart';
import 'package:test/test.dart';

void main() {
  group('sendHttpRequest: REST Specific Tests', () {
    test('GET (Regular)', () async {
      const model = HttpRequestModel(
        url: 'https://api.apidash.dev',
        method: HTTPVerb.get,
        headers: [
          NameValueModel(name: 'User-Agent', value: 'Dart/3.0 (dart:io)'),
          NameValueModel(name: 'Accept', value: 'application/json'),
        ],
      );
      final (resp, dur, err) = await sendHttpRequest(
        'get_test',
        APIType.rest,
        model,
      );
      final output = jsonDecode(resp?.body ?? '{}');
      expect(resp?.statusCode == 200, true, reason: 'Response must be 200');
      expect(jsonEncode(output), contains('doc'));
    });
  });

  group('streamHttpRequest: MULTIPART', () {
    test('MULTIPART (Regular)', () async {
      final tempDir = Directory.systemTemp.createTempSync();
      const fullName = 'temp_image.png';
      const token = 'xyz';
      final file = File('${tempDir.path}/$fullName');
      file.writeAsBytesSync(
        Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
      );
      final model = HttpRequestModel(
        method: HTTPVerb.post,
        url: 'https://api.apidash.dev/io/img',
        bodyContentType: ContentType.formdata,
        body: r"""{
"text": "I LOVE Flutter"
}""",
        formData: [
          const FormDataModel(
            name: "token",
            value: token,
            type: FormDataType.text,
          ),
          FormDataModel(
            name: "imfile",
            value: file.path,
            type: FormDataType.file,
          ),
        ],
      );
      final (resp, dur, err) = await sendHttpRequest(
        'mpreq',
        APIType.rest,
        model,
      );
      final output = jsonDecode(resp?.body ?? '{}');
      expect(resp?.statusCode == 200, true, reason: 'Response must be 200');
      expect(
        jsonEncode(output),
        contains(fullName),
        reason: 'Response must contain filename',
      );
      expect(
        jsonEncode(output),
        contains(token),
        reason: 'Response must contain token',
      );
    });
  });

  group('streamHttpRequest: REST Specific Tests', () {
    test('GET (Regular)', () async {
      const model = HttpRequestModel(
        url: 'https://api.apidash.dev',
        method: HTTPVerb.get,
        headers: [
          NameValueModel(name: 'User-Agent', value: 'Dart/3.0 (dart:io)'),
          NameValueModel(name: 'Accept', value: 'application/json'),
        ],
      );
      final stream = await streamHttpRequest('get_test', APIType.rest, model);
      final output = await stream.first;
      expect(
        output?.$2?.statusCode == 200,
        true,
        reason: 'Response must be 200',
      );
      expect(output?.$2?.body, contains('doc'));
    });

    test('POST (JSON Body)', () async {
      const model = HttpRequestModel(
        url: 'https://api.apidash.dev/case/lower',
        method: HTTPVerb.post,
        headers: [
          NameValueModel(name: 'Content-Type', value: 'application/json'),
        ],
        body: r"""{
"text": "I LOVE Flutter"
}""",
      );

      final stream = await streamHttpRequest('post_test', APIType.rest, model);
      final output = await stream.first;

      expect(output?.$2?.statusCode, equals(200), reason: 'Expected 200 Ok');
      final body = jsonDecode(output!.$2!.body);
      expect(body['data'], equals('i love flutter'));
    });

    test('Empty URL should be handled', () async {
      const model = HttpRequestModel(url: '', method: HTTPVerb.get);
      final stream = await streamHttpRequest(
        'empty_url_test',
        APIType.rest,
        model,
      );
      final output = await stream.first;
      expect(
        output?.$4,
        'URL is missing!',
        reason: 'Should show that URL is missing',
      );
    });

    test('Should Show Error for invalid URL', () async {
      const model = HttpRequestModel(url: '', method: HTTPVerb.get);
      final stream = await streamHttpRequest(
        'invalid_url_test',
        APIType.rest,
        model,
      );
      final output = await stream.first;

      expect(
        output?.$4,
        isNotNull,
        reason: 'Should return error for invalid URL',
      );
    });

    test('REST: Large response body', () async {
      const model = HttpRequestModel(
        url: 'https://api.github.com/repos/foss42/apidash',
        method: HTTPVerb.get,
      );

      final stream = await streamHttpRequest(
        'large_body_test',
        APIType.rest,
        model,
      );
      final output = await stream.first;

      final body = output!.$2?.body;
      expect(body, isNotNull);
      expect(
        body!.length,
        greaterThan(500),
        reason: 'Response should be large enough',
      );
    });

    test('REST: Cancellation', () async {
      const model = HttpRequestModel(
        url: 'https://api.apidash.dev/io/delay',
        method: HTTPVerb.get,
        params: [NameValueModel(name: 'wait', value: '5')],
        headers: [
          NameValueModel(name: 'User-Agent', value: 'Dart/3.0 (dart:io)'),
          NameValueModel(name: 'Accept', value: 'application/json'),
        ],
      );
      Future.delayed(const Duration(seconds: 2), () {
        debugPrint("Stream canceled");
        cancelHttpRequest('get_test_c');
      });
      debugPrint("Stream start");
      final stream = await streamHttpRequest('get_test_c', APIType.rest, model);
      debugPrint("Stream get output");
      final output = await stream.first;
      final errMsg = output?.$4;
      expect(errMsg, 'Request Cancelled');
    });
  });

  group('Testing http v1.6.0 breaking changes', () {
    test(
      'overrideContentType functionality not required for json due to http v1.6.0 breaking change',
      () async {
        final request = prepareHttpRequest(
          url: Uri.parse('https://www.example.com'),
          method: 'POST',
          body: 'Hello',
          headers: {'content-type': 'application/json'},
        );
        expect(request.headers['content-type'], 'application/json');
      },
    );

    test(
      '; charset=utf-8 is not appended due to http v1.6.0 breaking change',
      () async {
        final request = prepareHttpRequest(
          url: Uri.parse('https://www.example.com'),
          method: 'POST',
          body: 'Hello',
          headers: {'content-type': 'application/json'},
        );
        expect(request.headers['content-type'], 'application/json');
        expect(
          request.headers['content-type'],
          isNot('application/json; charset=utf-8'),
        );
      },
    );

    test(
      '; charset=utf-8 is appended for text due to http v1.6.0 breaking change',
      () async {
        final request = prepareHttpRequest(
          url: Uri.parse('https://www.example.com'),
          method: 'POST',
          body: 'Hello',
          headers: {'content-type': 'text/xml'},
        );
        expect(request.headers['content-type'], 'text/xml; charset=utf-8');
        expect(request.headers['content-type'], isNot('text/xml'));
      },
    );

    test(
      '; charset=utf-8 is appended by default due to http v1.6.0 breaking change',
      () async {
        final request = prepareHttpRequest(
          url: Uri.parse('https://www.example.com'),
          method: 'POST',
          body: 'Hello',
          headers: {'content-type': 'application/xml'},
        );
        expect(request.headers['content-type'], isNot('application/xml'));
        expect(
          request.headers['content-type'],
          'application/xml; charset=utf-8',
        );
      },
    );

    test('do not append ; charset=utf-8 for xml', () async {
      final request = prepareHttpRequest(
        url: Uri.parse('https://www.example.com'),
        method: 'POST',
        body: 'Hello',
        headers: {'content-type': 'application/xml'},
        overrideContentType: true,
      );
      expect(request.headers['content-type'], 'application/xml');
      expect(
        request.headers['content-type'],
        isNot('application/xml; charset=utf-8'),
      );
    });
  });

  group('streamHttpRequest: query parameter precedence (#2032)', () {
    test(
      'enabled Params rows override same URL query key while preserving URL-only and disabled keys',
      () async {
        Uri? receivedUri;
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((req) async {
          receivedUri = req.uri;
          req.response
            ..statusCode = 200
            ..write('ok')
            ..close();
        });

        final model = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'http://127.0.0.1:${server.port}/country/data?code=IND&lang=en',
          params: const [
            NameValueModel(name: 'code', value: 'US'),
            NameValueModel(name: 'lang', value: 'FR'),
          ],
          isParamEnabledList: const [true, false],
        );

        final (resp, _, err) = await sendHttpRequest(
          'param_override_test',
          APIType.rest,
          model,
        );

        expect(err, isNull);
        expect(resp?.statusCode, 200);
        expect(receivedUri?.queryParametersAll, {
          'code': ['US'],
          'lang': ['en'],
        });
      },
    );

    test(
      'repeated enabled Params rows replace repeated URL query values',
      () async {
        Uri? receivedUri;
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((req) async {
          receivedUri = req.uri;
          req.response
            ..statusCode = 200
            ..write('ok')
            ..close();
        });

        final model = HttpRequestModel(
          method: HTTPVerb.get,
          url: 'http://127.0.0.1:${server.port}/items?id=1&id=2',
          params: const [
            NameValueModel(name: 'id', value: '3'),
            NameValueModel(name: 'id', value: '4'),
          ],
          isParamEnabledList: const [true, true],
        );

        final (resp, _, err) = await sendHttpRequest(
          'param_repeated_override_test',
          APIType.rest,
          model,
        );

        expect(err, isNull);
        expect(resp?.statusCode, 200);
        expect(receivedUri?.queryParametersAll, {
          'id': ['3', '4'],
        });
      },
    );
  });
}
