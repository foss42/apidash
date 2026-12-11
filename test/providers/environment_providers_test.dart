import 'package:apidash/consts.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/services/services.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await testSetUpTempDirForHive();
    await clearHiveBoxes();
  });

  tearDown(() async {
    await clearHiveBoxes();
  });

  Future<EnvironmentsStateNotifier> createInitializedNotifier(
    ProviderContainer container,
  ) async {
    final notifier = container.read(environmentsStateNotifierProvider.notifier);
    // Flush the constructor's Future.microtask before assertions or disposal.
    await Future<void>.delayed(Duration.zero);
    return notifier;
  }

  group('EnvironmentsStateNotifier initialization and loadEnvironments', () {
    test(
      'initializes with default Global environment when Hive has no stored environments',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        expect(notifier.state, isNotNull);
        expect(notifier.state!.keys, [kGlobalEnvironmentId]);
        expect(
          notifier.state![kGlobalEnvironmentId],
          const EnvironmentModel(
            id: kGlobalEnvironmentId,
            name: 'Global',
            values: [],
          ),
        );
        expect(container.read(environmentSequenceProvider), [
          kGlobalEnvironmentId,
        ]);
        expect(
          container.read(selectedEnvironmentIdStateProvider),
          kGlobalEnvironmentId,
        );
        expect(
          container.read(selectedEnvironmentModelProvider)?.id,
          kGlobalEnvironmentId,
        );
      },
    );

    test(
      'loads persisted environments from Hive and syncs environmentSequenceProvider',
      () async {
        const globalEnv = EnvironmentModel(
          id: kGlobalEnvironmentId,
          name: 'Global',
          values: [
            EnvironmentVariableModel(
              key: 'BASE_URL',
              value: 'https://api.example.com',
              enabled: true,
            ),
          ],
        );
        const stagingEnv = EnvironmentModel(
          id: 'env-staging',
          name: 'Staging',
          values: [
            EnvironmentVariableModel(
              key: 'TOKEN',
              value: 'secret-token',
              type: EnvironmentVariableType.secret,
              enabled: true,
            ),
          ],
        );

        await hiveHandler.setEnvironmentIds([
          kGlobalEnvironmentId,
          'env-staging',
        ]);
        await hiveHandler.setEnvironment(
          kGlobalEnvironmentId,
          globalEnv.toJson(),
        );
        await hiveHandler.setEnvironment('env-staging', stagingEnv.toJson());

        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        expect(notifier.state, {
          kGlobalEnvironmentId: globalEnv,
          'env-staging': stagingEnv,
        });
        expect(container.read(environmentSequenceProvider), [
          kGlobalEnvironmentId,
          'env-staging',
        ]);
        expect(
          container.read(selectedEnvironmentIdStateProvider),
          kGlobalEnvironmentId,
        );
      },
    );
  });

  group('EnvironmentsStateNotifier CRUD and ordering', () {
    test(
      'addEnvironment appends a new environment, selects it, and marks unsaved',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        notifier.addEnvironment();

        final sequence = container.read(environmentSequenceProvider);
        expect(sequence.length, 2);
        final newId = sequence.last;
        expect(newId, isNot(kGlobalEnvironmentId));
        expect(notifier.state![newId], EnvironmentModel(id: newId, values: []));
        expect(container.read(selectedEnvironmentIdStateProvider), newId);
        expect(container.read(selectedEnvironmentModelProvider)?.id, newId);
        expect(container.read(hasUnsavedChangesProvider), isTrue);
      },
    );

    test(
      'updateEnvironment updates name and values independently and marks unsaved',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);
        notifier.addEnvironment();
        final id = container.read(environmentSequenceProvider).last;

        container.read(hasUnsavedChangesProvider.notifier).state = false;
        notifier.updateEnvironment(id, name: 'Production');
        expect(notifier.state![id]!.name, 'Production');
        expect(notifier.state![id]!.values, isEmpty);
        expect(container.read(hasUnsavedChangesProvider), isTrue);

        const updatedVars = [
          EnvironmentVariableModel(
            key: 'API_KEY',
            value: '12345',
            enabled: true,
          ),
        ];
        container.read(hasUnsavedChangesProvider.notifier).state = false;
        notifier.updateEnvironment(id, values: updatedVars);
        expect(notifier.state![id]!.name, 'Production');
        expect(notifier.state![id]!.values, updatedVars);
        expect(container.read(hasUnsavedChangesProvider), isTrue);
      },
    );

    test(
      'duplicateEnvironment clones name with Copy suffix, preserves values, and inserts next in sequence',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        notifier.addEnvironment();
        final firstId = container.read(environmentSequenceProvider).last;
        const vars = [
          EnvironmentVariableModel(
            key: 'HOST',
            value: 'localhost',
            enabled: true,
          ),
        ];
        notifier.updateEnvironment(firstId, name: 'Dev', values: vars);
        notifier.addEnvironment();
        final secondId = container.read(environmentSequenceProvider).last;
        notifier.updateEnvironment(secondId, name: 'Prod');

        container.read(hasUnsavedChangesProvider.notifier).state = false;
        notifier.duplicateEnvironment(firstId);

        final sequence = container.read(environmentSequenceProvider);
        expect(sequence.length, 4);
        final duplicatedId = sequence[2];
        expect(sequence, [
          kGlobalEnvironmentId,
          firstId,
          duplicatedId,
          secondId,
        ]);

        final duplicated = notifier.state![duplicatedId]!;
        expect(duplicated.name, 'Dev Copy');
        expect(duplicated.values, vars);
        expect(
          container.read(selectedEnvironmentIdStateProvider),
          duplicatedId,
        );
        expect(container.read(hasUnsavedChangesProvider), isTrue);
      },
    );

    test(
      'removeEnvironment updates selection to previous, next, or Global fallback',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        notifier.addEnvironment();
        final env1 = container.read(environmentSequenceProvider).last;
        notifier.addEnvironment();
        final env2 = container.read(environmentSequenceProvider).last;

        // Removing middle/last (idx > 0) selects the preceding environment.
        notifier.removeEnvironment(env2);
        expect(notifier.state!.containsKey(env2), isFalse);
        expect(container.read(environmentSequenceProvider), [
          kGlobalEnvironmentId,
          env1,
        ]);
        expect(container.read(selectedEnvironmentIdStateProvider), env1);

        // Removing idx == 0 when another environment remains selects new index 0.
        notifier.removeEnvironment(kGlobalEnvironmentId);
        expect(container.read(environmentSequenceProvider), [env1]);
        expect(container.read(selectedEnvironmentIdStateProvider), env1);

        // Removing the last remaining environment falls back to kGlobalEnvironmentId.
        notifier.removeEnvironment(env1);
        expect(container.read(environmentSequenceProvider), isEmpty);
        expect(
          container.read(selectedEnvironmentIdStateProvider),
          kGlobalEnvironmentId,
        );
        expect(container.read(hasUnsavedChangesProvider), isTrue);
      },
    );

    test(
      'reorder moves environment id to target index and marks unsaved',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        notifier.addEnvironment();
        final env1 = container.read(environmentSequenceProvider).last;
        notifier.addEnvironment();
        final env2 = container.read(environmentSequenceProvider).last;

        container.read(hasUnsavedChangesProvider.notifier).state = false;
        notifier.reorder(2, 0);

        expect(container.read(environmentSequenceProvider), [
          env2,
          kGlobalEnvironmentId,
          env1,
        ]);
        expect(container.read(hasUnsavedChangesProvider), isTrue);
      },
    );

    test(
      'saveEnvironments persists state to Hive, removes deleted keys, and clears dirty flags',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        // Seed an obsolete key in Hive to verify removeUnused cleans it up.
        await hiveHandler.setEnvironment(
          'stale-env',
          const EnvironmentModel(id: 'stale-env', name: 'Stale').toJson(),
        );

        notifier.addEnvironment();
        final env1 = container.read(environmentSequenceProvider).last;
        notifier.updateEnvironment(
          env1,
          name: 'QA',
          values: const [
            EnvironmentVariableModel(key: 'ENV', value: 'qa', enabled: true),
          ],
        );

        await notifier.saveEnvironments();

        expect(hiveHandler.getEnvironmentIds(), [kGlobalEnvironmentId, env1]);
        expect(hiveHandler.getEnvironment(env1), isNotNull);
        expect(hiveHandler.getEnvironment('stale-env'), isNull);
        expect(container.read(saveDataStateProvider), isFalse);
        expect(container.read(hasUnsavedChangesProvider), isFalse);
      },
    );
  });

  group('Derived active environment and available variables providers', () {
    test(
      'returns null activeEnvironmentModel and only Global enabled variables when no active environment is set',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        notifier.updateEnvironment(
          kGlobalEnvironmentId,
          values: const [
            EnvironmentVariableModel(
              key: 'GLOBAL_ON',
              value: '1',
              enabled: true,
            ),
            EnvironmentVariableModel(
              key: 'GLOBAL_OFF',
              value: '2',
              enabled: false,
            ),
          ],
        );

        expect(container.read(activeEnvironmentModelProvider), isNull);
        expect(container.read(availableEnvironmentVariablesStateProvider), {
          kGlobalEnvironmentId: const [
            EnvironmentVariableModel(
              key: 'GLOBAL_ON',
              value: '1',
              enabled: true,
            ),
          ],
        });
      },
    );

    test(
      'returns activeEnvironmentModel and enabled variables for both active and Global environments',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        notifier.updateEnvironment(
          kGlobalEnvironmentId,
          values: const [
            EnvironmentVariableModel(
              key: 'GLOBAL_VAR',
              value: 'g',
              enabled: true,
            ),
            EnvironmentVariableModel(
              key: 'GLOBAL_DISABLED',
              value: 'x',
              enabled: false,
            ),
          ],
        );

        notifier.addEnvironment();
        final activeId = container.read(environmentSequenceProvider).last;
        notifier.updateEnvironment(
          activeId,
          name: 'Active Env',
          values: const [
            EnvironmentVariableModel(
              key: 'ACTIVE_VAR',
              value: 'a',
              enabled: true,
            ),
            EnvironmentVariableModel(
              key: 'ACTIVE_DISABLED',
              value: 'y',
              enabled: false,
            ),
          ],
        );

        container.read(activeEnvironmentIdStateProvider.notifier).state =
            activeId;

        final activeModel = container.read(activeEnvironmentModelProvider);
        expect(activeModel?.id, activeId);
        expect(activeModel?.name, 'Active Env');

        expect(container.read(availableEnvironmentVariablesStateProvider), {
          activeId: const [
            EnvironmentVariableModel(
              key: 'ACTIVE_VAR',
              value: 'a',
              enabled: true,
            ),
          ],
          kGlobalEnvironmentId: const [
            EnvironmentVariableModel(
              key: 'GLOBAL_VAR',
              value: 'g',
              enabled: true,
            ),
          ],
        });
      },
    );

    test(
      'returns empty lists when active or Global environment is missing from state',
      () async {
        final container = createContainer();
        final notifier = await createInitializedNotifier(container);

        notifier.removeEnvironment(kGlobalEnvironmentId);
        container.read(activeEnvironmentIdStateProvider.notifier).state =
            'missing-env-id';

        expect(container.read(activeEnvironmentModelProvider), isNull);
        expect(container.read(availableEnvironmentVariablesStateProvider), {
          'missing-env-id': const <EnvironmentVariableModel>[],
          kGlobalEnvironmentId: const <EnvironmentVariableModel>[],
        });
      },
    );
  });
}
