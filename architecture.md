# AI streaming response flow

- `packages/genai/lib/models/ai_request_model.dart` dispatches stream events to the selected provider formatter. Ollama reuses the OpenAI formatter; Azure OpenAI has its own adapter.
- Provider formatters return text deltas or `null` when an event has no text. OpenAI-compatible usage-only events have an empty `choices` list and must not be indexed.
- `lib/widgets/sse_display.dart` concatenates formatted text for AI requests. Non-text events do not add placeholders to the answer; ordinary SSE requests keep their separate card display.
- Regression coverage lives in `packages/genai/test/interface/model_providers/openai_compatible_stream_test.dart` and `test/widgets/sse_display_test.dart`, using deterministic event fixtures without live provider calls.
