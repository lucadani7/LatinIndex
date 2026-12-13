import 'package:latinindex/models/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:latinindex/models/subgenre.dart';
import 'package:latinindex/services/rhythm_lab_controller.dart';
import 'package:latinindex/widgets/rhythm_lab_player_card.dart';

/// Builds a deterministic Subgenre fixture for RhythmLabPlayerCard widget tests.
Subgenre _buildTestSubgenre({
  int bpmMin = 40,
  int bpmMax = 300,
  int bpmDefault = 100,
  int steps = 4,
  List<int> accents = const [1, 3],
  List<int> pauseBeats = const [2],
}) {
  return Subgenre(
    id: 'test_subgenre',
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
      ingredients: [LocalizedText({'en': 'Son'})],
      formula: LocalizedText({'en': 'Son + Pulse = Groove'}),
    ),
    beatPattern: BeatPattern(
      steps: steps,
      label: '1 [2] 3 4',
      accents: accents,
      pauseBeats: pauseBeats,
    ),
    rhythmicFeel: LocalizedText({'en': 'Steady danceable pulse'}),
    culturalContext: LocalizedText({'en': 'Traditional dance rhythm'}),
    instruments: const [],
    featuredArtistIds: const [],
  );
}

void main() {
  group('RhythmLabPlayerCard', () {
    testWidgets('renders all beat steps with accent, rest, and beat markers', (
      WidgetTester tester,
    ) async {
      final controller = RhythmLabController(
        subgenre: _buildTestSubgenre(
          steps: 4,
          accents: const [1, 3],
          pauseBeats: const [2],
        ),
        audioEngine: NoopRhythmAudioEngine(),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RhythmLabPlayerCard(controller: controller),
          ),
        ),
      );
      await tester.pump();

      // Verify step numbers and pattern metadata are rendered.
      expect(find.text('4/4 • 4 steps'), findsOneWidget);
      expect(find.text('1 [2] 3 4'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      // Verify step role labels: two accents, one rest, and one regular beat.
      expect(find.text('ACC'), findsNWidgets(2));
      expect(find.text('REST'), findsOneWidget);
      expect(find.text('BEAT'), findsOneWidget);
    });

    testWidgets('updates BPM when interacting with the BPM slider', (
      WidgetTester tester,
    ) async {
      final controller = RhythmLabController(
        subgenre: _buildTestSubgenre(
          bpmMin: 80,
          bpmMax: 140,
          bpmDefault: 100,
        ),
        audioEngine: NoopRhythmAudioEngine(),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RhythmLabPlayerCard(controller: controller),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('100 BPM'), findsOneWidget);
      expect(controller.bpm, 100);

      // Drag the slider toward the right end to increase BPM within [80, 140].
      final sliderFinder = find.byType(Slider);
      expect(sliderFinder, findsOneWidget);

      await tester.drag(sliderFinder, const Offset(120, 0));
      await tester.pump();

      expect(controller.bpm, greaterThan(100));
      expect(controller.bpm, lessThanOrEqualTo(140));
      expect(find.text('${controller.bpm} BPM'), findsOneWidget);
    });

    testWidgets(
      'shows tap count feedback, visual pulse, clear action, and resets on Default BPM',
      (WidgetTester tester) async {
        final controller = RhythmLabController(
          subgenre: _buildTestSubgenre(
            bpmMin: 40,
            bpmMax: 300,
            bpmDefault: 100,
          ),
          audioEngine: NoopRhythmAudioEngine(),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RhythmLabPlayerCard(controller: controller),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('100 BPM'), findsOneWidget);
        expect(find.text('Taps: 1'), findsNothing);
        expect(find.byTooltip('Clear taps'), findsNothing);

        // First tap shows tap count feedback, clear button, and triggers pulse.
        await tester.tap(find.widgetWithText(OutlinedButton, 'Tap Tempo'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Taps: 1'), findsOneWidget);
        expect(find.text('Tap Tempo (1)'), findsOneWidget);
        expect(find.byTooltip('Clear taps'), findsOneWidget);

        final scaleAfterTap = tester.widget<AnimatedScale>(
          find.ancestor(
            of: find.widgetWithText(OutlinedButton, 'Tap Tempo (1)'),
            matching: find.byType(AnimatedScale),
          ),
        );
        expect(scaleAfterTap.scale, 1.05);

        // Advance past the 160ms pulse duration so the scale settles back to 1.0.
        await tester.pump(const Duration(milliseconds: 200));
        final scaleAfterSettle = tester.widget<AnimatedScale>(
          find.ancestor(
            of: find.widgetWithText(OutlinedButton, 'Tap Tempo (1)'),
            matching: find.byType(AnimatedScale),
          ),
        );
        expect(scaleAfterSettle.scale, 1.0);

        // Second tap 500ms later computes BPM and updates tap count to 2.
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.widgetWithText(OutlinedButton, 'Tap Tempo (1)'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Taps: 2'), findsOneWidget);
        expect(find.text('Tap Tempo (2)'), findsOneWidget);
        expect(controller.bpm, inInclusiveRange(40, 300));
        expect(find.text('${controller.bpm} BPM'), findsOneWidget);

        // Tapping Clear taps resets tap count while keeping the computed BPM.
        final computedBpm = controller.bpm;
        await tester.tap(find.byTooltip('Clear taps'));
        await tester.pump();

        expect(controller.tapCount, 0);
        expect(controller.bpm, computedBpm);
        expect(find.text('Taps: 2'), findsNothing);
        expect(find.text('Tap Tempo'), findsOneWidget);
        expect(find.byTooltip('Clear taps'), findsNothing);

        // Tap again and verify Default BPM also resets BPM and tap count.
        await tester.tap(find.widgetWithText(OutlinedButton, 'Tap Tempo'));
        await tester.pump();
        await tester.pump();
        expect(find.text('Taps: 1'), findsOneWidget);

        await tester.tap(find.widgetWithText(TextButton, 'Default (100)'));
        await tester.pump();

        expect(controller.bpm, 100);
        expect(controller.tapCount, 0);
        expect(find.text('100 BPM'), findsOneWidget);
        expect(find.text('Taps: 1'), findsNothing);
        expect(find.text('Tap Tempo'), findsOneWidget);
        expect(find.byTooltip('Clear taps'), findsNothing);

        // Allow any remaining pulse timer to complete cleanly before teardown.
        await tester.pump(const Duration(milliseconds: 200));
      },
    );

    testWidgets('toggles play and pause state when transport button is tapped', (
      WidgetTester tester,
    ) async {
      final controller = RhythmLabController(
        subgenre: _buildTestSubgenre(bpmDefault: 120),
        audioEngine: NoopRhythmAudioEngine(),
      );
      addTearDown(() {
        controller.stop();
        controller.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RhythmLabPlayerCard(controller: controller),
          ),
        ),
      );
      await tester.pump();

      // Initially stopped, showing the "Play" action.
      expect(controller.isPlaying, isFalse);
      expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Pause'), findsNothing);

      // Tap to start playback and verify state transitions to playing ("Pause").
      await tester.tap(find.widgetWithText(FilledButton, 'Play'));
      await tester.pump();

      expect(controller.isPlaying, isTrue);
      expect(find.widgetWithText(FilledButton, 'Pause'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Play'), findsNothing);

      // Tap again to pause playback and verify state returns to stopped ("Play").
      await tester.tap(find.widgetWithText(FilledButton, 'Pause'));
      await tester.pump();

      expect(controller.isPlaying, isFalse);
      expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);
    });
  });
}
