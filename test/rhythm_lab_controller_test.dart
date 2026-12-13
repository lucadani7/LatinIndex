import 'package:flutter_test/flutter_test.dart';
import 'package:latinindex/models/localized_text.dart';

import 'package:latinindex/models/subgenre.dart';
import 'package:latinindex/services/rhythm_lab_controller.dart';

Subgenre _buildSubgenre({
  int bpmMin = 60,
  int bpmMax = 220,
  int bpmDefault = 120,
  int steps = 8,
  List<int> accents = const [1, 5],
  List<int> pauseBeats = const [4],
}) {
  return Subgenre(
    id: 'test-subgenre',
    name: LocalizedText({'en': 'Test Subgenre'}),
    region: 'caribbean',
    regionLabel: LocalizedText({'en': 'Caribbean'}),
    originCountry: LocalizedText({'en': 'Cuba'}),
    originCity: 'Havana',
    coordinates: const GeoCoordinates(lat: 23.11, lng: -82.37),
    originDecade: 1960,
    eraSpan: '1960s-present',
    bpmMin: bpmMin,
    bpmMax: bpmMax,
    bpmDefault: bpmDefault,
    timeSignature: '4/4',
    rhythmicDna: RhythmicDna(
      ingredients: [
        LocalizedText({'en': 'Clave'}),
      ],
      formula: LocalizedText({'en': 'Clave + Pulse'}),
    ),
    beatPattern: BeatPattern(
      steps: steps,
      label: '1 2 3 [4] 5 6 7 8',
      accents: accents,
      pauseBeats: pauseBeats,
    ),
    rhythmicFeel: LocalizedText({'en': 'Driving pulse'}),
    culturalContext: LocalizedText({'en': 'Dance rhythm'}),
    instruments: const [],
    featuredArtistIds: const [],
  );
}

void main() {
  group('RhythmLabController', () {
    test('clamps BPM and resets to default', () {
      final controller = RhythmLabController(
        subgenre: _buildSubgenre(bpmMin: 70, bpmMax: 180, bpmDefault: 115),
      );
      addTearDown(controller.dispose);

      expect(controller.bpm, 115);

      controller.setBpm(250);
      expect(controller.bpm, 180);

      controller.setBpm(40);
      expect(controller.bpm, 70);

      controller.resetBpm();
      expect(controller.bpm, 115);
    });

    test('computes tap tempo and resets history after threshold', () {
      final controller = RhythmLabController(
        subgenre: _buildSubgenre(bpmMin: 50, bpmMax: 240, bpmDefault: 120),
        tapResetThreshold: const Duration(seconds: 3),
      );
      addTearDown(controller.dispose);

      final t0 = DateTime(2026, 1, 1, 12, 0, 0);
      // 500ms per beat = 120 BPM.
      controller.registerTap(now: t0);
      expect(controller.tapCount, 1);
      expect(controller.bpm, 120);

      controller.registerTap(now: t0.add(const Duration(milliseconds: 500)));
      expect(controller.tapCount, 2);
      expect(controller.bpm, 120);

      // After >3s gap, previous tap history is cleared before recording new tap.
      controller.registerTap(now: t0.add(const Duration(seconds: 5)));
      expect(controller.tapCount, 1);
    });

    test('clears tap history and applies BPM presets', () {
      final controller = RhythmLabController(
        subgenre: _buildSubgenre(bpmMin: 60, bpmMax: 200, bpmDefault: 120),
      );
      addTearDown(controller.dispose);

      final t0 = DateTime(2026, 1, 1, 12, 0, 0);
      controller.registerTap(now: t0);
      controller.registerTap(now: t0.add(const Duration(milliseconds: 400)));
      expect(controller.tapCount, 2);

      controller.clearTapHistory();
      expect(controller.tapCount, 0);

      controller.applyBpmPreset(0.0);
      expect(controller.bpm, 60);

      controller.applyBpmPreset(1.0);
      expect(controller.bpm, 200);
    });

    test('supports swing, count-in, and accent-only toggles', () {
      final controller = RhythmLabController(
        subgenre: _buildSubgenre(bpmDefault: 120),
      );
      addTearDown(controller.dispose);

      final straightDuration = controller.stepDuration;
      controller.toggleSwing();
      expect(controller.swingEnabled, isTrue);
      expect(controller.stepDuration, isNot(equals(straightDuration)));

      controller.toggleCountIn();
      expect(controller.countInEnabled, isTrue);

      controller.toggleAccentOnly();
      expect(controller.accentOnly, isTrue);
    });

    test('supports setBpm with autoRestartIfPlaying set to false', () {
      final controller = RhythmLabController(
        subgenre: _buildSubgenre(bpmMin: 60, bpmMax: 200, bpmDefault: 120),
      );
      addTearDown(controller.dispose);

      controller.play();
      expect(controller.isPlaying, isTrue);

      controller.setBpm(140, autoRestartIfPlaying: false);
      expect(controller.bpm, 140);
      expect(controller.isPlaying, isTrue);

      controller.stop();
      expect(controller.isPlaying, isFalse);
    });
  });
}
