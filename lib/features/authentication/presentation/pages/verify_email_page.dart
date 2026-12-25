import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/code_entry.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/authentication/presentation/widgets/new_email_dialog.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Saisie du code qui vérifie l'adresse du compte. Étape facultative de
/// l'inscription (« Plus tard »), ou ouverte depuis un rappel, le profil ou un
/// changement d'adresse. Un code part à l'ouverture,
/// sauf s'il en existe un récent.
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  String _code = '';

  /// Adresse qui a reçu un code ; `null` tant qu'aucun n'est parti.
  String? _sentTo;

  @override
  void initState() {
    super.initState();
    _sentTo = ref.read(emailCodeSentProvider.notifier).recentEmail;
    if (_sentTo == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send());
    }
  }

  /// Le mot de passe n'est redemandé que pour une autre adresse que l'actuelle.
  Future<bool> _send([String? newEmail]) async {
    if (!mounted) return false;
    String? email;
    final bool ok = await runWithPassword(
      context,
      action: () async {
        email = await ref
            .read(sendEmailCodeControllerProvider.notifier)
            .submit(newEmail: newEmail);
        return email != null;
      },
      failure: () => ref.read(sendEmailCodeControllerProvider).error,
    );
    if (!mounted) return ok;
    if (ok) {
      setState(() => _sentTo = email);
      return true;
    }
    final Object? error = ref.read(sendEmailCodeControllerProvider).error;
    final bool waiting = ref.read(sessionProvider)?.emailVerified == false;
    if (waiting &&
        error is AppFailure &&
        error.type == AppFailureType.emailAlreadyVerified) {
      // Fait depuis un autre appareil.
      ref.read(sessionProvider.notifier).emailVerified();
      _leave();
    }
    return false;
  }

  /// Renvoie à la même adresse que le dernier code.
  Future<bool> _resend() =>
      _send(_sentTo == ref.read(sessionProvider)?.email ? null : _sentTo);

  Future<void> _changeAddress() async {
    final String? email = await showNewEmailDialog(context);
    if (email != null) await _send(email);
  }

  Future<void> _submit() async {
    final String? email = _sentTo;
    if (email == null) return;
    FocusScope.of(context).unfocus();
    final bool ok = await ref
        .read(confirmEmailControllerProvider.notifier)
        .submit(_code, email: email);
    if (!ok || !mounted) return;
    // À l'inscription, l'étape suivante suffit ; le message cacherait ses boutons.
    if (context.canPop()) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.emailVerifiedDone)));
    }
    _leave();
  }

  /// Pendant l'inscription, l'étape suivante est le choix de la formule.
  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.plansPath);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool fromApp = ModalRoute.canPopOf(context) ?? false;
    final AsyncValue<void> send = ref.watch(sendEmailCodeControllerProvider);
    final AsyncValue<void> confirm = ref.watch(confirmEmailControllerProvider);
    final bool loading = confirm.isLoading;
    final String? sentTo = _sentTo;
    final Object? error = confirm.hasError && !loading
        ? confirm.error
        : (send.hasError && !send.isLoading ? send.error : null);

    return AppFormPage(
      onBack: fromApp ? _leave : null,
      title: l10n.emailVerifyTitle,
      subtitle: sentTo != null
          ? l10n.emailVerifySent(sentTo)
          : l10n.emailVerifyIntro(ref.watch(sessionProvider)?.email ?? ''),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (sentTo == null)
            AppButton(
              label: l10n.authSendCode,
              isLoading: send.isLoading,
              onPressed: _send,
            )
          else
            AppButton(
              label: l10n.commonConfirm,
              isLoading: loading,
              onPressed: _code.length == AppLimits.otpLength ? _submit : null,
            ),
          if (!fromApp) ...<Widget>[
            AppSpacing.gapSm,
            AppButton(
              variant: AppButtonVariant.tertiary,
              label: l10n.commonLater,
              onPressed: loading ? null : _leave,
            ),
          ],
        ],
      ),
      children: <Widget>[
        if (sentTo != null)
          CodeEntry(
            // Une autre adresse : le délai et les cases repartent de zéro.
            key: ValueKey<String>(sentTo),
            enabled: !loading,
            canResend: !send.isLoading,
            onChanged: (String v) => setState(() => _code = v),
            onResend: _resend,
          ),
        Center(
          child: AppLink(
            label: l10n.emailVerifyWrong,
            onPressed: loading || send.isLoading ? null : _changeAddress,
          ),
        ),
        if (error != null) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(tone: AppTone.error, message: errorMessage(error, l10n)),
        ],
      ],
    );
  }
}
