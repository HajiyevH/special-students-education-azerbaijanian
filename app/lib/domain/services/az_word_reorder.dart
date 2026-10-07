import '../entities/grammar_variation.dart';
import 'az_suffix_engine.dart';
export '../entities/grammar_variation.dart' show GrammarRole;

/// A word token with its text, grammar role, and optional metadata.
class WordToken {
  final String text;
  final GrammarRole role;
  final String? audioUri;
  final String? modifies; // for adjectives: ID/text of the noun they modify
  final String? adjectiveRoot;
  final String? verbRoot;
  // Case government also applies to explicitly selected verb tenses.
  final String? verbCaseRoot;
  // Only bare noun cards carry this; explicit case choices stay untouched.
  final String? nounRoot;
  final PersonType? subjectPerson;
  final Map<String, String> formAudioUris;
  final bool requiresExactAudio;

  const WordToken({
    required this.text,
    required this.role,
    this.audioUri,
    this.modifies,
    this.adjectiveRoot,
    this.verbRoot,
    this.verbCaseRoot,
    this.nounRoot,
    this.subjectPerson,
    this.formAudioUris = const {},
    this.requiresExactAudio = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordToken &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          role == other.role &&
          audioUri == other.audioUri &&
          modifies == other.modifies &&
          adjectiveRoot == other.adjectiveRoot &&
          verbRoot == other.verbRoot &&
          verbCaseRoot == other.verbCaseRoot &&
          nounRoot == other.nounRoot &&
          subjectPerson == other.subjectPerson &&
          requiresExactAudio == other.requiresExactAudio &&
          identical(formAudioUris, other.formAudioUris);

  @override
  int get hashCode => Object.hash(
    text,
    role,
    audioUri,
    modifies,
    adjectiveRoot,
    verbRoot,
    verbCaseRoot,
    nounRoot,
    subjectPerson,
    requiresExactAudio,
    formAudioUris,
  );

  @override
  String toString() => 'WordToken($text, ${role.name})';
}

/// Reorders word tokens into proper Azerbaijani SOV word order.
///
/// Position hierarchy:
/// 1. Subject (Kim?)
/// 2. Adverb (Nə vaxt? Necə?)
/// 3. Indirect Object (Kimə?)
/// 4. Direct Object (Nəyi?)
/// 5. Question word (near verb)
/// 6. Negation (just before verb)
/// 7. Verb (ALWAYS LAST)
///
/// Modifiers (adjectives) stay immediately before the noun they modify.
class AzWordReorder {
  /// Reorders a list of word tokens into proper Azerbaijani SOV order.
  List<WordToken> reorder(List<WordToken> tokens) {
    if (tokens.length <= 1) return List.of(tokens);

    // Separate modifiers that are attached to nouns
    final modifiers = <WordToken>[];
    final subjects = <WordToken>[];
    final adverbs = <WordToken>[];
    final indirectObjects = <WordToken>[];
    final directObjects = <WordToken>[];
    final questions = <WordToken>[];
    final negations = <WordToken>[];
    final verbs = <WordToken>[];

    for (final token in tokens) {
      switch (token.role) {
        case GrammarRole.modifier:
          modifiers.add(token);
        case GrammarRole.subject:
          subjects.add(token);
        case GrammarRole.adverb:
          adverbs.add(token);
        case GrammarRole.indirectObject:
          indirectObjects.add(token);
        case GrammarRole.directObject:
          directObjects.add(token);
        case GrammarRole.question:
          questions.add(token);
        case GrammarRole.negation:
          negations.add(token);
        case GrammarRole.verb:
          verbs.add(token);
        case GrammarRole.social:
          // Social words (greetings) treated like standalone direct objects
          directObjects.add(token);
      }
    }

    final result = <WordToken>[];

    // 1. Subjects first
    result.addAll(subjects);

    // 2. Adverbs
    result.addAll(adverbs);

    // 3. Indirect objects (with their modifiers)
    for (final obj in indirectObjects) {
      _addWithModifiers(
        result,
        obj,
        modifiers,
        allowUnbound: directObjects.isEmpty,
      );
    }

    // 4. Direct objects (with their modifiers)
    for (final obj in directObjects) {
      _addWithModifiers(result, obj, modifiers, allowUnbound: true);
    }

    // 5. Question words (near verb, just before negation and verb)
    result.addAll(questions);

    // 6. Negation (just before verb)
    result.addAll(negations);

    // 7. Remaining modifiers not attached to any noun
    result.addAll(modifiers);

    // 8. Verbs always last (if multiple, maintain original order)
    result.addAll(verbs);

    return result;
  }

  /// Inserts modifiers that target [noun] immediately before it, then adds
  /// the noun itself. Matched modifiers are removed from [modifiers].
  void _addWithModifiers(
    List<WordToken> result,
    WordToken noun,
    List<WordToken> modifiers, {
    bool allowUnbound = false,
  }) {
    final matched = <WordToken>[];
    final remaining = <WordToken>[];

    for (final m in modifiers) {
      if ((m.modifies == null && allowUnbound) || m.modifies == noun.text) {
        matched.add(m);
      } else {
        remaining.add(m);
      }
    }

    result.addAll(matched);
    result.add(noun);

    modifiers
      ..clear()
      ..addAll(remaining);
  }
}
