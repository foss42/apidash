import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:better_networking/better_networking.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('prepareMultipartRequest', () {
    test(
      'puts unique text fields in fields without extra file parts',
      () async {
        final request = await prepareMultipartRequest(
          url: Uri.parse('https://example.com/upload'),
          method: 'POST',
          headers: {'x-custom': 'value'},
          formDataList: const [
            FormDataModel(name: 'alpha', value: '1', type: FormDataType.text),
            FormDataModel(name: 'beta', value: '2', type: FormDataType.text),
          ],
        );

        expect(request.method, 'POST');
        expect(request.url.toString(), 'https://example.com/upload');
        expect(request.headers['x-custom'], 'value');
        expect(request.fields, {'alpha': '1', 'beta': '2'});
        expect(request.files, isEmpty);
      },
    );

    test(
      'preserves repeated text field names using filename-less MultipartFile parts',
      () async {
        final request = await prepareMultipartRequest(
          url: Uri.parse('https://example.com/upload'),
          method: 'POST',
          headers: const {},
          formDataList: const [
            FormDataModel(name: 'tags', value: 'a', type: FormDataType.text),
            FormDataModel(name: 'other', value: 'x', type: FormDataType.text),
            FormDataModel(name: 'tags', value: 'b', type: FormDataType.text),
            FormDataModel(name: 'tags', value: 'c', type: FormDataType.text),
          ],
        );

        expect(request.fields, {'tags': 'a', 'other': 'x'});
        expect(request.files, hasLength(2));
        expect(request.files[0].field, 'tags');
        expect(request.files[0].filename, isNull);
        expect(request.files[1].field, 'tags');
        expect(request.files[1].filename, isNull);

        final body = await request.finalize().bytesToString();
        expect(
          RegExp(r'name="tags"').allMatches(body).length,
          3,
          reason: 'All three repeated "tags" parts must be serialized',
        );
        expect(body, isNot(contains('filename=')));
        final indexA = body.indexOf('\r\n\r\na\r\n');
        final indexB = body.indexOf('\r\n\r\nb\r\n');
        final indexC = body.indexOf('\r\n\r\nc\r\n');
        expect(indexA, isNonNegative);
        expect(indexB, greaterThan(indexA));
        expect(indexC, greaterThan(indexB));
      },
    );

    test('preserves repeated text fields alongside file rows', () async {
      final tempDir = Directory.systemTemp.createTempSync('apidash_mp_test_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final file = File('${tempDir.path}/sample.txt')
        ..writeAsBytesSync(Uint8List.fromList(utf8.encode('file-contents')));

      final request = await prepareMultipartRequest(
        url: Uri.parse('https://example.com/upload'),
        method: 'POST',
        headers: const {},
        formDataList: [
          const FormDataModel(
            name: 'tags',
            value: 'first',
            type: FormDataType.text,
          ),
          FormDataModel(
            name: 'attachment',
            value: file.path,
            type: FormDataType.file,
          ),
          const FormDataModel(
            name: 'tags',
            value: 'second',
            type: FormDataType.text,
          ),
        ],
      );

      expect(request.fields, {'tags': 'first'});
      expect(request.files, hasLength(2));
      expect(request.files[0].field, 'attachment');
      expect(request.files[0].filename, 'sample.txt');
      expect(request.files[1].field, 'tags');
      expect(request.files[1].filename, isNull);

      final body = await request.finalize().bytesToString();
      expect(RegExp(r'name="tags"').allMatches(body).length, 2);
      expect(body, contains('name="attachment"; filename="sample.txt"'));
      expect(body, contains('file-contents'));
    });
  });

  group('makeStreamedRequest multipart repeated text fields', () {
    test('serializes all repeated text fields through MockClient', () async {
      http.BaseRequest? capturedRequest;
      String? capturedBody;

      final mockClient = MockClient.streaming((request, bodyStream) async {
        capturedRequest = request;
        capturedBody = await bodyStream.bytesToString();
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"ok":true}')),
          200,
          request: request,
        );
      });

      const model = HttpRequestModel(
        url: 'https://example.com/post',
        method: HTTPVerb.post,
        bodyContentType: ContentType.formdata,
        formData: [
          FormDataModel(name: 'tags', value: 'a', type: FormDataType.text),
          FormDataModel(name: 'tags', value: 'b', type: FormDataType.text),
        ],
      );

      final response = await makeStreamedRequest(
        client: mockClient,
        uri: Uri.parse(model.url),
        requestModel: model,
        apiType: APIType.rest,
      );

      expect(response.statusCode, 200);
      expect(capturedRequest, isA<http.MultipartRequest>());
      final mp = capturedRequest! as http.MultipartRequest;
      expect(mp.fields, {'tags': 'a'});
      expect(mp.files, hasLength(1));
      expect(mp.files.first.field, 'tags');
      expect(mp.files.first.filename, isNull);
      expect(capturedBody, contains('name="tags"\r\n\r\na\r\n'));
      expect(capturedBody, contains('name="tags"\r\n\r\nb\r\n'));
    });
  });

  group('sendHttpRequest & sendHttpRequestV1 multipart loopback', () {
    late HttpServer server;
    late String serverUrl;
    late List<String> receivedBodies;

    setUpAll(() async {
      receivedBodies = [];
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      serverUrl = 'http://${server.address.host}:${server.port}';
      server.listen((HttpRequest request) async {
        final body = await utf8.decoder.bind(request).join();
        receivedBodies.add(body);
        request.response.statusCode = HttpStatus.ok;
        request.response.headers.set('Content-Type', 'application/json');
        request.response.write('{"received":true}');
        await request.response.close();
      });
    });

    setUp(() {
      receivedBodies.clear();
    });

    tearDownAll(() async {
      await server.close(force: true);
    });

    test(
      'both sendHttpRequest and sendHttpRequestV1 send repeated text fields',
      () async {
        final model = HttpRequestModel(
          url: '$serverUrl/post',
          method: HTTPVerb.post,
          bodyContentType: ContentType.formdata,
          formData: const [
            FormDataModel(name: 'tags', value: 'a', type: FormDataType.text),
            FormDataModel(name: 'tags', value: 'b', type: FormDataType.text),
            FormDataModel(name: 'tags', value: 'c', type: FormDataType.text),
          ],
        );

        final (respStreamed, _, errStreamed) = await sendHttpRequest(
          'mp_streamed_dup_test',
          APIType.rest,
          model,
        );
        expect(errStreamed, isNull);
        expect(respStreamed?.statusCode, 200);

        final (respV1, _, errV1) = await sendHttpRequestV1(
          'mp_v1_dup_test',
          APIType.rest,
          model,
        );
        expect(errV1, isNull);
        expect(respV1?.statusCode, 200);

        expect(receivedBodies, hasLength(2));
        for (final body in receivedBodies) {
          expect(RegExp(r'name="tags"').allMatches(body).length, 3);
          expect(body, contains('\r\n\r\na\r\n'));
          expect(body, contains('\r\n\r\nb\r\n'));
          expect(body, contains('\r\n\r\nc\r\n'));
        }
      },
    );
  });
}
