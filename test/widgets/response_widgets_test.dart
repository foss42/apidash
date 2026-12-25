import 'dart:typed_data';

import 'package:apidash/widgets/response_body.dart';
import 'package:apidash/widgets/response_body_success.dart';
import 'package:apidash/widgets/response_headers.dart';
import 'package:apidash/widgets/response_pane_header.dart';
import 'package:apidash/widgets/response_tab_view.dart';
import 'package:apidash/widgets/sse_display.dart';
import 'package:apidash/widgets/widget_not_sent.dart';
import 'package:apidash/widgets/widget_sending.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lottie/lottie.dart';
import 'package:apidash/utils/utils.dart';
import 'package:apidash/consts.dart';
import '../models/http_response_models.dart';
import '../test_consts.dart';
import '../models/request_models.dart';

void main() {
  testWidgets('Testing Sending Widget Without Timer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Send',
        theme: kThemeDataDark,
        home: const Scaffold(body: SendingWidget(startSendingTime: null)),
      ),
    );

    expect(find.byType(Lottie), findsOneWidget);
  });

  testWidgets('Testing Sending Widget With Timer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Send',
        theme: kThemeDataDark,
        home: Scaffold(body: SendingWidget(startSendingTime: DateTime.now())),
      ),
    );
    expect(find.text('Time elapsed: 0 ms'), findsOneWidget);
    expect(find.byType(Lottie), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Time elapsed: 1.00 s'), findsOneWidget);
  });

  testWidgets('Testing Not Sent Widget', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        title: 'Not Sent',
        home: Scaffold(body: NotSentWidget()),
      ),
    );

    expect(find.byIcon(Icons.north_east_rounded), findsOneWidget);
    expect(find.text('Not Sent'), findsOneWidget);
  });

  testWidgets('Testing Response Pane Header', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Pane Header',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: ResponsePaneHeader(
            responseStatus: 200,
            message: 'Hi',
            time: Duration(microseconds: 23),
          ),
        ),
      ),
    );

    expect(find.textContaining("200", findRichText: true), findsOneWidget);
    expect(find.textContaining("Hi", findRichText: true), findsOneWidget);
    expect(
      find.text(humanizeDuration(const Duration(microseconds: 23))),
      findsOneWidget,
    );
  });

  testWidgets('Testing Response Pane Header shows body size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Pane Header',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponsePaneHeader(
            responseStatus: 200,
            message: 'OK',
            time: const Duration(milliseconds: 124),
            bodyBytes: Uint8List(2355),
          ),
        ),
      ),
    );

    expect(find.text('2.3 KB'), findsOneWidget);
    expect(
      find.text(humanizeDuration(const Duration(milliseconds: 124))),
      findsOneWidget,
    );
  });

  testWidgets('Testing Response Pane Header shows 0 B for empty body',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Pane Header',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponsePaneHeader(
            responseStatus: 204,
            message: 'No Content',
            time: const Duration(milliseconds: 10),
            bodyBytes: Uint8List(0),
          ),
        ),
      ),
    );

    expect(find.text('0 B'), findsOneWidget);
  });

  testWidgets('Testing Response Pane Header hides body size when bytes missing',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Pane Header',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: ResponsePaneHeader(
            responseStatus: 200,
            message: 'Hi',
            time: Duration(microseconds: 23),
          ),
        ),
      ),
    );

    expect(find.textContaining(' B'), findsNothing);
    expect(find.textContaining('KB'), findsNothing);
    expect(find.textContaining('MB'), findsNothing);
  });

  testWidgets('Testing Response Pane Header body size on narrow screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Pane Header',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponsePaneHeader(
            responseStatus: 200,
            message: 'OK',
            time: const Duration(milliseconds: 124),
            bodyBytes: Uint8List(3 * 1024 * 1024),
            onClearResponse: () {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('3.0 MB'), findsOneWidget);
  });

  testWidgets('Testing Response Tab View', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Tab View',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: ResponseTabView(
            selectedId: '1',
            children: [Text('first'), Text('second')],
          ),
        ),
      ),
    );

    expect(find.text('Response Body'), findsOneWidget);
    expect(find.text('Headers'), findsOneWidget);

    await tester.tap(find.text('Headers'));
    await tester.pumpAndSettle();

    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
    await tester.tap(find.text('Response Body'));
    await tester.pumpAndSettle();

    expect(find.text('first'), findsOneWidget);
    expect(find.text('second'), findsNothing);
  });

  testWidgets('Testing ResponseHeadersHeader', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Headers Header',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: ResponseHeadersHeader(
            map: {'text': 'a', 'value': '1'},
            name: 'xyz',
          ),
        ),
      ),
    );

    expect(find.text('xyz (2 items)'), findsOneWidget);

    final icon = find.byIcon(Icons.content_copy);
    expect(icon, findsOneWidget);

    Finder button;
    if (tester.any(
      find.ancestor(
        of: icon,
        matching: find.byWidgetPredicate((widget) => widget is TextButton),
      ),
    )) {
      expect(find.text(kLabelCopy), findsOneWidget);
      button = find.ancestor(
        of: icon,
        matching: find.byWidgetPredicate((widget) => widget is TextButton),
      );
    } else if (tester.any(
      find.ancestor(of: icon, matching: find.byType(IconButton)),
    )) {
      button = find.byType(IconButton);
    } else {
      fail('No TextButton or IconButton found');
    }

    expect(button, findsOneWidget);
    await tester.tap(button);
  });

  testWidgets('Testing Response Headers', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Headers',
        theme: kThemeDataLight,
        home: const Scaffold(
          body: ResponseHeaders(
            responseHeaders: {
              "Content-Length": "4506",
              "Cache-Control": "private",
              "Content-Type": "application/json",
            },
            requestHeaders: {
              'Host': 'developer',
              'user-agent':
                  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.9; rv:50.0) Gecko/20100101 Firefox/50.0',
              'accept': 'text/html',
            },
          ),
        ),
      ),
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Response Headers (3 items)'), findsOneWidget);
    expect(find.text("Content-Length"), findsOneWidget);
    expect(find.text("4506"), findsOneWidget);

    expect(find.text('Request Headers (3 items)'), findsOneWidget);
    expect(find.text("Accept"), findsOneWidget);
    expect(find.text("User-Agent"), findsOneWidget);
    expect(find.text("developer"), findsOneWidget);

    expect(find.byIcon(Icons.content_copy), findsNWidgets(2));
    expect(find.text(kLabelCopy), findsNWidgets(2));
  });

  testWidgets('Testing Response Body, no data sent', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Body',
        theme: kThemeDataLight,
        home: const Scaffold(body: ResponseBody()),
      ),
    );

    expect(
      find.text('Error: Response data does not exist. $kUnexpectedRaiseIssue'),
      findsOneWidget,
    );
  });

  testWidgets('Testing Response Body, no body', (tester) async {
    var responseModelNoBody = responseModel.copyWith(body: null);
    var requestModelNoResponseBody = testRequestModel.copyWith(
      httpResponseModel: responseModelNoBody,
    );
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Body',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponseBody(selectedRequestModel: requestModelNoResponseBody),
        ),
      ),
    );

    expect(
      find.text('Response body is missing (null). $kUnexpectedRaiseIssue'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Testing Response Body, no mediaType; should be default plaintext preview',
    (tester) async {
      var responseModelNoHeaders = responseModel.copyWith(
        headers: null,
        formattedBody: null,
      );
      var requestModelNoResponseHeaders = testRequestModel.copyWith(
        httpResponseModel: responseModelNoHeaders,
      );

      await tester.pumpWidget(
        MaterialApp(
          title: 'Response Body',
          theme: kThemeDataLight,
          home: Scaffold(
            body: ResponseBody(
              selectedRequestModel: requestModelNoResponseHeaders,
            ),
          ),
        ),
      );

      expect(find.text("Raw"), findsOneWidget);
      expect(find.text('{"data":"world"}'), findsOneWidget);
    },
  );

  testWidgets('Testing Response Body for No body view', (tester) async {
    String expected =
        "We encountered an error rendering this Content-Type application/octet-stream.\nPlease raise an issue in API Dash GitHub repo so that we can look into this issue.";
    var responseModelOctet = responseModel.copyWith(
      headers: const {"content-type": "application/octet-stream"},
    );
    var requestModelNoResponseHeaders = testRequestModel.copyWith(
      httpResponseModel: responseModelOctet,
    );
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Body',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponseBody(
            selectedRequestModel: requestModelNoResponseHeaders,
          ),
        ),
      ),
    );
    //await Future.delayed(const Duration(seconds: 5));
    expect(find.text(expected), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);
  });

  testWidgets('Testing Response Body for no formatted body', (tester) async {
    var responseModelNoFormattedBody = responseModel.copyWith(
      formattedBody: null,
    );
    var requestModelNoResponseHeaders = testRequestModel.copyWith(
      httpResponseModel: responseModelNoFormattedBody,
    );
    await tester.pumpWidget(
      MaterialApp(
        title: 'Response Body',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponseBody(
            selectedRequestModel: requestModelNoResponseHeaders,
          ),
        ),
      ),
    );

    expect(find.text("Raw"), findsOneWidget);
  });

  testWidgets('Testing Body Success for ResponseBodyView.none', (tester) async {
    String expected =
        "Please click on 'Raw' to view the unformatted raw results as we encountered an error rendering this Content-Type application/json.\nPlease raise an issue in API Dash GitHub repo so that we can look into this issue.";

    await tester.pumpWidget(
      MaterialApp(
        title: 'Body Success',
        theme: kThemeDataDark,
        home: Scaffold(
          body: ResponseBodySuccess(
            body: 'Hello from API Dash',
            mediaType: MediaType("application", "json"),
            options: const [
              ResponseBodyView.none,
              ResponseBodyView.code,
              ResponseBodyView.raw,
            ],
            bytes: Uint8List.fromList([20, 8]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(expected), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);
  });

  testWidgets('Testing Body Success for ResponseBodyView.raw', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Body Success',
        theme: kThemeDataDark,
        home: Scaffold(
          body: ResponseBodySuccess(
            body: 'Hello from API Dash',
            mediaType: MediaType("application", "json"),
            options: const [ResponseBodyView.raw],
            bytes: Uint8List.fromList([20, 8]),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Hello from API Dash'), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);
  });

  testWidgets('Testing Body Success for ResponseBodyView.code', (tester) async {
    String code = r'''import 'package:http/http.dart' as http;

void main() async {
  var uri = Uri.parse('https://api.apidash.dev/country/codes');

  final response = await http.get(uri);

  if (response.statusCode == 200) {
    print('Status Code: ${response.statusCode}');
    print('Result: ${response.body}');
  }
  else{
    print('Error Status Code: ${response.statusCode}');
  }
}
''';
    await tester.pumpWidget(
      MaterialApp(
        title: 'Body Success',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponseBodySuccess(
            body: 'Hello',
            formattedBody: code,
            mediaType: MediaType("application", "json"),
            options: const [ResponseBodyView.code],
            bytes: Uint8List.fromList([20, 8]),
            highlightLanguage: 'dart',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsOneWidget);
    expect(
      find.textContaining('Error Status Code', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('Testing Body Success for ResponseBodyView.preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Body Success',
        theme: kThemeDataDark,
        home: Scaffold(
          body: ResponseBodySuccess(
            body: 'Hello from API Dash',
            mediaType: MediaType("image", "jpeg"),
            options: const [ResponseBodyView.preview],
            bytes: kBodyBytesJpeg,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets(
    'Testing Body Success tap segment. formattedBody is always shown in Raw',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          title: 'Body Success',
          theme: kThemeDataLight,
          home: Scaffold(
            body: ResponseBodySuccess(
              body: 'Raw Hello from API Dash',
              formattedBody: 'Formatted Hello from API Dash',
              mediaType: MediaType("application", "json"),
              options: const [ResponseBodyView.code, ResponseBodyView.raw],
              bytes: kBodyBytesJpeg,
              highlightLanguage: 'json',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Formatted Hello from API Dash'), findsOneWidget);
      expect(find.text('Raw Hello from API Dash'), findsNothing);

      await tester.tap(find.text('Raw'));
      await tester.pumpAndSettle();
      expect(find.text('Formatted Hello from API Dash'), findsOneWidget);
      expect(find.text('Raw Hello from API Dash'), findsNothing);
    },
  );

  testWidgets('Testing Body Success tap segment for formattedBody null', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Body Success',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponseBodySuccess(
            body: 'Raw Hello from API Dash',
            formattedBody: null,
            mediaType: MediaType("text", "csv"),
            options: const [ResponseBodyView.code, ResponseBodyView.raw],
            bytes: kBodyBytesJpeg,
            highlightLanguage: 'txt',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Raw Hello from API Dash'), findsOneWidget);

    await tester.tap(find.text('Raw'));
    await tester.pumpAndSettle();
    expect(find.text('Raw Hello from API Dash'), findsOneWidget);
  });

  testWidgets('Testing Body Success for ResponseBodyView.answer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Body Success',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponseBodySuccess(
            body: 'Answer Body',
            mediaType: MediaType("text", "plain"),
            options: const [ResponseBodyView.answer],
            bytes: Uint8List.fromList([]),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Answer Body'), findsOneWidget);
  });

  testWidgets('Testing Body Success for ResponseBodyView.sse', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Body Success',
        theme: kThemeDataLight,
        home: Scaffold(
          body: ResponseBodySuccess(
            body: 'SSE Body',
            mediaType: MediaType("text", "event-stream"),
            options: const [ResponseBodyView.sse],
            bytes: Uint8List.fromList([]),
            sseOutput: const ['event 1', 'event 2'],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(SSEDisplay), findsOneWidget);
  });

  testWidgets(
    'Testing Body Success for ResponseBodyView.raw with isAIResponse',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          title: 'Body Success',
          theme: kThemeDataDark,
          home: Scaffold(
            body: ResponseBodySuccess(
              body: 'AI Body',
              formattedBody: 'Formatted AI Body',
              mediaType: MediaType("application", "json"),
              options: const [ResponseBodyView.raw],
              bytes: Uint8List.fromList([]),
              isAIResponse: true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('AI Body'), findsOneWidget);
      expect(find.text('Formatted AI Body'), findsNothing);
    },
  );
}
