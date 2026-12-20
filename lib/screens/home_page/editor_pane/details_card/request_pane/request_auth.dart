import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:apidash_core/apidash_core.dart';
import 'package:apidash/providers/providers.dart';
import '../../../../common_widgets/common_widgets.dart';

class EditAuthType extends ConsumerWidget {
  final bool readOnly;

  const EditAuthType({super.key, this.readOnly = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedIdStateProvider);
    final hasSelectedRequest = ref.watch(
      selectedRequestModelProvider.select((request) => request != null),
    );
    if (!hasSelectedRequest) {
      return const SizedBox.shrink();
    }

    final currentAuthData = ref.watch(
      selectedRequestModelProvider.select(
        (request) => request?.httpRequestModel?.authModel,
      ),
    );

    return AuthPage(
      key: ValueKey(selectedId),
      authModel: currentAuthData,
      readOnly: readOnly,
      onChangedAuthType: (newType) {
        final selectedRequest = ref.read(selectedRequestModelProvider);
        if (newType != null) {
          ref
              .read(collectionStateNotifierProvider.notifier)
              .update(
                authModel:
                    selectedRequest?.httpRequestModel?.authModel?.copyWith(
                      type: newType,
                    ) ??
                    AuthModel(type: newType),
              );
        }
      },
      updateAuthData: (model) {
        ref
            .read(collectionStateNotifierProvider.notifier)
            .update(
              authModel: model ?? const AuthModel(type: APIAuthType.none),
            );
      },
    );
  }
}
