/// Represents a localized string across all 12 supported app languages:
/// `en`, `es`, `pt`, `ro`, `fr`, `de`, `it`, `ru`, `uk`, `tr`, `hu`, and `nb`.
class LocalizedText {
  const LocalizedText(this.translations);

  final Map<String, String> translations;

  String get ro => translations['ro'] ?? '';
  String get en => translations['en'] ?? '';
  String get es => translations['es'] ?? '';
  String get pt => translations['pt'] ?? '';
  String get fr => translations['fr'] ?? '';
  String get de => translations['de'] ?? '';
  String get it => translations['it'] ?? '';
  String get ru => translations['ru'] ?? '';
  String get uk => translations['uk'] ?? '';
  String get tr => translations['tr'] ?? '';
  String get hu => translations['hu'] ?? '';
  String get nb => translations['nb'] ?? '';

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    final map = <String, String>{};
    for (final entry in json.entries) {
      if (entry.value is String) {
        map[entry.key.toLowerCase()] = entry.value as String;
      }
    }
    return LocalizedText(Map.unmodifiable(map));
  }

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(translations);

  /// Returns the translation matching [languageCode], falling back to English.
  String resolve(String languageCode) {
    final code = languageCode.toLowerCase();
    final value = translations[code];
    if (value != null && value.isNotEmpty) {
      return value;
    }
    return translations['en'] ?? '';
  }
}