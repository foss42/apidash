import 'package:better_networking/better_networking.dart';
import '../../models/models.dart';
import '../consts.dart';

class AnthropicModel extends ModelProvider {
  static final instance = AnthropicModel();

  @override
  AIRequestModel get defaultAIRequestModel => kDefaultAiRequestModel.copyWith(
    modelApiProvider: ModelAPIProvider.anthropic,
    url: kAnthropicUrl,
  );

  @override
  HttpRequestModel? createRequest(AIRequestModel? aiRequestModel) {
    if (aiRequestModel == null) {
      return null;
    }
    return HttpRequestModel(
      method: HTTPVerb.post,
      url: aiRequestModel.url,
      headers: const [
        NameValueModel(name: "anthropic-version", value: "2023-06-01"),
      ],
      authModel: aiRequestModel.apiKey == null
          ? null
          : AuthModel(
              type: APIAuthType.apiKey,
              apikey: AuthApiKeyModel(key: aiRequestModel.apiKey!),
            ),
      body: kJsonEncoder.convert({
        "model": aiRequestModel.model,
        if (aiRequestModel.systemPrompt.isNotEmpty)
          "system": aiRequestModel.systemPrompt,
        "messages": [
          {
            "role": "user",
            "content": aiRequestModel.userPrompt.isNotEmpty
                ? aiRequestModel.userPrompt
                : "Generate",
          },
        ],
        ...aiRequestModel.getModelConfigMap(),
        if (aiRequestModel.stream ?? false) ...{'stream': true},
      }),
    );
  }

  @override
  String? outputFormatter(Map x) {
    return x['content']?[0]['text'];
  }

  @override
  String? streamOutputFormatter(Map x) {
    // Anthropic SSE payloads have no top-level 'text': text arrives
    // on content_block_delta events, nested under delta.text. Other
    // events (message_start, ping, message_delta, ...) carry no
    // user-visible text and must be skipped (#1592).
    if (x['type'] != 'content_block_delta') {
      return null;
    }
    final delta = x['delta'];
    if (delta is Map) {
      final text = delta['text'];
      return text is String ? text : null;
    }
    return null;
  }
}
