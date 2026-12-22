import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/features/assistant/presentation/providers/assistant_providers.dart';

/// Écran 35 · Assistant RH. Les réponses sont des suggestions à vérifier ;
/// aucune décision sur rémunération, sanction ou droits n'est prise par l'IA.
class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final TextEditingController _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String question = _input.text.trim();
    if (question.isEmpty) return;
    _input.clear();
    final l10n = context.l10n;
    await ref
        .read(assistantChatProvider.notifier)
        .send(question, (Object e) => errorMessage(e, l10n));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ChatState chat = ref.watch(assistantChatProvider);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => context.popOrGo(AppRoutes.homePath),
        ),
        title: Text(l10n.assistantTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.md,
                  ),
                  child: AppBanner(message: l10n.assistantNotice),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    children: <Widget>[
                      if (chat.messages.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xl),
                          child: Text(
                            l10n.assistantEmpty,
                            textAlign: TextAlign.center,
                            style: context.textStyles.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      for (final ChatMessage m in chat.messages)
                        _Bubble(message: m),
                      if (chat.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _input,
                          enabled: !chat.isLoading,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: l10n.assistantHint,
                          ),
                        ),
                      ),
                      AppSpacing.gapSm,
                      IconButton.filled(
                        tooltip: l10n.assistantSend,
                        icon: const Icon(Icons.arrow_upward_rounded),
                        onPressed: chat.isLoading ? null : _send,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final bool mine = message.author == ChatAuthor.user;
    final ColorScheme c = context.colors;
    final Color bg = mine
        ? c.primary
        : (message.isError ? c.errorContainer : c.secondaryContainer);
    final Color fg = mine
        ? c.onPrimary
        : (message.isError ? c.onErrorContainer : c.onSecondaryContainer);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.lgAll),
        child: Text(
          message.text,
          style: context.textStyles.bodyMedium?.copyWith(color: fg),
        ),
      ),
    );
  }
}
