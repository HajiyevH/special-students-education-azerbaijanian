import 'package:flutter/material.dart';

/// Word types following Fitzgerald Key color-coding system
/// Used for visual grammar support in AAC communication
enum WordType {
  /// Nouns - people, places, things (Yellow)
  noun,

  /// Verbs/Actions (Green)
  verb,

  /// Adjectives/Descriptors (Blue)
  adjective,

  /// Pronouns (Yellow/Orange)
  pronoun,

  /// Social words - greetings, responses (Pink/Orange)
  social,

  /// Question words (Purple)
  question,

  /// Core vocabulary - high-frequency words always visible
  core,
}

/// Extension for Fitzgerald Key color coding
/// WCAG AA compliant - darker shades for better visibility
extension WordTypeColors on WordType {
  /// Get the Fitzgerald Key color for this word type
  Color get color {
    switch (this) {
      case WordType.noun:
        return const Color(0xFF9C7C00); // Dark gold (was #FFD700)
      case WordType.verb:
        return const Color(0xFF2E7D32); // Dark green
      case WordType.adjective:
        return const Color(0xFF1565C0); // Dark blue
      case WordType.pronoun:
        return const Color(0xFF8D6E00); // Dark amber (was #FFB300)
      case WordType.social:
        return const Color(0xFFC2185B); // Dark pink
      case WordType.question:
        return const Color(0xFF7B1FA2); // Dark purple
      case WordType.core:
        return const Color(0xFFE65100); // Burnt orange (was #FF9800)
    }
  }

  /// Get the light background color for cards - muted for better contrast
  Color get backgroundColor {
    switch (this) {
      case WordType.noun:
        return const Color(0xFFF5F0DC); // Cream/beige (was light yellow)
      case WordType.verb:
        return const Color(0xFFE8F5E9); // Light green
      case WordType.adjective:
        return const Color(0xFFE3F2FD); // Light blue
      case WordType.pronoun:
        return const Color(0xFFF5F0DC); // Cream/beige (was light amber)
      case WordType.social:
        return const Color(0xFFFCE4EC); // Light pink
      case WordType.question:
        return const Color(0xFFF3E5F5); // Light purple
      case WordType.core:
        return const Color(0xFFFBE9E7); // Light peach (was light orange)
    }
  }

  /// Get the border color for cards
  Color get borderColor {
    return color.withValues(alpha: 0.7);
  }

  /// Get the Azerbaijani label for this word type
  String get labelAz {
    switch (this) {
      case WordType.noun:
        return 'İsim';
      case WordType.verb:
        return 'Feil';
      case WordType.adjective:
        return 'Sifət';
      case WordType.pronoun:
        return 'Əvəzlik';
      case WordType.social:
        return 'Sosial';
      case WordType.question:
        return 'Sual';
      case WordType.core:
        return 'Əsas';
    }
  }

  /// Parse word type from string
  static WordType fromString(String? value) {
    if (value == null || value.isEmpty) return WordType.noun;
    return WordType.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => WordType.noun,
    );
  }
}
