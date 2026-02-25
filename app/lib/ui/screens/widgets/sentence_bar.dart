import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/services/az_word_reorder.dart';
import '../../providers/sentence_provider.dart';
import '../../theme/app_theme.dart';

/// Fitzgerald Key colors for word-type color coding on token chips
class _FitzgeraldKey {
  static const Color directObject = Color(0xFFFFA000); // Gold - nouns
  static const Color verb = Color(0xFF4CAF50); // Green
  static const Color modifier = Color(0xFF2196F3); // Blue
  static const Color subject = Color(0xFFFBC02D); // Yellow
  static const Color social = Color(0xFFE91E63); // Pink
  static const Color question = Color(0xFF9C27B0); // Purple
  static const Color adverb = Color(0xFF00897B); // Teal
  static const Color negation = Color(0xFFE57373); // Soft red
  static const Color indirectObject = Color(0xFFFF8A65); // Light orange
  static Color forRole(GrammarRole role) {
    switch (role) {
      case GrammarRole.directObject:
        return directObject;
      case GrammarRole.verb:
        return verb;
      case GrammarRole.modifier:
        return modifier;
      case GrammarRole.subject:
        return subject;
      case GrammarRole.social:
        return social;
      case GrammarRole.question:
        return question;
      case GrammarRole.adverb:
        return adverb;
      case GrammarRole.negation:
        return negation;
      case GrammarRole.indirectObject:
        return indirectObject;
    }
  }

  /// Light background tint for a given role
  static Color backgroundForRole(GrammarRole role) {
    return forRole(role).withAlpha(30);
  }
}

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
  });

  final VoidCallback? onSpeak;
  final VoidCallback? onBackspace;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sentenceState = ref.watch(sentenceNotifierProvider);
    final isEmpty = sentenceState.isEmpty;
    final tokens = sentenceState.processedResult?.orderedTokens ??
        sentenceState.rawTokens;

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.sentenceBarBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Token area (tappable to speak)
          Expanded(
            child: GestureDetector(
              onTap: isEmpty ? null : onSpeak,
              behavior: HitTestBehavior.opaque,
              child: isEmpty
                  ? const _EmptyPlaceholder()
                  : _TokenList(tokens: tokens),
            ),
          ),
          const SizedBox(width: 8),
          // Action buttons
          _ActionButton(
            key: const Key('sentence_bar_speak'),
            icon: Icons.volume_up,
            tooltip: 'Danış',
            onPressed: isEmpty ? null : onSpeak,
            isPrimary: true,
          ),
          const SizedBox(width: 4),
          _ActionButton(
            key: const Key('sentence_bar_backspace'),
            icon: Icons.backspace_outlined,
            tooltip: 'Sil',
            onPressed: isEmpty ? null : onBackspace,
          ),
          const SizedBox(width: 4),
          _ActionButton(
            key: const Key('sentence_bar_clear'),
            icon: Icons.delete_outline,
            tooltip: 'Təmizlə',
            onPressed: isEmpty ? null : onClear,
          ),
        ],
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
      'Sözləri seçin...',
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.textSecondary,
            fontStyle: FontStyle.italic,
          ),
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
            SentenceTokenChip(
              text: tokens[i].text,
              role: tokens[i].role,
            ),
          ],
        ],
      ),
    );
  }
}

/// A single token chip with Fitzgerald Key color coding
@visibleForTesting
class SentenceTokenChip extends StatelessWidget {
  const SentenceTokenChip({
    super.key,
    required this.text,
    required this.role,
  });

  final String text;
  final GrammarRole role;

  @override
  Widget build(BuildContext context) {
    final borderColor = _FitzgeraldKey.forRole(role);
    final bgColor = _FitzgeraldKey.backgroundForRole(role);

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
      width: AppTheme.minTouchTarget,
      height: AppTheme.minTouchTarget,
      child: IconButton(
        icon: Icon(icon, size: 24),
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor:
              isPrimary ? AppTheme.primaryColor : Colors.transparent,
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
