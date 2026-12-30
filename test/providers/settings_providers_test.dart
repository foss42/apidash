import 'package:apidash/consts.dart';
import 'package:apidash/models/settings_model.dart';
import 'package:apidash/providers/settings_providers.dart';
import 'package:apidash/services/shared_preferences_services.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ThemeStateNotifier / settingsProvider', () {
    test('initializes with default SettingsModel', () {
      final container = createContainer();
      final state = container.read(settingsProvider);

      expect(state, const SettingsModel());
      expect(state.isDark, isFalse);
      expect(state.alwaysShowCollectionPaneScrollbar, isTrue);
      expect(state.defaultCodeGenLang, CodegenLanguage.curl);
      expect(state.activeEnvironmentId, isNull);
      expect(state.maxConnectionMessages, 1000);
    });

    test('initializes with custom SettingsModel when provided', () {
      const custom = SettingsModel(
        isDark: true,
        defaultCodeGenLang: CodegenLanguage.dartDio,
        activeEnvironmentId: 'env-1',
        saveResponses: false,
      );
      final container = createContainer(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => ThemeStateNotifier(settingsModel: custom),
          ),
        ],
      );

      expect(container.read(settingsProvider), custom);
    });

    test(
      'partial update replaces state and preserves untouched fields',
      () async {
        final container = createContainer();
        final before = container.read(settingsProvider);

        await container
            .read(settingsProvider.notifier)
            .update(isDark: true, saveResponses: false);

        final after = container.read(settingsProvider);
        expect(identical(before, after), isFalse);
        expect(after.isDark, isTrue);
        expect(after.saveResponses, isFalse);
        expect(
          after.alwaysShowCollectionPaneScrollbar,
          before.alwaysShowCollectionPaneScrollbar,
        );
        expect(after.defaultUriScheme, before.defaultUriScheme);
        expect(after.defaultWsScheme, before.defaultWsScheme);
        expect(after.defaultCodeGenLang, before.defaultCodeGenLang);
        expect(after.promptBeforeClosing, before.promptBeforeClosing);
        expect(after.activeEnvironmentId, before.activeEnvironmentId);
        expect(after.historyRetentionPeriod, before.historyRetentionPeriod);
        expect(after.maxConnectionMessages, before.maxConnectionMessages);
      },
    );

    test('update applies all supported SettingsModel fields', () async {
      final container = createContainer();
      const expected = SettingsModel(
        isDark: true,
        alwaysShowCollectionPaneScrollbar: false,
        size: Size(1280, 720),
        offset: Offset(40, 60),
        defaultUriScheme: SupportedUriSchemes.http,
        defaultWsScheme: SupportedWsSchemes.ws,
        defaultCodeGenLang: CodegenLanguage.jsFetch,
        saveResponses: false,
        promptBeforeClosing: false,
        activeEnvironmentId: 'env-prod',
        historyRetentionPeriod: HistoryRetentionPeriod.oneMonth,
        workspaceFolderPath: '/tmp/apidash-workspace',
        isSSLDisabled: true,
        isDashBotEnabled: false,
        defaultAIModel: {'provider': 'ollama', 'model': 'llama3'},
        maxConnectionMessages: 2500,
      );

      await container
          .read(settingsProvider.notifier)
          .update(
            isDark: expected.isDark,
            alwaysShowCollectionPaneScrollbar:
                expected.alwaysShowCollectionPaneScrollbar,
            size: expected.size,
            offset: expected.offset,
            defaultUriScheme: expected.defaultUriScheme,
            defaultWsScheme: expected.defaultWsScheme,
            defaultCodeGenLang: expected.defaultCodeGenLang,
            saveResponses: expected.saveResponses,
            promptBeforeClosing: expected.promptBeforeClosing,
            activeEnvironmentId: expected.activeEnvironmentId,
            historyRetentionPeriod: expected.historyRetentionPeriod,
            workspaceFolderPath: expected.workspaceFolderPath,
            isSSLDisabled: expected.isSSLDisabled,
            isDashBotEnabled: expected.isDashBotEnabled,
            defaultAIModel: expected.defaultAIModel,
            maxConnectionMessages: expected.maxConnectionMessages,
          );

      expect(container.read(settingsProvider), expected);
    });

    test(
      'update persists settings to SharedPreferences and overwrites on subsequent updates',
      () async {
        final container = createContainer();

        await container
            .read(settingsProvider.notifier)
            .update(
              isDark: true,
              defaultCodeGenLang: CodegenLanguage.dartHttp,
              activeEnvironmentId: 'env-dev',
            );

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(kSharedPrefSettingsKey), isNotNull);

        final firstPersisted = await getSettingsFromSharedPrefs();
        expect(firstPersisted, container.read(settingsProvider));
        expect(firstPersisted?.isDark, isTrue);
        expect(firstPersisted?.defaultCodeGenLang, CodegenLanguage.dartHttp);
        expect(firstPersisted?.activeEnvironmentId, 'env-dev');

        await container
            .read(settingsProvider.notifier)
            .update(isDark: false, maxConnectionMessages: 500);

        final secondPersisted = await getSettingsFromSharedPrefs();
        expect(secondPersisted, container.read(settingsProvider));
        expect(secondPersisted?.isDark, isFalse);
        expect(secondPersisted?.defaultCodeGenLang, CodegenLanguage.dartHttp);
        expect(secondPersisted?.maxConnectionMessages, 500);
      },
    );
  });

  group('codegenLanguageStateProvider', () {
    test(
      'defaults to CodegenLanguage.curl and reflects custom initial state',
      () {
        final defaultContainer = createContainer();
        expect(
          defaultContainer.read(codegenLanguageStateProvider),
          CodegenLanguage.curl,
        );

        final customContainer = createContainer(
          overrides: [
            settingsProvider.overrideWith(
              (ref) => ThemeStateNotifier(
                settingsModel: const SettingsModel(
                  defaultCodeGenLang: CodegenLanguage.goHttp,
                ),
              ),
            ),
          ],
        );
        expect(
          customContainer.read(codegenLanguageStateProvider),
          CodegenLanguage.goHttp,
        );
      },
    );

    test(
      'updates when defaultCodeGenLang changes in settingsProvider',
      () async {
        final container = createContainer();
        final observed = <CodegenLanguage>[];
        container.listen<CodegenLanguage>(
          codegenLanguageStateProvider,
          (_, next) => observed.add(next),
        );

        await container
            .read(settingsProvider.notifier)
            .update(defaultCodeGenLang: CodegenLanguage.dartDio);

        expect(
          container.read(codegenLanguageStateProvider),
          CodegenLanguage.dartDio,
        );
        expect(observed, [CodegenLanguage.dartDio]);
      },
    );

    test('does not notify when unrelated settings fields change', () async {
      final container = createContainer();
      final observed = <CodegenLanguage>[];
      container.listen<CodegenLanguage>(
        codegenLanguageStateProvider,
        (_, next) => observed.add(next),
      );

      await container
          .read(settingsProvider.notifier)
          .update(isDark: true, saveResponses: false);

      expect(
        container.read(codegenLanguageStateProvider),
        CodegenLanguage.curl,
      );
      expect(observed, isEmpty);
    });
  });

  group('activeEnvironmentIdStateProvider', () {
    test('defaults to null and reflects custom initial state', () {
      final defaultContainer = createContainer();
      expect(defaultContainer.read(activeEnvironmentIdStateProvider), isNull);

      final customContainer = createContainer(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => ThemeStateNotifier(
              settingsModel: const SettingsModel(
                activeEnvironmentId: 'env-initial',
              ),
            ),
          ),
        ],
      );
      expect(
        customContainer.read(activeEnvironmentIdStateProvider),
        'env-initial',
      );
    });

    test(
      'updates when activeEnvironmentId changes in settingsProvider',
      () async {
        final container = createContainer();
        final observed = <String?>[];
        container.listen<String?>(
          activeEnvironmentIdStateProvider,
          (_, next) => observed.add(next),
        );

        await container
            .read(settingsProvider.notifier)
            .update(activeEnvironmentId: 'env-staging');

        expect(container.read(activeEnvironmentIdStateProvider), 'env-staging');
        expect(observed, ['env-staging']);
      },
    );

    test('does not notify when unrelated settings fields change', () async {
      final container = createContainer();
      final observed = <String?>[];
      container.listen<String?>(
        activeEnvironmentIdStateProvider,
        (_, next) => observed.add(next),
      );

      await container
          .read(settingsProvider.notifier)
          .update(isDark: true, promptBeforeClosing: false);

      expect(container.read(activeEnvironmentIdStateProvider), isNull);
      expect(observed, isEmpty);
    });
  });
}
