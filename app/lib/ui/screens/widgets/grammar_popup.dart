import 'package:flutter/material.dart';

import '../../../domain/entities/grammar_variation.dart';
import '../../theme/app_theme.dart';

/// Azerbaijani labels for grammar types
String grammarTypeLabel(GrammarType type) {
  switch (type) {
    case GrammarType.tense:
      return 'Zaman';
    case GrammarType.case_:
      return 'Hal';
    case GrammarType.plural:
      return 'Cəm';
    case GrammarType.possessive:
      return 'Yiyəlik';
    case GrammarType.person:
      return 'Şəxs';
    case GrammarType.negative:
      return 'İnkar';
    case GrammarType.imperative:
      return 'Əmr';
  }
}

/// Shows grammar variations for a word.
/// Triggered by long-press on a CardTile.
class GrammarPopup extends StatelessWidget {
  final String wordLabel;
  final List<GrammarVariation> variations;
  final void Function(GrammarVariation variation)? onSelect;
  final void Function(GrammarVariation variation)? onPreview;

  const GrammarPopup({
    super.key,
    required this.wordLabel,
    required this.variations,
    this.onSelect,
    this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            const Divider(height: 1),
            if (variations.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Variasiya yoxdur',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: variations.length,
                  itemBuilder: (context, index) =>
                      _buildVariationTile(context, variations[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              wordLabel,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            tooltip: 'Bağla',
          ),
        ],
      ),
    );
  }

  Widget _buildVariationTile(BuildContext context, GrammarVariation variation) {
    return InkWell(
      onTap: () => onSelect?.call(variation),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTheme.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: AppTheme.minTouchTarget,
                height: AppTheme.minTouchTarget,
                child: IconButton(
                  onPressed: () => onPreview?.call(variation),
                  icon: const Icon(Icons.play_arrow, size: 24),
                  tooltip: 'Dinlə',
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  variation.form,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                variation.label.isNotEmpty
                    ? variation.label
                    : grammarTypeLabel(variation.type),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Show grammar popup as a modal bottom sheet
Future<GrammarVariation?> showGrammarPopup({
  required BuildContext context,
  required String wordLabel,
  required List<GrammarVariation> variations,
  void Function(GrammarVariation)? onPreview,
}) {
  return showModalBottomSheet<GrammarVariation>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => GrammarPopup(
      wordLabel: wordLabel,
      variations: variations,
      onSelect: (v) => Navigator.of(context).pop(v),
      onPreview: onPreview,
    ),
  );
}
