import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../utils/utils.dart';
import 'blueprint.dart';

class AIAgentService {
  /// Longest a single LLM call may take before the agent gives up on it.
  static const Duration kDefaultCallTimeout = Duration(seconds: 30);

  /// Longest a whole agent run may take, retries and backoff included.
  static const Duration kDefaultTotalTimeout = Duration(seconds: 120);

  static Future<String?> _call_provider({
    required AIRequestModel baseAIRequestObject,
    required String systemPrompt,
    required String input,
  }) async {
    final aiRequest = baseAIRequestObject.copyWith(
      systemPrompt: systemPrompt,
      userPrompt: input,
    );
    return await executeGenAIRequest(aiRequest);
  }

  static Future<String?> _orchestrator(
    AIAgent agent,
    AIRequestModel baseAIRequestObject, {
    String? query,
    Map? variables,
  }) async {
    String sP = agent.getSystemPrompt();

    //Perform Templating
    if (variables != null) {
      for (final v in variables.keys) {
        sP = sP.substitutePromptVariable(v, variables[v]);
      }
    }

    return await _call_provider(
      systemPrompt: sP,
      input: query ?? '',
      baseAIRequestObject: baseAIRequestObject,
    );
  }

  static Future<dynamic> _governor(
    AIAgent agent,
    AIRequestModel baseAIRequestObject, {
    String? query,
    Map? variables,
    required Duration callTimeout,
    required Duration totalTimeout,
    void Function()? onTimeout,
  }) async {
    int RETRY_COUNT = 0;
    List<int> backoffDelays = [200, 400, 800, 1600, 3200];
    final stopwatch = Stopwatch()..start();

    dynamic timedOut() {
      debugPrint(
        "AIAgentService::Governor: ${agent.agentName} timed out after ${stopwatch.elapsed}",
      );
      onTimeout?.call();
      return null;
    }

    do {
      final remaining = totalTimeout - stopwatch.elapsed;
      if (remaining <= Duration.zero) {
        return timedOut();
      }
      try {
        final res = await _orchestrator(
          agent,
          baseAIRequestObject,
          query: query,
          variables: variables,
        ).timeout(remaining < callTimeout ? remaining : callTimeout);
        if (res != null) {
          if (await agent.validator(res)) {
            return agent.outputFormatter(res);
          }
        }
      } on TimeoutException {
        // a provider that does not answer in time will not answer on retry either
        return timedOut();
      } catch (e) {
        debugPrint("AIAgentService::Governor: Exception Occurred: $e");
      }
      // Exponential Backoff
      if (RETRY_COUNT < backoffDelays.length) {
        final delay = Duration(milliseconds: backoffDelays[RETRY_COUNT]);
        if (stopwatch.elapsed + delay >= totalTimeout) {
          return timedOut();
        }
        await Future.delayed(delay);
      }
      RETRY_COUNT += 1;
      debugPrint(
        "Retrying AgentCall for (${agent.agentName}): ATTEMPT: $RETRY_COUNT",
      );
    } while (RETRY_COUNT < 5);
    return null;
  }

  /// Runs [agent] against the provider in [baseAIRequestObject].
  ///
  /// Each LLM call is limited to [callTimeout] and the whole run, retries
  /// included, to [totalTimeout]. When either runs out, the agent stops
  /// retrying, calls [onTimeout] and returns null.
  static Future<dynamic> callAgent(
    AIAgent agent,
    AIRequestModel baseAIRequestObject, {
    String? query,
    Map? variables,
    Duration callTimeout = kDefaultCallTimeout,
    Duration totalTimeout = kDefaultTotalTimeout,
    void Function()? onTimeout,
  }) async {
    return await _governor(
      agent,
      baseAIRequestObject,
      query: query,
      variables: variables,
      callTimeout: callTimeout,
      totalTimeout: totalTimeout,
      onTimeout: onTimeout,
    );
  }
}
