import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/artist.dart';
import '../models/subgenre.dart';

/// Immutable snapshot of the offline-first LatinIndex cultural catalog.
class CatalogData {
  const CatalogData({
    required this.subgenres,
    required this.artists,
  });

  final List<Subgenre> subgenres;
  final List<Artist> artists;

  Subgenre? subgenreById(String id) {
    for (final s in subgenres) {
      if (s.id == id) return s;
    }
    return null;
  }

  Artist? artistById(String id) {
    for (final a in artists) {
      if (a.id == id) return a;
    }
    return null;
  }

  List<Artist> artistsForSubgenre(String subgenreId) {
    return artists.where((a) => a.subgenreIds.contains(subgenreId)).toList();
  }
}

/// Loads static multi-language subgenres and artists from local JSON assets.
class CatalogRepository {
  CatalogRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  CatalogData? _cache;

  Future<CatalogData> loadCatalog() async {
    if (_cache != null) return _cache!;

    final results = await Future.wait([
      _bundle.loadString('assets/data/subgenres.json'),
      _bundle.loadString('assets/data/artists.json'),
    ]);

    final subgenresJson = jsonDecode(results[0]) as List<dynamic>;
    final artistsJson = jsonDecode(results[1]) as List<dynamic>;

    final subgenres = subgenresJson
        .map((e) => Subgenre.fromJson(e as Map<String, dynamic>))
        .toList();
    final artists = artistsJson
        .map((e) => Artist.fromJson(e as Map<String, dynamic>))
        .toList();

    _cache = CatalogData(subgenres: subgenres, artists: artists);
    return _cache!;
  }
}
