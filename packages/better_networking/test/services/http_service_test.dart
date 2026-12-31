import 'package:better_networking/better_networking.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  for (final type in [APIType.rest, APIType.graphql]) {
    test('$type sends repeated headers in row order', () async {
      final client = MockClient((request) async {
        expect(request.headers['x-test'], 'second, first');
        expect(request.headers['cookie'], 'a=1; b=2');
        return Response('', 200);
      });
      addTearDown(client.close);

      final response = await makeStreamedRequest(
        client: client,
        uri: Uri.parse('http://example.test'),
        apiType: type,
        requestModel: const HttpRequestModel(
          headers: [
            NameValueModel(name: 'X-Test', value: 'second'),
            NameValueModel(name: 'x-test', value: 'first'),
            NameValueModel(name: 'Cookie', value: 'a=1'),
            NameValueModel(name: 'cookie', value: 'b=2'),
          ],
        ),
      );
      await response.stream.drain<void>();
    });
  }

  test('REST multipart sends repeated headers in row order', () async {
    final client = MockClient((request) async {
      expect(request.headers['x-test'], 'first, second');
      return Response('', 200);
    });
    addTearDown(client.close);

    final response = await makeStreamedRequest(
      client: client,
      uri: Uri.parse('http://example.test'),
      apiType: APIType.rest,
      requestModel: const HttpRequestModel(
        method: HTTPVerb.post,
        bodyContentType: ContentType.formdata,
        headers: [
          NameValueModel(name: 'X-Test', value: 'first'),
          NameValueModel(name: 'x-test', value: 'second'),
        ],
        formData: [
          FormDataModel(name: 'field', value: 'value', type: FormDataType.text),
        ],
      ),
    );
    await response.stream.drain<void>();
  });

  test('rejects repeated single-value headers before sending', () async {
    final client = MockClient((_) async => fail('Unexpected request'));
    addTearDown(client.close);

    await expectLater(
      makeStreamedRequest(
        client: client,
        uri: Uri.parse('http://example.test'),
        apiType: APIType.rest,
        requestModel: const HttpRequestModel(
          headers: [
            NameValueModel(name: 'Content-Type', value: 'text/plain'),
            NameValueModel(name: 'content-type', value: 'application/json'),
          ],
        ),
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'streamHttpRequest rejects duplicate manual Authorization rows before handleAuth',
    () async {
      final stream = await streamHttpRequest(
        'dup-auth-test',
        APIType.rest,
        const HttpRequestModel(
          url: 'http://127.0.0.1:1',
          headers: [
            NameValueModel(name: 'Authorization', value: 'Bearer first'),
            NameValueModel(name: 'authorization', value: 'Bearer second'),
          ],
          isHeaderEnabledList: [true, true],
          authModel: AuthModel(
            type: APIAuthType.bearer,
            bearer: AuthBearerModel(token: 'auth-tab'),
          ),
        ),
      );
      final output = await stream.first;
      expect(output?.$2, isNull);
      expect(output?.$4, contains('Duplicate request header: authorization'));
    },
  );

  test(
    'sendHttpRequestV1 rejects duplicate single-value headers before sending',
    () async {
      final (resp, _, err) = await sendHttpRequestV1(
        'dup-ct-v1-test',
        APIType.rest,
        const HttpRequestModel(
          url: 'http://127.0.0.1:1',
          headers: [
            NameValueModel(name: 'Content-Type', value: 'text/plain'),
            NameValueModel(name: 'content-type', value: 'application/json'),
          ],
          isHeaderEnabledList: [true, true],
        ),
      );
      expect(resp, isNull);
      expect(err, contains('Duplicate request header: content-type'));
    },
  );
}
