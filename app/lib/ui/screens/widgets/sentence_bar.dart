import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/services/az_word_reorder.dart';
import '../../providers/sentence_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/grammar_colors.dart';

/// Proloquo2Go-style message window for sentence building.
///
/// Displays SOV-reordered token chips with Fitzgerald Key colors.
/// No base phrase dropdown — verbs are tapped from the grid like any word.
class SentenceBar extends ConsumerWidget {
  const SentenceBar({
    super.key,
    this.onSpeak,
    this.onBackspace,
    this.onClear,
    this.isSpeaking = false,
  });

  final VoidCallback? onSpeak;
  final VoidCallback? onBackspace;
  final VoidCallback? onClear;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sentenceState = ref.watch(sentenceNotifierProvider);
    final isEmpty = sentenceState.isEmpty;
    final tokens =
        sentenceState.processedResult?.orderedTokens ?? sentenceState.rawTokens;

    final tokenArea = Semantics(
      button: !isEmpty,
      label: isEmpty ? 'Söz seçin' : sentenceState.displayText,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isEmpty ? null : onSpeak,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: isEmpty
                ? const _EmptyPlaceholder()
                : _TokenList(tokens: tokens),
          ),
        ),
      ),
    );
    final actions = [
      _ActionButton(
        key: const Key('sentence_bar_speak'),
        icon: isSpeaking ? Icons.stop : Icons.volume_up,
        tooltip: isSpeaking ? 'Dayandır' : 'Səsləndir',
        onPressed: isEmpty ? null : onSpeak,
        isPrimary: true,
      ),
      const SizedBox(width: 8),
      _ActionButton(
        key: const Key('sentence_bar_backspace'),
        icon: Icons.backspace_outlined,
        tooltip: 'Son sözü sil',
        onPressed: isEmpty ? null : onBackspace,
      ),
      _ActionButton(
        key: const Key('sentence_bar_clear'),
        icon: Icons.delete_outline,
        tooltip: 'Hamısını sil',
        onPressed: isEmpty ? null : onClear,
      ),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      color: AppTheme.backgroundColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 650) {
            return Row(
              children: [
                Expanded(child: tokenArea),
                const SizedBox(width: 12),
                ...actions,
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tokenArea,
              const SizedBox(height: 6),
              Row(children: [...actions]),
            ],
          );
        },
      ),
    );
  }
}

/// Placeholder shown when no tokens are in the sentence
class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Söz seçin',
      style: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary),
    );
  }
}

/// Horizontally scrollable list of token chips
class _TokenList extends StatelessWidget {
  const _TokenList({required this.tokens});

  final List<WordToken> tokens;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tokens.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            SentenceTokenChip(text: tokens[i].text, role: tokens[i].role),
          ],
        ],
      ),
    );
  }
}

/// A single token chip with Fitzgerald Key color coding
@visibleForTesting
class SentenceTokenChip extends StatelessWidget {
  const SentenceTokenChip({super.key, required this.text, required this.role});

  final String text;
  final GrammarRole role;

  @override
  Widget build(BuildContext context) {
    final borderColor = GrammarColors.forRole(role);
    final bgColor = GrammarColors.forRole(role).withAlpha(24);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppTheme.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Action button with ≥48dp touch target
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isPrimary = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isPrimary ? 170 : AppTheme.minTouchTarget,
      height: AppTheme.minTouchTarget,
      child: isPrimary
          ? FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(
                tooltip,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            )
          : IconButton(
              icon: Icon(icon, size: 24),
              tooltip: tooltip,
              onPressed: onPressed,
              style: IconButton.styleFrom(
                backgroundColor: isPrimary
                    ? AppTheme.primaryColor
                    : Colors.transparent,
                foregroundColor: onPressed == null
                    ? AppTheme.textSecondary
                    : isPrimary
                    ? Colors.white
                    : AppTheme.textPrimary,
                disabledForegroundColor: AppTheme.textSecondary.withAlpha(100),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
    );
  }
}
