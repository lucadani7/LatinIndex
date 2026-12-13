import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latinindex/models/localized_text.dart';

import 'package:latinindex/models/subgenre.dart';
import 'package:latinindex/screens/rhythm_lab_screen.dart';
import 'package:latinindex/services/pcm_rhythm_audio_engine.dart';

/// Builds a deterministic Subgenre fixture for RhythmLabScreen widget tests.
Subgenre _buildScreenSubgenre({
  required String id,
  required String englishName,
  required int bpmDefault,
  required int steps,
  required String timeSignature,
  required String patternLabel,
  List<int> accents = const [1],
  List<int> pauseBeats = const [],
}) {
  return Subgenre(
    id: id,
    name: LocalizedText({'en': englishName}),
    region: 'caribbean',
    regionLabel: LocalizedText({'en': 'Caribbean'}),
    originCountry: LocalizedText({'en': 'Cuba'}),
    originCity: 'Havana',
    coordinates: const GeoCoordinates(lat: 23.11, lng: -82.37),
    originDecade: 1960,
    eraSpan: '1960s-present',
    bpmMin: 50,
    bpmMax: 240,
    bpmDefault: bpmDefault,
    timeSignature: timeSignature,
    rhythmicDna: RhythmicDna(
      ingredients: [LocalizedText({'en': 'Clave'})],
      formula: LocalizedText({'en': 'Clave + Pulse = Groove'}),
    ),
    beatPattern: BeatPattern(
      steps: steps,
      label: patternLabel,
      accents: accents,
      pauseBeats: pauseBeats,
    ),
    rhythmicFeel: LocalizedText({'en': 'Syncopated dance pulse'}),
    culturalContext: LocalizedText({'en': 'Traditional dance rhythm'}),
    instruments: const [],
    featuredArtistIds: const [],
  );
}

void main() {
  group('RhythmLabScreen', () {
    testWidgets('updates BPM and step pattern when switching subgenre', (
        WidgetTester tester,
        ) async {
      final bolero = _buildScreenSubgenre(
        id: 'bolero',
        englishName: 'Bolero',
        bpmDefault: 84,
        steps: 4,
        timeSignature: '4/4',
        patternLabel: '1 2 3 4',
        accents: const [1, 3],
      );
      final timba = _buildScreenSubgenre(
        id: 'timba',
        englishName: 'Timba',
        bpmDefault: 185,
        steps: 8,
        timeSignature: '2/2',
        patternLabel: '1 [2] 3 4 5 [6] 7 8',
        accents: const [1, 5],
        pauseBeats: const [2, 6],
      );

      String selectedId = bolero.id;

      await tester.pumpWidget(
        MaterialApp(
          home: RhythmLabScreen(
            subgenres: [bolero, timba],
            initialSubgenreId: bolero.id,
            onSelectSubgenre: (id) => selectedId = id,
            audioEngineFactory: ({onPlayWav}) =>
                PcmRhythmAudioEngine(onPlayWav: onPlayWav),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify initial Bolero state.
      expect(find.text('84 BPM'), findsOneWidget);
      expect(find.text('4/4 • 4 steps'), findsOneWidget);
      expect(find.text('1 2 3 4'), findsOneWidget);

      // Open the subgenre dropdown and select Timba.
      await tester.tap(find.byType(DropdownButtonFormField<Subgenre>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Timba').last);
      await tester.pumpAndSettle();

      // Verify state and selection callback updated to Timba.
      expect(selectedId, timba.id);
      expect(find.text('185 BPM'), findsOneWidget);
      expect(find.text('2/2 • 8 steps'), findsOneWidget);
      expect(find.text('1 [2] 3 4 5 [6] 7 8'), findsOneWidget);
    });

    testWidgets('disposes controller and audio engine cleanly on unmount', (
        WidgetTester tester,
        ) async {
      final first = _buildScreenSubgenre(
        id: 'son',
        englishName: 'Son Cubano',
        bpmDefault: 110,
        steps: 4,
        timeSignature: '4/4',
        patternLabel: '1 2 3 4',
      );
      final playedStepAccents = <bool>[];

      await tester.pumpWidget(
        MaterialApp(
          home: RhythmLabScreen(
            subgenres: [first],
            initialSubgenreId: first.id,
            audioEngineFactory: ({onPlayWav}) => PcmRhythmAudioEngine(
              onPlayWav: (wavBytes, {required isAccent}) async {
                playedStepAccents.add(isAccent);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Start playback so an active metronome timer is running before disposal.
      await tester.tap(find.widgetWithText(FilledButton, 'Play'));
      await tester.pump();
      expect(find.widgetWithText(FilledButton, 'Pause'), findsOneWidget);

      // Replace the screen with a placeholder widget to trigger dispose().
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Text('Unmounted')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unmounted'), findsOneWidget);
    });
  });
}