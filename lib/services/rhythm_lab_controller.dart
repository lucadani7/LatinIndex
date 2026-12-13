import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/subgenre.dart';

/// Audio engine contract for triggering metronome step sounds in Rhythm Lab.
abstract class RhythmAudioEngine {
  Future<void> triggerStep({
    required int stepNumber,
    required bool isAccent,
    required bool isPause,
  });

  Future<void> dispose();
}

/// No-op audio engine used in tests when no audio output is required.
class NoopRhythmAudioEngine implements RhythmAudioEngine {
  @override
  Future<void> triggerStep({
    required int stepNumber,
    required bool isAccent,
    required bool isPause,
  }) async {}

  @override
  Future<void> dispose() async {}
}

/// Callback providing the current wall-clock timestamp for deterministic tests.
typedef ClockProvider = DateTime Function();

/// Manages metronome state, step sequencing, tap tempo, count-in, swing,
/// and accent-only mode for a selected [Subgenre].
class RhythmLabController extends ChangeNotifier {
  RhythmLabController({
    required Subgenre subgenre,
    RhythmAudioEngine? audioEngine,
    this.tapResetThreshold = const Duration(seconds: 3),
    ClockProvider? clock,
  }) : _subgenre = subgenre,
       _audioEngine = audioEngine ?? NoopRhythmAudioEngine(),
       _clock = clock ?? DateTime.now,
       _bpm = subgenre.bpmDefault.clamp(subgenre.bpmMin, subgenre.bpmMax);

  Subgenre _subgenre;
  final RhythmAudioEngine _audioEngine;
  final ClockProvider _clock;
  final Duration tapResetThreshold;

  int _bpm;
  int _currentStepIndex = 0;
  bool _isPlaying = false;
  bool _mutePauses = true;
  bool _swingEnabled = false;
  bool _countInEnabled = false;
  bool _accentOnly = false;
  bool _isCountingIn = false;
  int _countInStep = 0;
  bool _isDisposed = false;

  final List<DateTime> _tapTimestamps = <DateTime>[];
  Timer? _stepTimer;

  Subgenre get subgenre => _subgenre;
  BeatPattern get pattern => _subgenre.beatPattern;
  int get bpm => _bpm;
  int get currentStepIndex => _currentStepIndex;
  bool get isPlaying => _isPlaying;
  bool get mutePauses => _mutePauses;
  bool get swingEnabled => _swingEnabled;
  bool get countInEnabled => _countInEnabled;
  bool get accentOnly => _accentOnly;
  bool get isCountingIn => _isCountingIn;
  int get countInStep => _countInStep;
  int get tapCount => _tapTimestamps.length;

  int get _stepCount => pattern.steps <= 0 ? 8 : pattern.steps;

  /// Base step duration in milliseconds derived from BPM.
  int get baseStepDurationMs {
    final safeBpm = _bpm <= 0 ? 120 : _bpm;
    // Two subdivisions per quarter note by default.
    return (60000 / (safeBpm * 2)).round().clamp(40, 2000);
  }

  /// Duration for the upcoming step, applying subtle swing on odd indices.
  Duration get stepDuration {
    final baseMs = baseStepDurationMs;
    if (!_swingEnabled || _isCountingIn) {
      return Duration(milliseconds: baseMs);
    }
    final swingOffset = (baseMs * 0.22).round();
    final adjustedMs = _currentStepIndex.isOdd
        ? (baseMs + swingOffset).clamp(40, 2500)
        : (baseMs - swingOffset).clamp(35, 2500);
    return Duration(milliseconds: adjustedMs);
  }

  bool isAccentStep(int index) {
    final beatNumber = index + 1;
    return pattern.accents.contains(beatNumber);
  }

  bool isPauseStep(int index) {
    final beatNumber = index + 1;
    return pattern.pauseBeats.contains(beatNumber);
  }

  /// Sets BPM clamped to the active subgenre's supported range.
  void setBpm(int nextBpm, {bool autoRestartIfPlaying = true}) {
    if (_isDisposed) return;
    final clamped = nextBpm.clamp(_subgenre.bpmMin, _subgenre.bpmMax);
    if (clamped == _bpm) return;
    _bpm = clamped;
    notifyListeners();
    if (_isPlaying && autoRestartIfPlaying) {
      _restartTimer();
    }
  }

  /// Resets BPM to the subgenre's default value and clears tap history.
  void resetBpm() {
    if (_isDisposed) return;
    _bpm = _subgenre.bpmDefault.clamp(_subgenre.bpmMin, _subgenre.bpmMax);
    _tapTimestamps.clear();
    notifyListeners();
    if (_isPlaying) {
      _restartTimer();
    }
  }

  /// Applies a BPM preset ratio within [subgenre.bpmMin]..[subgenre.bpmMax].
  void applyBpmPreset(double ratio) {
    final range = (_subgenre.bpmMax - _subgenre.bpmMin).clamp(0, 1000);
    final target = _subgenre.bpmMin + (range * ratio.clamp(0.0, 1.0)).round();
    setBpm(target);
  }

