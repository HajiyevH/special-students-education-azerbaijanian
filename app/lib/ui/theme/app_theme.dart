import 'package:flutter/material.dart';

/// App theme with calm, accessible design for AAC use
class AppTheme {
  AppTheme._();

  // Brand colors - calm, non-distracting
  static const Color primaryColor = Color(0xFF4A90A4); // Calm blue
  static const Color secondaryColor = Color(0xFF7CB342); // Soft green
  static const Color backgroundColor = Color(0xFFF5F5F5); // Light gray
  static const Color surfaceColor = Colors.white;
  static const Color errorColor = Color(0xFFE57373); // Soft red

  // Text colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);

  // Card colors
  static const Color cardBackground = Colors.white;
  static const Color cardBorder = Color(0xFFE0E0E0);
  static const Color cardHighlight = Color(0xFFE3F2FD); // Light blue highlight

  // Fitzgerald Key colors for word types (part-of-speech color coding)
  // WCAG AA compliant - darker shades for better visibility
  static const Color wordTypeNoun = Color(0xFF9C7C00);      // Dark gold - nouns (was #FFD700)
  static const Color wordTypeVerb = Color(0xFF2E7D32);      // Dark green - verbs/actions
  static const Color wordTypeAdjective = Color(0xFF1565C0); // Dark blue - adjectives
  static const Color wordTypePronoun = Color(0xFF8D6E00);   // Dark amber - pronouns (was #FFB300)
  static const Color wordTypeSocial = Color(0xFFC2185B);    // Dark pink - social words
  static const Color wordTypeQuestion = Color(0xFF7B1FA2);  // Dark purple - questions
  static const Color wordTypeCore = Color(0xFFE65100);      // Burnt orange - core words (was #FF9800)

  // Light backgrounds for word type cards - muted for better contrast
  static const Color wordTypeNounBg = Color(0xFFF5F0DC);       // Cream/beige (was light yellow)
  static const Color wordTypeVerbBg = Color(0xFFE8F5E9);       // Light green
  static const Color wordTypeAdjectiveBg = Color(0xFFE3F2FD);  // Light blue
  static const Color wordTypePronounBg = Color(0xFFF5F0DC);    // Cream/beige (was light amber)
  static const Color wordTypeSocialBg = Color(0xFFFCE4EC);     // Light pink
  static const Color wordTypeQuestionBg = Color(0xFFF3E5F5);   // Light purple
  static const Color wordTypeCoreBg = Color(0xFFFBE9E7);       // Light peach (was light orange)

  // Sentence bar colors
  static const Color sentenceBarBackground = Color(0xFFE8F5E9); // Light green
  static const Color tokenChipBackground = Color(0xFFFFFFFF);

  /// Minimum touch target size for accessibility (48x48 dp)
  static const double minTouchTarget = 48.0;

  /// Default card size
  static const double cardMinSize = 80.0;

  /// Border radius for cards
  static const double cardBorderRadius = 12.0;

  /// Light theme configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        surface: surfaceColor,
        error: errorColor,
      ),
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardBorderRadius),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
