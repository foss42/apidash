import 'package:curl_parser/utils/string.dart';
import 'package:test/test.dart';

const defaultTimeout = Timeout(Duration(seconds: 3));

void main() {
  test('parse cURL with single quotes', () async {
    expect(
      splitAsCommandLineArgs(
        r"""--url 'https://api.github.com/repos/foss42/apidash?raw=true' \
  --header 'User-Agent: Test Agent'""",
      ),
      [
        "--url",
        "https://api.github.com/repos/foss42/apidash?raw=true",
        "--header",
        "User-Agent: Test Agent",
      ],
    );
  }, timeout: defaultTimeout);

  test('parse cURL with double quotes', () async {
    expect(
      splitAsCommandLineArgs(
        r'''--url "https://api.github.com/repos/foss42/apidash?raw=true" \
  --header "User-Agent: Test Agent"''',
      ),
      [
        "--url",
        "https://api.github.com/repos/foss42/apidash?raw=true",
        "--header",
        "User-Agent: Test Agent",
      ],
    );
  }, timeout: defaultTimeout);

  test('parse cURL DevTools', () async {
    expect(
      splitAsCommandLineArgs(
        r"""--request GET 'https://dummyimage.com/150/92c952' \
--header 'user-agent: Dart/3.8 (dart:io)' \
--header 'accept-encoding: gzip' \
--header 'content-length: 0' \
--header 'host: dummyimage.com'""",
      ),
      [
        '--request',
        'GET',
        'https://dummyimage.com/150/92c952',
        '--header',
        'user-agent: Dart/3.8 (dart:io)',
        '--header',
        'accept-encoding: gzip',
        '--header',
        'content-length: 0',
        '--header',
        'host: dummyimage.com',
      ],
    );
  }, timeout: defaultTimeout);

  test('parse cURL with body', () async {
    expect(
      splitAsCommandLineArgs(r"""--request POST \
  --url 'https://api.apidash.dev/case/lower' \
  --header 'Content-Type: application/json' \
  --data '{
"text": "I LOVE Flutter",
"flag": null,
"male": true,
"female": false,
"no": 1.2,
"arr": ["null", "true", "false", null]
}'"""),
      [
        "--request",
        "POST",
        "--url",
        "https://api.apidash.dev/case/lower",
        "--header",
        "Content-Type: application/json",
        "--data",
        r'''{
"text": "I LOVE Flutter",
"flag": null,
"male": true,
"female": false,
"no": 1.2,
"arr": ["null", "true", "false", null]
}''',
      ],
    );
  }, timeout: defaultTimeout);

  test('split handles CRLF and backslash-newline', () async {
    final args = splitAsCommandLineArgs(
      "--request GET \\\r\n  --url 'https://api.apidash.dev/echo' \\\n+  \n  --header 'A: 1' ",
    );
    expect(args, [
      '--request',
      'GET',
      '--url',
      'https://api.apidash.dev/echo',
      '--header',
      'A: 1',
    ]);
  }, timeout: defaultTimeout);

  test('preserves plus signs inside quoted body and header', () async {
    final args = splitAsCommandLineArgs(r"""--request POST \
  --url 'https://api.apidash.dev/echo' \
  --header "X-Expression: 1 + 2" \
  --data '{"expression": "1 + 2"}'""");
    expect(args, [
      '--request',
      'POST',
      '--url',
      'https://api.apidash.dev/echo',
      '--header',
      'X-Expression: 1 + 2',
      '--data',
      '{"expression": "1 + 2"}',
    ]);
  }, timeout: defaultTimeout);

  test(
    'preserves plus followed by newline inside quoted body',
    () async {
      final args = splitAsCommandLineArgs("""
--data '{
  "expression": "1 +
  2"
}'""");
      expect(args, ['--data', '{\n  "expression": "1 +\n  2"\n}']);
    },
    timeout: defaultTimeout,
  );

  test('preserves a quoted standalone plus as data', () async {
    final args = splitAsCommandLineArgs("--data '+' --header 'A: 1'");
    expect(args, ['--data', '+', '--header', 'A: 1']);
  }, timeout: defaultTimeout);

  test('preserves plus before a quoted segment', () async {
    final args = splitAsCommandLineArgs("--data + 'body'");
    expect(args, ['--data', '+', 'body']);
  }, timeout: defaultTimeout);

  test(
    'removes stray plus followed by whitespace and a newline',
    () {
      final args = splitAsCommandLineArgs(
        "--request GET +\f\n --url 'https://example.test'",
      );
      expect(args, ['--request', 'GET', '--url', 'https://example.test']);
    },
    timeout: defaultTimeout,
  );

  test(
    'leaves a plus on the next line after removing a stray plus',
    () {
      final args = splitAsCommandLineArgs('--data body +\n+');
      expect(args, ['--data', 'body', '+']);
    },
    timeout: defaultTimeout,
  );

  test('removes stray plus at the end of the command', () async {
    final args = splitAsCommandLineArgs('--data body +');
    expect(args, ['--data', 'body']);
  }, timeout: defaultTimeout);

  test(
    'removes stray plus tokens at end of lines outside quotes',
    () async {
      final args = splitAsCommandLineArgs(
        "--request GET +\n  --url 'https://api.apidash.dev/echo' +\n  --header 'A: 1'",
      );
      expect(args, [
        '--request',
        'GET',
        '--url',
        'https://api.apidash.dev/echo',
        '--header',
        'A: 1',
      ]);
    },
    timeout: defaultTimeout,
  );
}
