import 'package:flutter_test/flutter_test.dart';
import 'package:genai/interface/consts.dart';
import 'package:genai/models/ai_request_model.dart';

void main() {
  for (final provider in [
    ModelAPIProvider.openai,
    ModelAPIProvider.azureopenai,
    ModelAPIProvider.ollama,
  ]) {
    test(
      '${provider.name} preserves text around a usage-only stream chunk',
      () {
        final model = AIRequestModel(modelApiProvider: provider);
        final events = [
          {
            'choices': [
              {
                'delta': {'role': 'assistant', 'content': ''},
              },
            ],
          },
          {
            'choices': [
              {
                'delta': {'content': 'Hello '},
              },
            ],
          },
          {
            'choices': [
              {
                'delta': {'content': 'world'},
              },
            ],
          },
          {
            'choices': [
              {'delta': <String, dynamic>{}, 'finish_reason': 'stop'},
            ],
          },
          {
            'choices': <dynamic>[],
            'usage': {
              'prompt_tokens': 18,
              'completion_tokens': 2,
              'total_tokens': 20,
            },
          },
        ];

        final output = events
            .map(model.getFormattedStreamOutput)
            .whereType<String>()
            .join();

        expect(output, 'Hello world');
        expect(model.getFormattedStreamOutput(events.last), isNull);
      },
    );
  }
}
