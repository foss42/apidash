import 'package:apidash/services/agentic_services/agents/intermediate_rep_gen.dart';
import 'package:apidash/templates/templates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IntermediateRepresentationGen', () {
    final agent = IntermediateRepresentationGen();

    test('agentName is correct', () {
      expect(agent.agentName, 'INTERMEDIATE_REP_GEN');
    });

    test('getSystemPrompt returns kPromptIntermediateRepGen', () {
      final prompt = agent.getSystemPrompt();
      expect(prompt, isNotEmpty);
      expect(prompt, kPromptIntermediateRepGen);
    });

    test('validator always returns true', () async {
      expect(await agent.validator('test'), isTrue);
      expect(await agent.validator(''), isTrue);
    });

    test('outputFormatter strips yaml code fences and wraps in map', () async {
      const input = '```yaml\nversion: 1\nname: sample\n```';
      final result = await agent.outputFormatter(input);
      expect(result, isA<Map>());
      expect(result['INTERMEDIATE_REPRESENTATION'], '\nversion: 1\nname: sample\n');
    });

    test('outputFormatter strips generic code fences and preserves plain text', () async {
      const fenced = '```\nkey: value\n```';
      final fencedResult = await agent.outputFormatter(fenced);
      expect(fencedResult['INTERMEDIATE_REPRESENTATION'], '\nkey: value\n');

      const plain = 'key: value';
      final plainResult = await agent.outputFormatter(plain);
      expect(plainResult['INTERMEDIATE_REPRESENTATION'], 'key: value');
    });
  });
}
