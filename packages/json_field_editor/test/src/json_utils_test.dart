import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_field_editor/src/json_utils.dart';

void main() {
  group('getJsonParsingError', () {
    test('returns error message for invalid JSON', () {
      String? invalidJson = '{ "name": "John", "age": 30, }';
      expect(JsonUtils.getJsonParsingError(invalidJson), isNotNull);
    });

    test('returns null for valid JSON', () {
      String? validJson = '{ "name": "John", "age": 30 }';
      expect(JsonUtils.getJsonParsingError(validJson), isNull);
    });
  });

  group('validateJson', () {
    test('calls onError with null for valid JSON', () {
      String validJson = '{ "name": "John", "age": 30 }';
      bool onErrorCalled = false;
      JsonUtils.validateJson(
        json: validJson,
        onError: (error) {
          onErrorCalled = true;
          expect(error, isNull);
        },
      );
      expect(onErrorCalled, isTrue);
    });

    test('calls onError with error message for invalid JSON', () {
      String invalidJson = '{ "name": "John", "age": 30, }';
      bool onErrorCalled = false;
      JsonUtils.validateJson(
        json: invalidJson,
        onError: (error) {
          onErrorCalled = true;
          expect(error, isNotNull);
        },
      );
      expect(onErrorCalled, isTrue);
    });
  });

  group('formatTextFieldJson', () {
    test('clamps selection when formatting shrinks the text', () {
      final controller = TextEditingController(
        text: '{\n    "key":     "value"\n}',
      );
      controller.selection = const TextSelection.collapsed(offset: 2);

      JsonUtils.formatTextFieldJson(sortJson: false, controller: controller);

      expect(controller.text, '{\n  "key": "value"\n}');
      expect(controller.selection.start, 0);
      expect(controller.selection.end, 0);
    });

    test('keeps selection within bounds when formatting grows the text', () {
      final controller = TextEditingController(text: '{"key":"value"}');
      controller.selection = const TextSelection.collapsed(offset: 15);

      JsonUtils.formatTextFieldJson(sortJson: false, controller: controller);

      expect(controller.selection.start, controller.text.length);
      expect(controller.selection.end, controller.text.length);
    });

    test('does not restore an invalid selection', () {
      final controller = TextEditingController(
        text: '{\n    "key":     "value"\n}',
      );
      expect(controller.selection.isValid, isFalse);

      JsonUtils.formatTextFieldJson(sortJson: false, controller: controller);

      expect(controller.text, '{\n  "key": "value"\n}');
      expect(controller.selection.isValid, isFalse);
    });
  });
}
