/// Represents a localized string across the four supported app languages:
/// Romanian (`ro`), English (`en`), Spanish (`es`), and Portuguese (`pt`).
class LocalizedText {
  const LocalizedText({
    required this.ro,
    required this.en,
    required this.es,
    required this.pt,
  });

  final String ro;
  final String en;
  final String es;
  final String pt;

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    return LocalizedText(
      ro: json['ro'] as String? ?? '',
      en: json['en'] as String? ?? '',
      es: json['es'] as String? ?? '',
      pt: json['pt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'ro': ro,
        'en': en,
        'es': es,
        'pt': pt,
      };

  /// Returns the translation matching [languageCode], falling back to English.
  String resolve(String languageCode) {
    switch (languageCode.toLowerCase()) {
      case 'ro':
        return ro.isNotEmpty ? ro : en;
      case 'es':
        return es.isNotEmpty ? es : en;
      case 'pt':
        return pt.isNotEmpty ? pt : en;
      case 'en':
      default:
        return en;
    }
  }
}
