import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/card.dart';
import '../../../domain/entities/word_type.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive_utils.dart';

/// Core Word Bar - always-visible essential vocabulary
/// 
/// Displays 12 high-frequency core words in a 2x6 grid that is always
/// accessible regardless of which category is selected. This solves the
/// cross-category sentence building problem in AAC.
/// 
/// Based on Core Vocabulary research (Banajee et al., 2003) and
/// Fitzgerald Key color-coding system.
class CoreWordBar extends ConsumerWidget {
  final void Function(AacCard card)? onWordTap;
  final bool compact;

  const CoreWordBar({
    super.key,
    this.onWordTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coreWordsAsync = ref.watch(coreWordsProvider);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: compact ? 4 : 8,
      ),
      decoration: const BoxDecoration(
        // Removed distracting yellow/orange strip - now subtle gray
        color: Color(0xFFFAFAFA),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.cardBorder,
            width: 1,
          ),
        ),
      ),
      child: coreWordsAsync.when(
        data: (coreWords) => _buildCoreWordsGrid(context, coreWords),
        loading: () => const SizedBox(
          height: 80,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => SizedBox(
          height: 80,
          child: Center(
            child: Text(
              'Əsas sözlər yüklənə bilmədi',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoreWordsGrid(BuildContext context, List<AacCard> coreWords) {
    if (coreWords.isEmpty) {
      return const SizedBox(height: 40);
    }

    // Use responsive column count for tablets
    final int crossAxisCount = ResponsiveUtils.getCoreWordBarColumns(context);

    return SizedBox(
      height: compact ? 72 : 88,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: compact ? 0.7 : 0.6,
        ),
        itemCount: coreWords.length,
        itemBuilder: (context, index) {
          final card = coreWords[index];
          return _CoreWordTile(
            card: card,
            compact: compact,
            onTap: () => onWordTap?.call(card),
          );
        },
      ),
    );
  }
}

/// Individual core word tile with Fitzgerald Key color coding
class _CoreWordTile extends StatefulWidget {
  final AacCard card;
  final VoidCallback? onTap;
  final bool compact;

  const _CoreWordTile({
    required this.card,
    this.onTap,
    this.compact = false,
  });

  @override
  State<_CoreWordTile> createState() => _CoreWordTileState();
}

class _CoreWordTileState extends State<_CoreWordTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 1.0, end: 3.0).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _tapController.forward(from: 0.0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final wordType = widget.card.wordType;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                color: wordType.backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: wordType.borderColor,
                  width: _glowAnimation.value,
                ),
                boxShadow: [
                  BoxShadow(
                    color: wordType.color.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: EdgeInsets.all(widget.compact ? 2 : 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon or first letter as fallback
                  Expanded(
                    flex: 2,
                    child: _buildWordIcon(),
                  ),
                  // Label
                  Expanded(
                    flex: 1,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.card.labelAz,
                        style: TextStyle(
                          fontSize: widget.compact ? 10 : 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWordIcon() {
    final card = widget.card;

    // If card has an image, use it
    if (card.hasImage && card.imageUri != null) {
      final uri = card.imageUri!;
      if (uri.startsWith('asset://')) {
        final assetPath = uri.replaceFirst('asset://', 'assets/');
        return Image.asset(
          assetPath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) => _buildLetterIcon(),
        );
      } else if (uri.startsWith('file://')) {
        final filePath = uri.replaceFirst('file://', '');
        return Image.file(
          File(filePath),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) => _buildLetterIcon(),
        );
      }
    }

    return _buildLetterIcon();
  }

  Widget _buildLetterIcon() {
    final firstLetter = widget.card.labelAz.isNotEmpty
        ? widget.card.labelAz[0].toUpperCase()
        : '?';
    final wordType = widget.card.wordType;

    return Center(
      child: Container(
        width: widget.compact ? 24 : 32,
        height: widget.compact ? 24 : 32,
        decoration: BoxDecoration(
          color: wordType.color.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            firstLetter,
            style: TextStyle(
              fontSize: widget.compact ? 14 : 18,
              fontWeight: FontWeight.bold,
              color: wordType.color,
            ),
          ),
        ),
      ),
    );
  }
}
