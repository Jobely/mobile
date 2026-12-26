import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_dimensions.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/assistant/domain/assistant_models.dart';
import 'package:jobely/features/assistant/presentation/providers/assistant_providers.dart';
import 'package:jobely/features/assistant/presentation/widgets/assistant_messages.dart';
import 'package:jobely/features/assistant/presentation/widgets/assistant_todo.dart';

/// Écran 35 · Jobe, l'assistant des responsables. Ses réponses sont des
/// suggestions à vérifier ; il ne valide et ne modifie rien.
class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  Object? _error;
  bool _saving = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  AssistantChat get _chat => ref.read(assistantChatProvider.notifier);

  Future<void> _send(String text) async {
    final String question = text.trim();
    if (question.isEmpty) return;
    _input.clear();
    setState(() => _error = null);
    try {
      await _chat.send(question);
    } on Object catch (e) {
      if (!mounted) return;
      // La question revient dans le champ : rien à retaper.
      if (_input.text.isEmpty) _input.text = question;
      setState(() => _error = e);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _error = null;
      _saving = true;
    });
    Object? error;
    try {
      await action();
    } on Object catch (e) {
      error = e;
    }
    if (!mounted) return;
    setState(() {
      _error = error;
      _saving = false;
    });
  }

  Future<void> _clear() async {
    final l10n = context.l10n;
    if (await AppDialog.confirm(
      context,
      title: l10n.assistantClearTitle,
      message: l10n.assistantClearMessage,
      confirmLabel: l10n.assistantClear,
      isDestructive: true,
    )) {
      await _run(_chat.clear);
    }
  }

  Future<void> _disable() async {
    final l10n = context.l10n;
    if (await AppDialog.confirm(
      context,
      title: l10n.assistantDisableTitle,
      message: l10n.assistantDisableMessage,
      confirmLabel: l10n.assistantDisable,
    )) {
      await _run(() => _chat.setEnabled(enabled: false));
    }
  }

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<AssistantOverview> chat = ref.watch(assistantChatProvider);
    ref.listen(assistantChatProvider, (_, AsyncValue<AssistantOverview> now) {
      final AssistantOverview? o = now.value;
      if (o != null && (o.messages.isNotEmpty || o.pending != null)) {
        _scrollToEnd();
      }
    });
    final AssistantOverview? o = chat.value;
    final bool busy = _saving || o?.pending != null;

    return Scaffold(
      appBar: AppBar(
        // Titre à la même hauteur que sur les autres onglets.
        toolbarHeight: kToolbarHeight + AppSpacing.xl,
        titleSpacing: AppSpacing.xl,
        title: Text(
          l10n.assistantTitle,
          style: context.textStyles.headlineMedium,
        ),
        actions: <Widget>[
          if (o != null &&
              (o.messages.isNotEmpty || (o.enabled && o.canEnable)))
            PopupMenuButton<VoidCallback>(
              enabled: !busy,
              onSelected: (VoidCallback action) => action(),
              itemBuilder: (_) => <PopupMenuEntry<VoidCallback>>[
                if (o.messages.isNotEmpty)
                  PopupMenuItem<VoidCallback>(
                    value: _clear,
                    child: Text(l10n.assistantClear),
                  ),
                if (o.enabled && o.canEnable)
                  PopupMenuItem<VoidCallback>(
                    value: _disable,
                    child: Text(l10n.assistantDisable),
                  ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: AppAsyncView<AssistantOverview>(
              value: chat,
              onRetry: () => ref.invalidate(assistantChatProvider),
              builder: (_, AssistantOverview data) => Column(
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _content(data, busy: busy),
                      ),
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.sm,
                        AppSpacing.xl,
                        0,
                      ),
                      child: AppBanner(
                        tone: AppTone.error,
                        message: errorMessage(_error!, l10n),
                      ),
                    ),
                  if (data.ready)
                    _Composer(
                      input: _input,
                      remaining: data.remaining,
                      onSend: busy || data.remaining == 0 ? null : _send,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(AssistantOverview data, {required bool busy}) {
    final l10n = context.l10n;
    final bool started = data.messages.isNotEmpty || data.pending != null;
    return <Widget>[
      if (!data.todo.isEmpty) ...<Widget>[
        AssistantTodoList(todo: data.todo),
        AppSpacing.gapXl,
      ],
      if (!data.available)
        AppBanner(message: l10n.assistantUnavailable)
      else if (!data.enabled && data.canEnable) ...<Widget>[
        Text(l10n.assistantEnableTitle, style: context.textStyles.titleMedium),
        AppSpacing.gapSm,
        Text(
          l10n.assistantEnableMessage,
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.gapLg,
        AppButton(
          label: l10n.assistantEnable,
          onPressed: busy
              ? null
              : () => _run(() => _chat.setEnabled(enabled: true)),
        ),
      ] else if (!data.enabled)
        AppBanner(message: l10n.assistantAskOwner)
      else ...<Widget>[
        AppBanner(message: l10n.assistantNotice),
        AppSpacing.gapLg,
        if (!started && data.remaining != 0) ...<Widget>[
          Text(
            l10n.assistantEmpty,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapMd,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final String question in <String>[
                l10n.assistantIdeaPriorities,
                l10n.assistantIdeaMissingHours,
                l10n.assistantIdeaAbsences,
              ])
                ActionChip(
                  // Petit écran : réduite plutôt que coupée.
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(question),
                  ),
                  onPressed: busy ? null : () => _send(question),
                ),
            ],
          ),
        ],
      ],
      if (started) AssistantMessages(overview: data),
    ];
  }
}

/// Champ de saisie, rappel de confidentialité et messages restants.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.input,
    required this.remaining,
    required this.onSend,
  });

  /// Limite du serveur.
  static const int _maxLength = 1000;

  final TextEditingController input;
  final int? remaining;
  final void Function(String text)? onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final TextStyle? small = context.textStyles.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (remaining != 0) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: input,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: _maxLength,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.assistantHint,
                      counterText: '',
                    ),
                  ),
                ),
                AppSpacing.gapSm,
                IconButton.filled(
                  tooltip: l10n.assistantSend,
                  icon: const Icon(Icons.arrow_upward_rounded),
                  onPressed: onSend == null ? null : () => onSend!(input.text),
                ),
              ],
            ),
            AppSpacing.gapSm,
            Text(l10n.assistantPrivacy, style: small),
          ],
          if (remaining != null)
            Text(l10n.assistantRemaining(remaining!), style: small),
        ],
      ),
    );
  }
}
