import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latinindex/models/artist.dart';
import 'package:latinindex/models/localized_text.dart';
import 'package:latinindex/models/subgenre.dart';

void _expectAllLocalesNonEmpty(LocalizedText text, String context) {
  const locales = ['ro', 'en', 'es', 'pt', 'fr', 'de', 'it', 'ru', 'uk', 'tr', 'hu', 'nb'];
  for (final code in locales) {
    expect(text.resolve(code).trim(), isNotEmpty, reason: '$context missing $code');
    expect(text.translations[code]?.trim(), isNotEmpty, reason: '$context empty $code');
  }
}

void main() {
  test('subgenres.json parses 10 subgenres across all 6 regions with 4-language metadata', () {
    final raw = File('assets/data/subgenres.json').readAsStringSync();
    final decoded = jsonDecode(raw) as List<dynamic>;
    final subgenres = decoded
        .map((e) => Subgenre.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(subgenres.length, 35);
    expect(
      subgenres.map((s) => s.id).toSet(),
      equals({
        'salsa',
        'bachata',
        'merengue',
        'cumbia',
        'bossa_nova',
        'sertanejo',
        'reggaeton',
        'tango',
        'corridos_tumbados',
        'nuevo_flamenco',
        'son_cubano',
        'samba',
        'funk_carioca',
        'mariachi_ranchera',
        'vallenato',
        'latin_trap',
        'bolero',
        'mambo_cha_cha_cha',
        'mpb',
        'forro',
        'flamenco_puro',
        'nueva_cancion',
        'champeta',
        'cumbia_villera',
        'banda_sinaloense',
        'rumba_catalana',
        'urban_latino',
        'dembow',
        'timba',
        'bomba_plena',
        'cumbia_peruana',
        'currulao',
        'pagode',
        'axe',
        'chacarera_zamba',
      }),
    );
    expect(
      subgenres.map((s) => s.region).toSet(),
      equals({
        'caribbean',
        'colombia',
        'brazil',
        'mexico',
        'rio_de_la_plata',
        'spain',
      }),
    );

    for (final subgenre in subgenres) {
      _expectAllLocalesNonEmpty(subgenre.name, '${subgenre.id}.name');
      _expectAllLocalesNonEmpty(subgenre.regionLabel, '${subgenre.id}.regionLabel');
      _expectAllLocalesNonEmpty(subgenre.originCountry, '${subgenre.id}.originCountry');
      _expectAllLocalesNonEmpty(subgenre.rhythmicDna.formula, '${subgenre.id}.formula');
      _expectAllLocalesNonEmpty(subgenre.rhythmicFeel, '${subgenre.id}.rhythmicFeel');
      _expectAllLocalesNonEmpty(subgenre.culturalContext, '${subgenre.id}.culturalContext');
      expect(subgenre.instruments, isNotEmpty, reason: '${subgenre.id} instruments');
      for (final inst in subgenre.instruments) {
        _expectAllLocalesNonEmpty(inst.name, '${subgenre.id}.${inst.id}.name');
        _expectAllLocalesNonEmpty(inst.role, '${subgenre.id}.${inst.id}.role');
      }
      expect(subgenre.bpmDefault, inInclusiveRange(subgenre.bpmMin, subgenre.bpmMax));
    }
  });

  test('artists.json parses 12 iconic artists linked to valid subgenres', () {
    final subgenresRaw = File('assets/data/subgenres.json').readAsStringSync();
    final subgenreIds = (jsonDecode(subgenresRaw) as List<dynamic>)
        .map((e) => (e as Map<String, dynamic>)['id'] as String)
        .toSet();

    final raw = File('assets/data/artists.json').readAsStringSync();
    final decoded = jsonDecode(raw) as List<dynamic>;
    final artists = decoded
        .map((e) => Artist.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(artists.length, 60);
    for (final artist in artists) {
      expect(artist.name.trim(), isNotEmpty);
      _expectAllLocalesNonEmpty(artist.originCountry, '${artist.id}.originCountry');
      _expectAllLocalesNonEmpty(artist.editorialSummary, '${artist.id}.editorialSummary');
      expect(artist.subgenreIds, isNotEmpty, reason: '${artist.id} subgenreIds');
      for (final sid in artist.subgenreIds) {
        expect(subgenreIds, contains(sid), reason: '${artist.id} unknown subgenre $sid');
      }
      expect(artist.essentialTracks.length, inInclusiveRange(2, 3));
      for (final track in artist.essentialTracks) {
        expect(track.itunesSearchQuery.trim(), isNotEmpty);
        _expectAllLocalesNonEmpty(track.note, '${artist.id}.${track.title}.note');
      }
    }
  });
}
