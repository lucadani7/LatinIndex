import 'localized_text.dart';

/// Geographic coordinates for the Cultural Atlas.
class GeoCoordinates {
  const GeoCoordinates({
    required this.lat,
    required this.lng,
  });

  final double lat;
  final double lng;

  factory GeoCoordinates.fromJson(Map<String, dynamic> json) {
    return GeoCoordinates(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
      };

  String formatMonospace() {
    final latDir = lat >= 0 ? 'N' : 'S';
    final lngDir = lng >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(2)}°$latDir, '
        '${lng.abs().toStringAsFixed(2)}°$lngDir';
  }
}

/// Rhythmic synthesis formula (e.g., Son Cubano + NY Jazz = Salsa).
class RhythmicDna {
  const RhythmicDna({
    required this.ingredients,
    required this.formula,
  });

  final List<LocalizedText> ingredients;
  final LocalizedText formula;

  factory RhythmicDna.fromJson(Map<String, dynamic> json) {
    final rawIngredients = json['ingredients'] as List<dynamic>? ?? const [];
    return RhythmicDna(
      ingredients: rawIngredients
          .map((item) => LocalizedText.fromJson(item as Map<String, dynamic>))
          .toList(),
      formula: LocalizedText.fromJson(
        json['formula'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'formula': formula.toJson(),
      };
}

/// Visual beat counter definition for the Rhythm Laboratory.
class BeatPattern {
  const BeatPattern({
    required this.steps,
    required this.label,
    required this.accents,
    required this.pauseBeats,
  });

  final int steps;
  final String label;
  final List<int> accents;
  final List<int> pauseBeats;

  factory BeatPattern.fromJson(Map<String, dynamic> json) {
    return BeatPattern(
      steps: json['steps'] as int,
      label: json['label'] as String,
      accents: (json['accents'] as List<dynamic>).cast<int>(),
      pauseBeats: (json['pauseBeats'] as List<dynamic>).cast<int>(),
    );
  }

  Map<String, dynamic> toJson() => {
        'steps': steps,
        'label': label,
        'accents': accents,
        'pauseBeats': pauseBeats,
      };
}

/// Interactive instrument card metadata inside a subgenre's rhythmic anatomy.
class SubgenreInstrument {
  const SubgenreInstrument({
    required this.id,
    required this.name,
    required this.role,
    required this.isCore,
  });

  final String id;
  final LocalizedText name;
  final LocalizedText role;
  final bool isCore;

  factory SubgenreInstrument.fromJson(Map<String, dynamic> json) {
    return SubgenreInstrument(
      id: json['id'] as String,
      name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
      role: LocalizedText.fromJson(json['role'] as Map<String, dynamic>),
      isCore: json['isCore'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name.toJson(),
        'role': role.toJson(),
        'isCore': isCore,
      };
}

/// Represents a Latin music subgenre in the Cultural Atlas and Rhythm Lab.
class Subgenre {
  const Subgenre({
    required this.id,
    required this.name,
    required this.region,
    required this.regionLabel,
    required this.originCountry,
    required this.originCity,
    required this.coordinates,
    required this.originDecade,
    required this.eraSpan,
    required this.bpmMin,
    required this.bpmMax,
    required this.bpmDefault,
    required this.timeSignature,
    required this.rhythmicDna,
    required this.beatPattern,
    required this.rhythmicFeel,
    required this.culturalContext,
    required this.instruments,
    required this.featuredArtistIds,
  });

  final String id;
  final LocalizedText name;
  final String region;
  final LocalizedText regionLabel;
  final LocalizedText originCountry;
  final String originCity;
  final GeoCoordinates coordinates;
  final int originDecade;
  final String eraSpan;
  final int bpmMin;
  final int bpmMax;
  final int bpmDefault;
  final String timeSignature;
  final RhythmicDna rhythmicDna;
  final BeatPattern beatPattern;
  final LocalizedText rhythmicFeel;
  final LocalizedText culturalContext;
  final List<SubgenreInstrument> instruments;
  final List<String> featuredArtistIds;

  factory Subgenre.fromJson(Map<String, dynamic> json) {
    final rawInstruments = json['instruments'] as List<dynamic>? ?? const [];
    return Subgenre(
      id: json['id'] as String,
      name: LocalizedText.fromJson(json['name'] as Map<String, dynamic>),
      region: json['region'] as String,
      regionLabel:
          LocalizedText.fromJson(json['regionLabel'] as Map<String, dynamic>),
      originCountry:
          LocalizedText.fromJson(json['originCountry'] as Map<String, dynamic>),
      originCity: json['originCity'] as String,
      coordinates:
          GeoCoordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
      originDecade: json['originDecade'] as int,
      eraSpan: json['eraSpan'] as String,
      bpmMin: json['bpmMin'] as int,
      bpmMax: json['bpmMax'] as int,
      bpmDefault: json['bpmDefault'] as int,
      timeSignature: json['timeSignature'] as String,
      rhythmicDna:
          RhythmicDna.fromJson(json['rhythmicDna'] as Map<String, dynamic>),
      beatPattern:
          BeatPattern.fromJson(json['beatPattern'] as Map<String, dynamic>),
      rhythmicFeel:
          LocalizedText.fromJson(json['rhythmicFeel'] as Map<String, dynamic>),
      culturalContext: LocalizedText.fromJson(
        json['culturalContext'] as Map<String, dynamic>,
      ),
      instruments: rawInstruments
          .map((e) => SubgenreInstrument.fromJson(e as Map<String, dynamic>))
          .toList(),
      featuredArtistIds:
          (json['featuredArtistIds'] as List<dynamic>? ?? const [])
              .cast<String>(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name.toJson(),
        'region': region,
        'regionLabel': regionLabel.toJson(),
        'originCountry': originCountry.toJson(),
        'originCity': originCity,
        'coordinates': coordinates.toJson(),
        'originDecade': originDecade,
        'eraSpan': eraSpan,
        'bpmMin': bpmMin,
        'bpmMax': bpmMax,
        'bpmDefault': bpmDefault,
        'timeSignature': timeSignature,
        'rhythmicDna': rhythmicDna.toJson(),
        'beatPattern': beatPattern.toJson(),
        'rhythmicFeel': rhythmicFeel.toJson(),
        'culturalContext': culturalContext.toJson(),
        'instruments': instruments.map((e) => e.toJson()).toList(),
        'featuredArtistIds': featuredArtistIds,
      };
}
