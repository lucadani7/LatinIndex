import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../models/subgenre.dart';
import '../services/pcm_rhythm_audio_engine.dart';
import '../services/rhythm_lab_controller.dart';
import '../widgets/rhythm_lab_player_card.dart';

/// Factory signature used to create a [PcmRhythmAudioEngine] instance.
typedef RhythmAudioEngineFactory = PcmRhythmAudioEngine Function({
  WavBytesPlayer? onPlayWav,
});

/// Screen hosting the Rhythm Lab metronome, pattern sequencer, and subgenre
/// selector for LatinIndex.
class RhythmLabScreen extends StatefulWidget {
  const RhythmLabScreen({
    super.key,
    required this.subgenres,
    this.initialSubgenreId,
    this.onSelectSubgenre,
    this.audioEngineFactory,
  });

  final List<Subgenre> subgenres;
  final String? initialSubgenreId;
  final ValueChanged<String>? onSelectSubgenre;
  final RhythmAudioEngineFactory? audioEngineFactory;

  @override
  State<RhythmLabScreen> createState() => _RhythmLabScreenState();
}

class _RhythmLabScreenState extends State<RhythmLabScreen> {
  AudioPlayer? _audioPlayer;
  late final PcmRhythmAudioEngine _audioEngine;
  late final RhythmLabController _controller;
  bool _isDisposing = false;

  Subgenre _findSubgenreById(String? id) {
    if (widget.subgenres.isEmpty) {
      throw StateError('RhythmLabScreen requires at least one subgenre.');
    }
    if (id != null) {
      for (final subgenre in widget.subgenres) {
        if (subgenre.id == id) {
          return subgenre;
        }
      }
    }
    return widget.subgenres.first;
  }

  Future<void> _defaultPlayWav(
    Uint8List wavBytes, {
    required bool isAccent,
  }) async {
    final player = _audioPlayer;
    if (_isDisposing || !mounted || player == null) return;
    try {
      await player.stop();
      await player.play(BytesSource(wavBytes));
    } catch (_) {
      // Ignore transient audio backend errors during rapid step ticks.
    }
  }

  @override
  void initState() {
    super.initState();

    final startingSubgenre = _findSubgenreById(widget.initialSubgenreId);
    if (widget.audioEngineFactory == null) {
      _audioPlayer = AudioPlayer();
    }

    _audioEngine = widget.audioEngineFactory != null
        ? widget.audioEngineFactory!(onPlayWav: _defaultPlayWav)
        : PcmRhythmAudioEngine(onPlayWav: _defaultPlayWav);

    _controller = RhythmLabController(
      subgenre: startingSubgenre,
      audioEngine: _audioEngine,
    );
  }

  @override
  void didUpdateWidget(covariant RhythmLabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSubgenreId != oldWidget.initialSubgenreId &&
        widget.initialSubgenreId != null &&
        widget.initialSubgenreId != _controller.subgenre.id) {
      final matched = _findSubgenreById(widget.initialSubgenreId);
      _controller.updateSubgenre(matched);
      setState(() {});
    }
  }

  void _handleSubgenreSelected(Subgenre nextSubgenre) {
    if (_isDisposing) return;
    _controller.updateSubgenre(nextSubgenre);
    setState(() {});
    widget.onSelectSubgenre?.call(nextSubgenre.id);
  }

  @override
  void dispose() {
    _isDisposing = true;
    _controller.dispose();
    unawaited(_audioEngine.dispose());
    final player = _audioPlayer;
    if (player != null) {
      unawaited(player.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rhythm Lab')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<Subgenre>(
            key: ValueKey<String>('subgenre_${_controller.subgenre.id}'),
            initialValue: _controller.subgenre,
            decoration: const InputDecoration(
              labelText: 'Subgenre',
              border: OutlineInputBorder(),
            ),
            items: widget.subgenres
                .map(
                  (subgenre) => DropdownMenuItem<Subgenre>(
                    value: subgenre,
                    child: Text(subgenre.name.resolve('en')),
                  ),
                )
                .toList(),
            onChanged: (selected) {
              if (selected != null) {
                _handleSubgenreSelected(selected);
              }
            },
          ),
          const SizedBox(height: 16),
          RhythmLabPlayerCard(controller: _controller),
        ],
      ),
    );
  }
}