  /// Registers a user tap at [now] (or current clock time) and computes BPM.
  void registerTap({DateTime? now}) {
    if (_isDisposed) return;
    final timestamp = now ?? _clock();
    if (_tapTimestamps.isNotEmpty &&
        timestamp.difference(_tapTimestamps.last) > tapResetThreshold) {
      _tapTimestamps.clear();
    }
    _tapTimestamps.add(timestamp);

    if (_tapTimestamps.length >= 2) {
      var totalMs = 0;
      for (var i = 1; i < _tapTimestamps.length; i++) {
        totalMs += _tapTimestamps[i]
            .difference(_tapTimestamps[i - 1])
            .inMilliseconds;
      }
      final avgIntervalMs = totalMs / (_tapTimestamps.length - 1);
      if (avgIntervalMs > 0) {
        final computedBpm = (60000 / avgIntervalMs).round();
        _bpm = computedBpm.clamp(_subgenre.bpmMin, _subgenre.bpmMax);
        if (_isPlaying) {
          _restartTimer();
        }
      }
    }

    notifyListeners();
  }

  /// Clears stored tap timestamps without altering the current BPM.
  void clearTapHistory() {
    if (_isDisposed || _tapTimestamps.isEmpty) return;
    _tapTimestamps.clear();
    notifyListeners();
  }

  void toggleMutePauses() {
    if (_isDisposed) return;
    _mutePauses = !_mutePauses;
    notifyListeners();
  }

  void toggleSwing() {
    if (_isDisposed) return;
    _swingEnabled = !_swingEnabled;
    notifyListeners();
    if (_isPlaying) {
      _restartTimer();
    }
  }

  void toggleCountIn() {
    if (_isDisposed) return;
    _countInEnabled = !_countInEnabled;
    notifyListeners();
  }

  void toggleAccentOnly() {
    if (_isDisposed) return;
    _accentOnly = !_accentOnly;
    notifyListeners();
  }

  /// Updates the active subgenre, resetting step position and tap history.
  void updateSubgenre(Subgenre nextSubgenre) {
    if (_isDisposed) return;
    _subgenre = nextSubgenre;
    _bpm = nextSubgenre.bpmDefault.clamp(
      nextSubgenre.bpmMin,
      nextSubgenre.bpmMax,
    );
    _currentStepIndex = 0;
    _countInStep = 0;
    _isCountingIn = false;
    _tapTimestamps.clear();
    notifyListeners();
    if (_isPlaying) {
      _restartTimer();
    }
  }

  void togglePlayPause() {
    if (_isDisposed) return;
    if (_isPlaying) {
      stop();
    } else {
      play();
    }
  }

  void play() {
    if (_isDisposed || _isPlaying) return;
    _isPlaying = true;
    _isCountingIn = _countInEnabled;
    _countInStep = 0;
    notifyListeners();

    if (_isCountingIn) {
      unawaited(_emitCountInClick());
    } else {
      unawaited(_emitCurrentStepClick());
    }
    _scheduleNextTick();
  }

  void stop() {
    _stepTimer?.cancel();
    _stepTimer = null;
    final hadState = _isPlaying || _isCountingIn || _countInStep != 0;
    _isPlaying = false;
    _isCountingIn = false;
    _countInStep = 0;
    if (!_isDisposed && hadState) {
      notifyListeners();
    }
  }

  void resetPosition() {
    if (_isDisposed) return;
    _currentStepIndex = 0;
    _countInStep = 0;
    _isCountingIn = _isPlaying && _countInEnabled;
    notifyListeners();
    if (_isPlaying) {
      _restartTimer();
    }
  }

  void _restartTimer() {
    _stepTimer?.cancel();
    _stepTimer = null;
    _scheduleNextTick();
  }

  void _scheduleNextTick() {
    if (_isDisposed || !_isPlaying) return;
    _stepTimer = Timer(stepDuration, () {
      if (_isDisposed || !_isPlaying) return;
      _advanceTick();
      _scheduleNextTick();
    });
  }

  void _advanceTick() {
    if (_isCountingIn) {
      final totalCountInSteps = _stepCount.clamp(1, 8);
      _countInStep += 1;
      if (_countInStep >= totalCountInSteps) {
        _isCountingIn = false;
        _countInStep = 0;
        _currentStepIndex = 0;
        notifyListeners();
        unawaited(_emitCurrentStepClick());
      } else {
        notifyListeners();
        unawaited(_emitCountInClick());
      }
      return;
    }

    _currentStepIndex = (_currentStepIndex + 1) % _stepCount;
    notifyListeners();
    unawaited(_emitCurrentStepClick());
  }

  Future<void> _emitCountInClick() async {
    if (_isDisposed) return;
    await _audioEngine.triggerStep(
      stepNumber: _countInStep + 1,
      isAccent: _countInStep == 0,
      isPause: false,
    );
  }

  Future<void> _emitCurrentStepClick() async {
    if (_isDisposed) return;
    final accent = isAccentStep(_currentStepIndex);
    final pause = isPauseStep(_currentStepIndex);
    final effectivePause = pause || (_accentOnly && !accent);

    if (_mutePauses && effectivePause && !accent) {
      return;
    }

    await _audioEngine.triggerStep(
      stepNumber: _currentStepIndex + 1,
      isAccent: accent,
      isPause: effectivePause,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _stepTimer?.cancel();
    _stepTimer = null;
    unawaited(_audioEngine.dispose());
    super.dispose();
  }
}
