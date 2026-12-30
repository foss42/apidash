import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:genai/models/models.dart';
import 'package:genai/interface/consts.dart';
import 'package:genai/agentic_engine/agent_service.dart';
import 'package:genai/agentic_engine/blueprint.dart';

class MockAIAgent implements AIAgent {
  final bool failValidation;
  final bool throwException;

  MockAIAgent({this.failValidation = false, this.throwException = false});

  @override
  String get agentName => 'mock_agent';

  @override
  String getSystemPrompt() => 'Prompt with {{VAR}}';

  @override
  Future<dynamic> outputFormatter(String rawResponse) async =>
      rawResponse.trim();

  @override
  Future<bool> validator(String response) async {
    if (throwException) throw Exception('validation error');
    return !failValidation;
  }
}

void main() {
  late HttpServer server;
  late String serverUrl;

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    serverUrl = 'http://${server.address.host}:${server.port}';

    server.listen((HttpRequest request) async {
      if (request.uri.path.contains('success')) {
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              "candidates": [
                {
                  "content": {
                    "parts": [
                      {"text": "mock response "},
                    ],
                  },
                },
              ],
            }),
          )
          ..close();
      } else if (request.uri.path.contains('slow')) {
        // a provider that never answers in time
        await Future.delayed(const Duration(seconds: 3));
        request.response
          ..statusCode = HttpStatus.ok
          ..close();
      } else {
        request.response
          ..statusCode = HttpStatus.badRequest
          ..write('Error')
          ..close();
      }
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  group('AIAgentService', () {
    test('callAgent returns formatted output on success', () async {
      var agent = MockAIAgent();
      var baseObject = AIRequestModel(
        modelApiProvider: ModelAPIProvider.gemini,
        model: 'gemini-2.0-flash',
        url: '$serverUrl/success',
        apiKey: 'fake_key',
      );

      final result = await AIAgentService.callAgent(
        agent,
        baseObject,
        query: 'query',
        variables: {'VAR': 'value'},
      );

      expect(result, 'mock response');
    });

    test('callAgent retries and returns null when validator fails', () async {
      var agent = MockAIAgent(failValidation: true);
      var baseObject = AIRequestModel(
        modelApiProvider: ModelAPIProvider.gemini,
        model: 'gemini-2.0-flash',
        url: '$serverUrl/success',
        apiKey: 'fake_key',
      );

      // Will retry 5 times and then return null
      final result = await AIAgentService.callAgent(
        agent,
        baseObject,
        query: 'query',
        variables: {'VAR': 'value'},
      );

      expect(result, isNull);
    });

    test('callAgent retries when exception occurs', () async {
      var agent = MockAIAgent(throwException: true);
      var baseObject = AIRequestModel(
        modelApiProvider: ModelAPIProvider.gemini,
        model: 'gemini-2.0-flash',
        url: '$serverUrl/success',
        apiKey: 'fake_key',
      );

      final result = await AIAgentService.callAgent(
        agent,
        baseObject,
        query: 'query',
      );

      expect(result, isNull);
    });

    test('callAgent stops on a call that times out', () async {
      var agent = MockAIAgent();
      var baseObject = AIRequestModel(
        modelApiProvider: ModelAPIProvider.gemini,
        model: 'gemini-2.0-flash',
        url: '$serverUrl/slow',
        apiKey: 'fake_key',
      );
      var timeouts = 0;
      final stopwatch = Stopwatch()..start();

      final result = await AIAgentService.callAgent(
        agent,
        baseObject,
        query: 'query',
        callTimeout: const Duration(milliseconds: 200),
        onTimeout: () => timeouts++,
      );

      expect(result, isNull);
      expect(timeouts, 1);
      // no retries after the first call times out
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('callAgent stops retrying when the total time runs out', () async {
      var agent = MockAIAgent(failValidation: true);
      var baseObject = AIRequestModel(
        modelApiProvider: ModelAPIProvider.gemini,
        model: 'gemini-2.0-flash',
        url: '$serverUrl/success',
        apiKey: 'fake_key',
      );
      var timeouts = 0;
      final stopwatch = Stopwatch()..start();

      final result = await AIAgentService.callAgent(
        agent,
        baseObject,
        query: 'query',
        totalTimeout: const Duration(milliseconds: 500),
        onTimeout: () => timeouts++,
      );

      expect(result, isNull);
      expect(timeouts, 1);
      // all five retries with backoff would take over 6 seconds
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('callAgent does not report a timeout on success', () async {
      var agent = MockAIAgent();
      var baseObject = AIRequestModel(
        modelApiProvider: ModelAPIProvider.gemini,
        model: 'gemini-2.0-flash',
        url: '$serverUrl/success',
        apiKey: 'fake_key',
      );
      var timeouts = 0;

      final result = await AIAgentService.callAgent(
        agent,
        baseObject,
        query: 'query',
        variables: {'VAR': 'value'},
        onTimeout: () => timeouts++,
      );

      expect(result, 'mock response');
      expect(timeouts, 0);
    });
  });
}
