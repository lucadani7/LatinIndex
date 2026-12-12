import 'localized_text.dart';

/// Represents a curated essential track whose 30s preview is fetched
/// dynamically on-demand via the iTunes Search API.
class EssentialTrack {
  const EssentialTrack({
    required this.title,
    required this.year,
    required this.itunesSearchQuery,
    required this.externalQuery,
    required this.note,
  });

  final String title;
  final int year;
  final String itunesSearchQuery;
  final String externalQuery;
  final LocalizedText note;

  factory EssentialTrack.fromJson(Map<String, dynamic> json) {
    return EssentialTrack(
      title: json['title'] as String,
      year: json['year'] as int,
      itunesSearchQuery: json['itunesSearchQuery'] as String,
      externalQuery: json['externalQuery'] as String,
      note: LocalizedText.fromJson(json['note'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'year': year,
        'itunesSearchQuery': itunesSearchQuery,
        'externalQuery': externalQuery,
        'note': note.toJson(),
      };
}

/// Represents a curated iconic artist profile in LatinIndex.
class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.originCountry,
    required this.originCity,
    required this.activeYears,
    required this.subgenreIds,
    required this.editorialSummary,
    required this.essentialTracks,
  });

  final String id;
  final String name;
  final LocalizedText originCountry;
  final String originCity;
  final String activeYears;
  final List<String> subgenreIds;
  final LocalizedText editorialSummary;
  final List<EssentialTrack> essentialTracks;

  factory Artist.fromJson(Map<String, dynamic> json) {
    final rawTracks = json['essentialTracks'] as List<dynamic>? ?? const [];
    return Artist(
      id: json['id'] as String,
      name: json['name'] as String,
      originCountry:
          LocalizedText.fromJson(json['originCountry'] as Map<String, dynamic>),
      originCity: json['originCity'] as String,
      activeYears: json['activeYears'] as String,
      subgenreIds:
          (json['subgenreIds'] as List<dynamic>? ?? const []).cast<String>(),
      editorialSummary: LocalizedText.fromJson(
        json['editorialSummary'] as Map<String, dynamic>,
      ),
      essentialTracks: rawTracks
          .map((e) => EssentialTrack.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'originCountry': originCountry.toJson(),
        'originCity': originCity,
        'activeYears': activeYears,
        'subgenreIds': subgenreIds,
        'editorialSummary': editorialSummary.toJson(),
        'essentialTracks': essentialTracks.map((e) => e.toJson()).toList(),
      };
}
