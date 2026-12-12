import 'dart:convert';

import 'package:http/http.dart' as http;

/// Metadata resolved on-demand from the public iTunes Search API.
class ItunesTrackMatch {
  const ItunesTrackMatch({
    required this.previewUrl,
    required this.artworkUrl,
    required this.trackViewUrl,
    required this.trackName,
    required this.artistName,
  });

  final String previewUrl;
  final String? artworkUrl;
  final String? trackViewUrl;
  final String trackName;
  final String artistName;
}

/// Queries the public iTunes Search API dynamically for 30s previews & artwork,
/// avoiding hardcoded expiring preview URLs.
class ItunesSearchService {
  ItunesSearchService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Map<String, ItunesTrackMatch?> _sessionCache = {};

  Future<ItunesTrackMatch?> fetchTrackPreview(String query) async {
    if (_sessionCache.containsKey(query)) {
      return _sessionCache[query];
    }

    final uri = Uri.https('itunes.apple.com', '/search', {
      'term': query,
      'entity': 'song',
      'limit': '1',
    });

    try {
      final response = await _client.get(uri).timeout(
            const Duration(seconds: 10),
          );
      if (response.statusCode != 200) {
        return null;
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final results = payload['results'] as List<dynamic>? ?? const [];
      for (final raw in results) {
        final item = raw as Map<String, dynamic>;
        final preview = item['previewUrl'] as String?;
        if (preview != null && preview.isNotEmpty) {
          final rawArt = item['artworkUrl100'] as String?;
          final highResArt = rawArt?.replaceFirst('100x100bb', '600x600bb');
          final match = ItunesTrackMatch(
            previewUrl: preview,
            artworkUrl: highResArt,
            trackViewUrl: item['trackViewUrl'] as String?,
            trackName: item['trackName'] as String? ?? query,
            artistName: item['artistName'] as String? ?? '',
          );
          _sessionCache[query] = match;
          return match;
        }
      }
    } catch (_) {
      return null;
    }

    _sessionCache[query] = null;
    return null;
  }

  /// Builds a universal Songlink URL when an Apple Music track URL is known,
  /// otherwise falls back to an Apple Music search URL.
  static Uri buildSonglinkOrSearchUri({
    required String externalQuery,
    String? appleMusicTrackUrl,
  }) {
    if (appleMusicTrackUrl != null && appleMusicTrackUrl.isNotEmpty) {
      return Uri.parse(
        'https://song.link/${Uri.encodeComponent(appleMusicTrackUrl)}',
      );
    }
    return buildAppleMusicSearchUri(externalQuery);
  }

  static Uri buildAppleMusicSearchUri(String query) {
    return Uri.https('music.apple.com', '/search', {'term': query});
  }

  static Uri buildYouTubeSearchUri(String query) {
    return Uri.https('www.youtube.com', '/results', {'search_query': query});
  }
}
