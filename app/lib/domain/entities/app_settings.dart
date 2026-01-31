/// Application settings entity
class AppSettings {
  final int gridSize;
  final bool animationsEnabled;
  final String languageMode;
  final String basePhrase1Text;
  final String basePhrase1AudioUri;
  final String basePhrase2Text;
  final String basePhrase2AudioUri;

  const AppSettings({
    this.gridSize = 12,
    this.animationsEnabled = true,
    this.languageMode = 'az',
    this.basePhrase1Text = 'İstəyirəm',
    this.basePhrase1AudioUri = 'asset://audio/isteyirem.m4a',
    this.basePhrase2Text = 'Mənə kömək et',
    this.basePhrase2AudioUri = 'asset://audio/mene_komek_et.m4a',
  });

  /// Default settings for first run
  static const AppSettings defaults = AppSettings();

  AppSettings copyWith({
    int? gridSize,
    bool? animationsEnabled,
    String? languageMode,
    String? basePhrase1Text,
    String? basePhrase1AudioUri,
    String? basePhrase2Text,
    String? basePhrase2AudioUri,
  }) {
    return AppSettings(
      gridSize: gridSize ?? this.gridSize,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      languageMode: languageMode ?? this.languageMode,
      basePhrase1Text: basePhrase1Text ?? this.basePhrase1Text,
      basePhrase1AudioUri: basePhrase1AudioUri ?? this.basePhrase1AudioUri,
      basePhrase2Text: basePhrase2Text ?? this.basePhrase2Text,
      basePhrase2AudioUri: basePhrase2AudioUri ?? this.basePhrase2AudioUri,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          gridSize == other.gridSize &&
          animationsEnabled == other.animationsEnabled &&
          languageMode == other.languageMode;

  @override
  int get hashCode =>
      gridSize.hashCode ^ animationsEnabled.hashCode ^ languageMode.hashCode;
}
