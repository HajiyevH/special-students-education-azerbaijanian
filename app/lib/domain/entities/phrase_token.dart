/// Token type for phrase building
enum PhraseTokenType {
  /// Base phrase token (İstəyirəm, Mənə kömək et)
  base,

  /// Card-derived token
  card,
}

/// Represents a token in the phrase builder sentence bar
class PhraseToken {
  final PhraseTokenType type;
  final String displayText;
  final String? audioUri;

  const PhraseToken({
    required this.type,
    required this.displayText,
    this.audioUri,
  });

  /// Create a base phrase token
  factory PhraseToken.base({
    required String text,
    required String audioUri,
  }) {
    return PhraseToken(
      type: PhraseTokenType.base,
      displayText: text,
      audioUri: audioUri,
    );
  }

  /// Create a card-derived token
  factory PhraseToken.fromCard({
    required String label,
    String? audioUri,
  }) {
    return PhraseToken(
      type: PhraseTokenType.card,
      displayText: label,
      audioUri: audioUri,
    );
  }

  /// Check if this token has audio available
  bool get hasAudio => audioUri != null && audioUri!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhraseToken &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          displayText == other.displayText &&
          audioUri == other.audioUri;

  @override
  int get hashCode => type.hashCode ^ displayText.hashCode ^ audioUri.hashCode;

  @override
  String toString() =>
      'PhraseToken(type: $type, displayText: $displayText, hasAudio: $hasAudio)';
}
