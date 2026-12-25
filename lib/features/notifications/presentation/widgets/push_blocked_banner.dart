import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/features/notifications/presentation/providers/push_providers.dart';

/// Le téléphone ne montre pas les notifications ; vide si tout va bien.
class PushBlockedBanner extends ConsumerWidget {
  const PushBlockedBanner({super.key});

  Future<void> _enable(BuildContext context, WidgetRef ref) async {
    try {
      final bool enabled = await ref
          .read(pushControllerProvider.notifier)
          .enable();
      if (enabled || !context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.notifPhoneSettings)),
        );
    } on Object catch (e) {
      if (context.mounted) AppFeedback.showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(pushControllerProvider) != PushStatus.blocked) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppBanner(message: context.l10n.notifPhoneOff),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppLink(
            label: context.l10n.notifPhoneEnable,
            onPressed: () => _enable(context, ref),
          ),
        ),
      ],
    );
  }
}
