import 'package:better_networking/better_networking.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  for (final type in [APIType.rest, APIType.graphql]) {
    test('$type sends repeated headers in order', () async {
      final client = MockClient((request) async {
        expect(request.headers['x-test'], 'second, first');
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
          ],
        ),
      );
      await response.stream.drain<void>();
    });
  }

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
}
