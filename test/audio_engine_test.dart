import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latinindex/models/artist.dart';
import 'package:latinindex/models/localized_text.dart';
import 'package:latinindex/models/subgenre.dart';
import 'package:latinindex/services/audio_preview_controller.dart';
import 'package:latinindex/services/itunes_search_service.dart';
import 'package:latinindex/services/percussion_synthesizer.dart';
import 'package:latinindex/services/rhythm_engine_controller.dart';

Subgenre _loadSalsa() {
  final raw = File('assets/data/subgenres.json').readAsStringSync();
  final list = jsonDecode(raw) as List<dynamic>;
  return Subgenre.fromJson(list.first as Map<String, dynamic>);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PercussionSynthesizer generates valid RIFF WAV and distinct instrument layers', () {
    final salsa = _loadSalsa();

    final claveWav = PercussionSynthesizer.synthesizeLoop(
      subgenre: salsa,
      bpm: 180,
      activeInstrumentIds: {'clave'},
    );
    final congasWav = PercussionSynthesizer.synthesizeLoop(
      subgenre: salsa,
      bpm: 180,
      activeInstrumentIds: {'congas'},
    );
    final mutedWav = PercussionSynthesizer.synthesizeLoop(
      subgenre: salsa,
      bpm: 180,
      activeInstrumentIds: const {},
    );

    // Valid WAV header
    expect(String.fromCharCodes(claveWav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(claveWav.sublist(8, 12)), 'WAVE');
    expect(String.fromCharCodes(claveWav.sublist(12, 16)), 'fmt ');
    expect(String.fromCharCodes(claveWav.sublist(36, 40)), 'data');

    // Same loop length for same BPM, different audio payloads per instrument
    expect(claveWav.length, congasWav.length);
    expect(claveWav, isNot(equals(congasWav)));
    expect(claveWav, isNot(equals(mutedWav)));

    // Muted mix has zeroed PCM samples
    final mutedPcm = ByteData.sublistView(mutedWav, 44);
    var nonZero = false;
    for (var i = 0; i < mutedPcm.lengthInBytes; i += 2) {
      if (mutedPcm.getInt16(i, Endian.little) != 0) {
        nonZero = true;
        break;
      }
    }
    expect(nonZero, isFalse);
  });

  test('RhythmEngineController supports Mute/Solo and mutual exclusion with AudioPreviewController', () async {
    final salsa = _loadSalsa();

    final mockClient = MockClient((request) async {
      expect(request.url.queryParameters['limit'], '1');
      return http.Response(
        jsonEncode({
          'resultCount': 1,
          'results': [
            {
              'trackName': 'Quimbara',
              'artistName': 'Celia Cruz',
              'previewUrl': 'https://example.com/quimbara.m4a',
              'artworkUrl100': 'https://example.com/100x100bb.jpg',
              'trackViewUrl': 'https://music.apple.com/track/1',
            }
          ],
        }),
        200,
      );
    });

    final previewController = AudioPreviewController(
      searchService: ItunesSearchService(client: mockClient),
      enableAudio: false,
    );
    final rhythmEngine = RhythmEngineController(enableAudio: false);

    previewController.onBeforeStartPlayback = () => rhythmEngine.stop();
    rhythmEngine.onBeforeStartPlayback = () => previewController.pauseIfPlaying();

    rhythmEngine.bindSubgenre(salsa);
    expect(rhythmEngine.bpm, salsa.bpmDefault);

    // Mute & Solo state checks
    await rhythmEngine.toggleMute(salsa, 'clave');
    expect(rhythmEngine.isInstrumentActive('clave'), isFalse);
    expect(rhythmEngine.isInstrumentActive('congas'), isTrue);

    await rhythmEngine.toggleSolo(salsa, 'clave');
    expect(rhythmEngine.isInstrumentSoloed('clave'), isTrue);
    expect(rhythmEngine.activeInstrumentIdsFor(salsa), equals({'clave'}));

    // Start Rhythm Lab, then trigger track preview -> Rhythm Lab must stop
    await rhythmEngine.start(salsa);
    expect(rhythmEngine.isPlaying, isTrue);

    const track = EssentialTrack(
      title: 'Quimbara',
      year: 1974,
      itunesSearchQuery: 'Celia Cruz Quimbara',
      externalQuery: 'Celia Cruz Quimbara',
      note: LocalizedText({'ro': 'n', 'en': 'n', 'es': 'n', 'pt': 'n'}),
    );

    await previewController.playOrToggleTrack(track, 'Celia Cruz');
    expect(rhythmEngine.isPlaying, isFalse);
    expect(previewController.currentMatch?.artworkUrl, 'https://example.com/600x600bb.jpg');

    previewController.dispose();
    rhythmEngine.dispose();
  });

  test('LocalizedText resolves all 12 languages and falls back to English', () {
    const sample = LocalizedText({
      'en': 'Caribbean',
      'es': 'Caribe',
      'pt': 'Caribe',
      'ro': 'Caraibe',
      'fr': 'Caraïbes',
      'de': 'Karibik',
      'it': 'Caraibi',
      'ru': 'Карибы',
      'uk': 'Кариби',
      'tr': 'Karayipler',
      'hu': 'Karib-térség',
      'nb': 'Karibia',
    });

    expect(sample.resolve('fr'), 'Caraïbes');
    expect(sample.resolve('DE'), 'Karibik');
    expect(sample.resolve('uk'), 'Кариби');
    expect(sample.resolve('nb'), 'Karibia');
    expect(sample.resolve('ja'), 'Caribbean'); // fallback la EN
  });
}