import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_radius.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/features/assistant/domain/assistant_models.dart';

/// Conversation, du plus ancien message au plus récent.
class AssistantMessages extends StatelessWidget {
  const AssistantMessages({required this.overview, super.key});

  final AssistantOverview overview;

  @override
  Widget build(BuildContext context) {
    final String? pending = overview.pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final AssistantMessage m in overview.messages)
          _Bubble(mine: m.mine, text: m.text),
        if (pending != null) ...<Widget>[
          _Bubble(mine: true, text: pending),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
                AppSpacing.gapSm,
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      context.l10n.assistantThinking,
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.mine, required this.text});

  final bool mine;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = context.colors;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: mine ? c.primary : c.secondaryContainer,
          borderRadius: AppRadius.lgAll,
        ),
        // Sélectionnable : un message préparé par Jobe se copie.
        child: SelectableText(
          text,
          style: context.textStyles.bodyMedium?.copyWith(
            color: mine ? c.onPrimary : c.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}
