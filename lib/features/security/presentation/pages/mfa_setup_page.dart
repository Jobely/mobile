import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_limits.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/theme/app_text_styles.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_otp_field.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/security/domain/security_models.dart';
import 'package:jobely/features/security/presentation/pages/recovery_codes_page.dart';
import 'package:jobely/features/security/presentation/providers/security_providers.dart';
import 'package:jobely/features/security/presentation/widgets/qr_code.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ajoute Jobely à une application d'authentification, puis vérifie un premier
/// code : rien n'est actif avant.
class MfaSetupPage extends ConsumerStatefulWidget {
  const MfaSetupPage({super.key});

  @override
  ConsumerState<MfaSetupPage> createState() => _MfaSetupPageState();
}

class _MfaSetupPageState extends ConsumerState<MfaSetupPage> {
  MfaSetup? _setup;
  String _code = '';
  bool _showQr = false;
  bool _noApp = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted) return;
    MfaSetup? setup;
    final bool ok = await runWithPassword(
      context,
      action: () async {
        setup = await ref.read(securityControllerProvider.notifier).startMfa();
        return setup != null;
      },
      failure: () => ref.read(securityControllerProvider).error,
    );
    if (ok && mounted) setState(() => _setup = setup);
  }

  Future<void> _openApp(Uri uri) async {
    bool opened;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (mounted) setState(() => _noApp = !opened);
  }

  Future<void> _copy(String secret) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String copied = context.l10n.mfaKeyCopied;
    await Clipboard.setData(ClipboardData(text: secret));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  Future<void> _confirm() async {
    FocusScope.of(context).unfocus();
    List<String>? codes;
    // L'ajout a pu durer plus longtemps que la confirmation du mot de passe.
    final bool ok = await runWithPassword(
      context,
      action: () async {
        codes = await ref
            .read(securityControllerProvider.notifier)
            .confirmMfa(_code);
        return codes != null;
      },
      failure: () => ref.read(securityControllerProvider).error,
    );
    if (!mounted) return;
    if (!ok) {
      final Object? error = ref.read(securityControllerProvider).error;
      if (error is AppFailure && error.type == AppFailureType.codeExpired) {
        // Clé trop ancienne : seule une nouvelle peut être confirmée.
        setState(() => _setup = null);
      }
      return;
    }
    await showRecoveryCodes(context, codes!);
    if (!mounted) return;
    final bool wasRequired =
        ref.read(sessionProvider)?.mfa.setupRequired ?? false;
    ref
        .read(sessionProvider.notifier)
        .mfaEnabled(recoveryCodesLeft: codes!.length);
    if (wasRequired) {
      context.go(AppRoutes.homePath);
    } else {
      context.popOrGo(AppRoutes.mfaPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(securityControllerProvider);
    final bool loading = state.isLoading;
    final MfaSetup? setup = _setup;

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.mfaPath),
      title: l10n.mfaSetupTitle,
      subtitle: l10n.mfaSetupSubtitle,
      bottom: setup == null
          ? (state.hasError && !loading
                ? AppButton(label: l10n.commonRetry, onPressed: _start)
                : null)
          : AppButton(
              label: l10n.mfaEnable,
              isLoading: loading,
              onPressed: _code.length == AppLimits.otpLength ? _confirm : null,
            ),
      children: <Widget>[
        if (setup == null && !state.hasError)
          const AppLoader()
        else if (setup != null) ...<Widget>[
          AppSectionHeader(title: l10n.mfaSetupAdd),
          AppButton(
            icon: Icons.open_in_new_rounded,
            variant: AppButtonVariant.secondary,
            label: l10n.mfaOpenApp,
            onPressed: () => _openApp(setup.uri),
          ),
          if (_noApp) ...<Widget>[
            AppSpacing.gapMd,
            AppBanner(tone: AppTone.warning, message: l10n.mfaNoApp),
          ],
          AppSpacing.gapSm,
          AppFootnote.hint(l10n.mfaSetupOther),
          AppSpacing.gapSm,
          SelectableText(
            _grouped(setup.secret),
            style: context.textStyles.titleMedium?.copyWith(
              fontFeatures: AppTextStyles.tabularFigures,
            ),
          ),
          Wrap(
            spacing: AppSpacing.lg,
            children: <Widget>[
              AppLink(
                label: l10n.mfaCopyKey,
                onPressed: () => _copy(setup.secret),
              ),
              AppLink(
                label: _showQr ? l10n.mfaHideQr : l10n.mfaShowQr,
                onPressed: () => setState(() => _showQr = !_showQr),
              ),
            ],
          ),
          if (_showQr) ...<Widget>[
            AppSpacing.gapSm,
            Center(
              child: QrCodeView(data: '${setup.uri}', label: l10n.mfaQrLabel),
            ),
          ],
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.mfaSetupCode),
          AppOtpField(
            enabled: !loading,
            onChanged: (String v) => setState(() => _code = v),
          ),
        ],
        if (state.hasError && !loading) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(state.error!, l10n),
          ),
        ],
      ],
    );
  }
}

/// « ABCD EFGH … », plus facile à recopier.
String _grouped(String secret) =>
    secret.replaceAllMapped(RegExp('.{4}'), (Match m) => '${m[0]} ').trim();
