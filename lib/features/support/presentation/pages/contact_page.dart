import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/utils/validators.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/presentation/providers/support_providers.dart';

enum _Topic { plans, support, billing }

/// Écran 19 · Contacter l'équipe Jobely, par la messagerie de l'appareil.
class ContactPage extends ConsumerStatefulWidget {
  const ContactPage({super.key});

  @override
  ConsumerState<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends ConsumerState<ContactPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _message = TextEditingController();
  _Topic _topic = _Topic.plans;
  bool _noMailApp = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  String _label(_Topic topic) => switch (topic) {
    _Topic.plans => context.l10n.contactTopicPlans,
    _Topic.support => context.l10n.contactTopicSupport,
    _Topic.billing => context.l10n.contactTopicBilling,
  };

  Future<void> _submit(ContactInfo info) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool? opened = await ref
        .read(openContactControllerProvider.notifier)
        .open(
          ContactMessage(
            to: info.email,
            subject: 'Jobely · ${_label(_topic)}',
            body: _message.text.trim(),
          ),
        );
    if (opened != null && mounted) setState(() => _noMailApp = !opened);
  }

  Future<void> _copy(String email) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String copied = context.l10n.contactEmailCopied;
    await Clipboard.setData(ClipboardData(text: email));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<ContactInfo> info = ref.watch(contactInfoProvider);
    final AsyncValue<void> state = ref.watch(openContactControllerProvider);
    final bool loading = state.isLoading;

    return AppAsyncView<ContactInfo>(
      value: info,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(contactInfoProvider),
      builder: (BuildContext _, ContactInfo data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.welcomePath),
        title: l10n.contactTitle,
        subtitle: l10n.contactSubtitle,
        bottom: AppButton(
          label: l10n.contactOpenMail,
          isLoading: loading,
          onPressed: () => _submit(data),
        ),
        children: <Widget>[
          AppSegmentedControl<_Topic>(
            selected: _topic,
            onChanged: (_Topic t) => setState(() => _topic = t),
            segments: <AppSegment<_Topic>>[
              for (final _Topic t in _Topic.values)
                AppSegment<_Topic>(value: t, label: _label(t)),
            ],
          ),
          AppSpacing.gapLg,
          Form(
            key: _formKey,
            child: AppTextField(
              label: l10n.contactMessageLabel,
              controller: _message,
              enabled: !loading,
              maxLines: 5,
              validator: Validators.required,
            ),
          ),
          AppSpacing.gapLg,
          Text(
            l10n.contactDirect,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SelectableText(data.email, style: context.textStyles.bodyLarge),
          AppLink(
            label: l10n.contactCopyEmail,
            onPressed: () => _copy(data.email),
          ),
          if (_noMailApp) ...<Widget>[
            AppSpacing.gapLg,
            AppBanner(tone: AppTone.warning, message: l10n.contactNoMailApp),
          ],
          if (state.hasError && !loading) ...<Widget>[
            AppSpacing.gapLg,
            AppBanner(
              tone: AppTone.error,
              message: errorMessage(state.error!, l10n),
            ),
          ],
        ],
      ),
    );
  }
}
