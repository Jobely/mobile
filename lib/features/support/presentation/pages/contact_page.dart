import 'package:flutter/material.dart';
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
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/core/widgets/app_status_view.dart';
import 'package:jobely/core/widgets/app_text_field.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/presentation/providers/support_providers.dart';

/// Écran 19 · Contacter l'équipe Jobely.
class ContactPage extends ConsumerStatefulWidget {
  const ContactPage({super.key});

  @override
  ConsumerState<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends ConsumerState<ContactPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: ref.read(sessionProvider)?.displayName ?? '',
  );
  final TextEditingController _email = TextEditingController();
  final TextEditingController _message = TextEditingController();
  String? _topicId;
  bool _sent = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit(ContactInfo info) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref
        .read(sendContactControllerProvider.notifier)
        .send(
          ContactMessage(
            topicId: _topicId ?? info.topics.first.id,
            name: _name.text.trim(),
            email: _email.text.trim(),
            message: _message.text.trim(),
          ),
        );
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<ContactInfo> info = ref.watch(contactInfoProvider);
    final AsyncValue<void> state = ref.watch(sendContactControllerProvider);
    final bool loading = state.isLoading;

    return AppAsyncView<ContactInfo>(
      value: info,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(contactInfoProvider),
      builder: (BuildContext _, ContactInfo data) {
        if (_sent) {
          return AppFormPage(
            centerContent: true,
            bottom: AppButton(
              label: l10n.commonClose,
              onPressed: () => context.popOrGo(AppRoutes.welcomePath),
            ),
            children: <Widget>[
              AppStatusView(
                icon: Icons.check_rounded,
                tone: AppTone.success,
                title: l10n.contactSentTitle,
                message: l10n.contactSentMessage(data.responseHours),
              ),
            ],
          );
        }
        final String selected = _topicId ?? data.topics.first.id;
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.welcomePath),
          title: l10n.contactTitle,
          subtitle: l10n.contactSubtitle(data.responseHours),
          bottom: AppButton(
            label: l10n.contactSend,
            isLoading: loading,
            onPressed: () => _submit(data),
          ),
          children: <Widget>[
            AppSegmentedControl<String>(
              selected: selected,
              onChanged: (String id) => setState(() => _topicId = id),
              segments: <AppSegment<String>>[
                for (final ContactTopic t in data.topics)
                  AppSegment<String>(value: t.id, label: t.label),
              ],
            ),
            AppSpacing.gapLg,
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppTextField(
                    label: l10n.contactNameLabel,
                    controller: _name,
                    enabled: !loading,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.name],
                    validator: Validators.required,
                  ),
                  AppSpacing.gapLg,
                  AppTextField(
                    label: l10n.authEmailLabel,
                    controller: _email,
                    enabled: !loading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.email],
                    validator: Validators.compose(<Validator>[
                      Validators.required,
                      Validators.email,
                    ]),
                  ),
                  AppSpacing.gapLg,
                  AppTextField(
                    label: l10n.contactMessageLabel,
                    controller: _message,
                    enabled: !loading,
                    maxLines: 5,
                    validator: Validators.required,
                  ),
                ],
              ),
            ),
            if (state.hasError && !loading) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(state.error!, l10n),
              ),
            ],
          ],
        );
      },
    );
  }
}
