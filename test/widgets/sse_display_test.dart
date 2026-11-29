import 'package:apidash/widgets/sse_display.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final provider in [
    ModelAPIProvider.openai,
    ModelAPIProvider.azureopenai,
    ModelAPIProvider.ollama,
  ]) {
    testWidgets('${provider.name} renders only text from AI stream events', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SSEDisplay(
              aiRequestModel: AIRequestModel(modelApiProvider: provider),
              sseOutput: const [
                'data: {"choices":[{"delta":{"role":"assistant"}}]}',
                'data: {"choices":[{"delta":{"content":"Hello "}}]}',
                'data: {"choices":[{"delta":{"content":"world"}}]}',
                'data: {"choices":[{"delta":{},"finish_reason":"stop"}]}',
                'data: {"choices":[],"usage":{"total_tokens":20}}',
                'data: [DONE]',
              ],
            ),
          ),
        ),
      );

      expect(find.text('Hello world'), findsOneWidget);
    });
  }

  testWidgets('Testing SSEDisplay with no output', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SSEDisplay(sseOutput: null))),
    );
    expect(find.text('No content'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SSEDisplay(sseOutput: [])),
      ),
    );
    expect(find.text('No content'), findsOneWidget);
  });

  testWidgets(
    'Testing SSEDisplay with string and JSON chunks (No AI Request)',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SSEDisplay(
              sseOutput: ['Just a normal string', '{"key": "value"}'],
            ),
          ),
        ),
      );

      expect(find.text('Just a normal string'), findsOneWidget);
      expect(find.text('key: '), findsOneWidget);
      expect(find.text('value'), findsOneWidget);
    },
  );

  testWidgets('Testing SSEDisplay with AI Request Model', (tester) async {
    final aiRequestModel = AIRequestModel(
      modelApiProvider: ModelAPIProvider.gemini,
      model: "TestModel",
      userPrompt: "prompt",
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SSEDisplay(
            sseOutput: [
              '  ',
              '[DONE]',
              '{"output": "Some "}  ',
              '{"output": "AI "}  ',
              '{"output": "Text"}  ',
              'malformed json',
              '{"output": " Text"}  ',
            ],
            aiRequestModel: aiRequestModel,
          ),
        ),
      ),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
