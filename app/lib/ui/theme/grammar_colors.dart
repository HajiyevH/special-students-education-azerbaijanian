import 'package:flutter/material.dart';
import '../../domain/entities/grammar_variation.dart';

/// Fitzgerald Key colors shared by the board and sentence window.
class GrammarColors {
  static Color forRole(GrammarRole role) => switch (role) {
    GrammarRole.directObject => const Color(0xFFFFA000),
    GrammarRole.verb => const Color(0xFF4CAF50),
    GrammarRole.modifier => const Color(0xFF2196F3),
    GrammarRole.subject => const Color(0xFFFBC02D),
    GrammarRole.social => const Color(0xFFE91E63),
    GrammarRole.question => const Color(0xFF9C27B0),
    GrammarRole.adverb => const Color(0xFF00897B),
    GrammarRole.negation => const Color(0xFFE57373),
    GrammarRole.indirectObject => const Color(0xFFFF8A65),
  };
}
