import 'package:apidash/dashbot/constants.dart';
import 'package:apidash/utils/codegen_utils.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('APITypeCodegen', () {
    group('hasNativeCodegen', () {
      test('returns true for APIType.rest', () {
        expect(APIType.rest.hasNativeCodegen, isTrue);
      });

      test('returns false for non-REST API types', () {
        for (final type in APIType.values) {
          if (type != APIType.rest) {
            expect(
              type.hasNativeCodegen,
              isFalse,
              reason: 'Expected $type.hasNativeCodegen to be false',
            );
          }
        }
      });
    });

    group('codegenViaDashbotMessage', () {
      test('includes the API type label in the message', () {
        for (final type in APIType.values) {
          expect(
            type.codegenViaDashbotMessage,
            'Code for ${type.label} requests is generated with DashBot.',
          );
        }
      });
    });

    group('dashbotCodegenTask', () {
      test('maps websocket to generateWsCode', () {
        expect(
          APIType.websocket.dashbotCodegenTask,
          ChatMessageType.generateWsCode,
        );
      });

      test('maps mqtt to generateMqttCode', () {
        expect(
          APIType.mqtt.dashbotCodegenTask,
          ChatMessageType.generateMqttCode,
        );
      });

      test('maps other API types to generateCode', () {
        for (final type in APIType.values) {
          if (type != APIType.websocket && type != APIType.mqtt) {
            expect(
              type.dashbotCodegenTask,
              ChatMessageType.generateCode,
              reason: 'Expected $type.dashbotCodegenTask to be generateCode',
            );
          }
        }
      });
    });
  });
}