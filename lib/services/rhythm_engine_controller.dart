import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/subgenre.dart';
import 'percussion_synthesizer.dart';

/// Manages real-time offline percussion loop playback and Mute/Solo instrument
/// state for [RhythmLabScreen].
class RhythmEngineController extends ChangeNotifier {
  RhythmEngineController({
    AudioPlayer? player,
    this.onBeforeStartPlayback,
    bool enableAudio = true,
  }) {
    if (enableAudio) {
      _initPlayer(player);
    }
  }

  /// Callback invoked right before starting Rhythm Lab audio so any active
  /// artist track preview is paused automatically.
  VoidCallback? onBeforeStartPlayback;

  AudioPlayer? _player;
  StreamSubscription<Duration>? _positionSub;
  Timer? _fallbackTimer;
  File? _tempWavFile;

  Subgenre? _activeSubgenre;
  int _bpm = 120;
  bool _isPlaying = false;
  int _activeStep = 0; // 1-based while playing, 0 when stopped
  final Set<String> _mutedIds = <String>{};
  String? _soloId;
  int _renderGeneration = 0;

  bool get isPlaying => _isPlaying;
  int get activeStep => _activeStep;
  int get bpm => _bpm;
  String? get soloInstrumentId => _soloId;
  Set<String> get mutedInstrumentIds => Set.unmodifiable(_mutedIds);

  void _initPlayer(AudioPlayer? injected) {
    try {
      _player = injected ?? AudioPlayer();
      _positionSub = _player!.positionStream.listen(_syncStepFromPosition);
    } catch (_) {
      _player = null;
    }
  }

  void _syncStepFromPosition(Duration pos) {
    final subgenre = _activeSubgenre;
    if (!_isPlaying || subgenre == null) return;

    final loopDuration = PercussionSynthesizer.loopDurationFor(subgenre, _bpm);
    final loopMs = loopDuration.inMilliseconds.clamp(1, 600000);
    final steps = subgenre.beatPattern.steps;
    final progress = (pos.inMilliseconds % loopMs) / loopMs;
    final nextStep = (progress * steps).floor().clamp(0, steps - 1) + 1;
    if (nextStep != _activeStep) {
      _activeStep = nextStep;
      notifyListeners();
    }
  }

  /// Selects a subgenre (stopping any prior playback and resetting mix state).
  void bindSubgenre(Subgenre subgenre) {
    if (_activeSubgenre?.id == subgenre.id) return;
    stop();
    _activeSubgenre = subgenre;
    _bpm = subgenre.bpmDefault;
    _mutedIds.clear();
    _soloId = null;
    notifyListeners();
  }

  bool isInstrumentActive(String instrumentId) {
    if (_soloId != null) {
      return _soloId == instrumentId;
    }
    return !_mutedIds.contains(instrumentId);
  }

  bool isInstrumentMuted(String instrumentId) => _mutedIds.contains(instrumentId);

  bool isInstrumentSoloed(String instrumentId) => _soloId == instrumentId;

  Set<String> activeInstrumentIdsFor(Subgenre subgenre) {
    if (_soloId != null) {
      return {_soloId!};
    }
    return subgenre.instruments
        .map((e) => e.id)
        .where((id) => !_mutedIds.contains(id))
        .toSet();
  }

  Future<void> togglePlay(Subgenre subgenre) async {
    _activeSubgenre = subgenre;
    if (_isPlaying) {
      await stop();
    } else {
      await start(subgenre);
    }
  }

  Future<void> start(Subgenre subgenre) async {
    onBeforeStartPlayback?.call();
    _activeSubgenre = subgenre;
    _bpm = _bpm.clamp(subgenre.bpmMin, subgenre.bpmMax);
    _isPlaying = true;
    _activeStep = 1;
    notifyListeners();

    await _renderAndPlayLoop(subgenre);
  }

  Future<void> updateBpm(Subgenre subgenre, int newBpm) async {
    _activeSubgenre = subgenre;
    _bpm = newBpm.clamp(subgenre.bpmMin, subgenre.bpmMax);
    notifyListeners();
    if (_isPlaying) {
      await _renderAndPlayLoop(subgenre);
    }
  }

  Future<void> toggleMute(Subgenre subgenre, String instrumentId) async {
    _activeSubgenre = subgenre;
    if (_soloId == instrumentId) {
      _soloId = null;
    }
    if (_mutedIds.contains(instrumentId)) {
      _mutedIds.remove(instrumentId);
    } else {
      _mutedIds.add(instrumentId);
    }
    notifyListeners();
    if (_isPlaying) {
      await _renderAndPlayLoop(subgenre);
    }
  }

  Future<void> toggleSolo(Subgenre subgenre, String instrumentId) async {
    _activeSubgenre = subgenre;
    if (_soloId == instrumentId) {
      _soloId = null;
    } else {
      _soloId = instrumentId;
      _mutedIds.remove(instrumentId);
    }
    notifyListeners();
    if (_isPlaying) {
      await _renderAndPlayLoop(subgenre);
    }
  }

  Future<void> _renderAndPlayLoop(Subgenre subgenre) async {
    final gen = ++_renderGeneration;
    final activeIds = activeInstrumentIdsFor(subgenre);
    final wavBytes = PercussionSynthesizer.synthesizeLoop(
      subgenre: subgenre,
      bpm: _bpm,
      activeInstrumentIds: activeIds,
    );

    final player = _player;
    if (player == null) {
      _startFallbackTimer(subgenre);
      return;
    }

    try {
      await player.pause();
      if (gen != _renderGeneration || !_isPlaying) return;

      if (kIsWeb) {
        final dataUri = Uri.dataFromBytes(wavBytes, mimeType: 'audio/wav');
        await player.setAudioSource(AudioSource.uri(dataUri));
      } else {
        final file = File(
          '${Directory.systemTemp.path}/latinindex_rhythm_${subgenre.id}_$gen.wav',
        );
        await file.writeAsBytes(wavBytes, flush: true);
        final previousFile = _tempWavFile;
        _tempWavFile = file;
        if (previousFile != null && previousFile.path != file.path) {
          unawaited(previousFile.delete().catchError((_) => previousFile));
        }
        await player.setAudioSource(AudioSource.file(file.path));
      }

      if (gen != _renderGeneration || !_isPlaying) return;
      await player.setLoopMode(LoopMode.one);
      unawaited(player.play());
    } catch (_) {
      if (gen == _renderGeneration && _isPlaying) {
        _startFallbackTimer(subgenre);
      }
    }
  }

  void _startFallbackTimer(Subgenre subgenre) {
    _fallbackTimer?.cancel();
    final steps = subgenre.beatPattern.steps;
    final subdivisionFactor = steps >= 8 ? 2 : 1;
    final intervalMs = (60000 / (_bpm * subdivisionFactor)).round().clamp(120, 1500);
    _fallbackTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!_isPlaying) return;
      _activeStep = (_activeStep % steps) + 1;
      notifyListeners();
    });
  }

  Future<void> stop() async {
    _renderGeneration++;
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    _isPlaying = false;
    _activeStep = 0;
    try {
      await _player?.stop();
    } catch (_) {}
    notifyListeners();
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _positionSub?.cancel();
    try {
      _player?.dispose();
    } catch (_) {}
    final file = _tempWavFile;
    if (file != null) {
      unawaited(file.delete().catchError((_) => file));
    }
    super.dispose();
  }
}
