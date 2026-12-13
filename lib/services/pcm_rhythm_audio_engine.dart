import 'dart:math' as math;
import 'dart:typed_data';

import 'rhythm_lab_controller.dart';

/// Callback signature used to dispatch generated WAV bytes to an audio player.
typedef WavBytesPlayer = Future<void> Function(
    Uint8List wavBytes, {
    required bool isAccent,
    });

/// Generates short 16-bit mono PCM WAV buffers in memory for accent and beat
/// metronome clicks without requiring external audio asset files.
class PcmRhythmAudioEngine implements RhythmAudioEngine {
  PcmRhythmAudioEngine({
    this.onPlayWav,
    this.sampleRate = 44100,
    this.accentFrequencyHz = 987.77, // B5 for accented steps
    this.beatFrequencyHz = 587.33, // D5 for standard steps
    this.accentDurationMs = 45,
    this.beatDurationMs = 35,
  })  : _accentWav = _buildClickWav(
    sampleRate: sampleRate,
    frequencyHz: accentFrequencyHz,
    durationMs: accentDurationMs,
    peakAmplitude: 0.75,
  ),
        _beatWav = _buildClickWav(
          sampleRate: sampleRate,
          frequencyHz: beatFrequencyHz,
          durationMs: beatDurationMs,
          peakAmplitude: 0.45,
        );

  /// Optional callback invoked when a non-paused metronome step fires.
  final WavBytesPlayer? onPlayWav;
  final int sampleRate;
  final double accentFrequencyHz;
  final double beatFrequencyHz;
  final int accentDurationMs;
  final int beatDurationMs;

  final Uint8List _accentWav;
  final Uint8List _beatWav;
  bool _isDisposed = false;

  /// Pre-built WAV byte buffer for accented metronome steps.
  Uint8List get accentWavBytes => _accentWav;

  /// Pre-built WAV byte buffer for standard (non-accented) steps.
  Uint8List get beatWavBytes => _beatWav;

  @override
  Future<void> triggerStep({
    required int stepNumber,
    required bool isAccent,
    required bool isPause,
  }) async {
    if (_isDisposed || isPause) {
      return;
    }

    final bytes = isAccent ? _accentWav : _beatWav;
    final player = onPlayWav;
    if (player != null) {
      await player(bytes, isAccent: isAccent);
    }
  }

  @override
  Future<void> dispose() async {
    _isDisposed = true;
  }

  /// Builds a complete 16-bit mono PCM WAV file in memory containing a short
  /// sine-wave click with attack and release envelopes to avoid clicks.
  static Uint8List _buildClickWav({
    required int sampleRate,
    required double frequencyHz,
    required int durationMs,
    required double peakAmplitude,
  }) {
    const numChannels = 1;
    const bitsPerSample = 16;
    const bytesPerSample = bitsPerSample ~/ 8;
    final numSamples = math.max(1, (sampleRate * durationMs) ~/ 1000);
    final dataSize = numSamples * numChannels * bytesPerSample;
    final totalSize = 44 + dataSize;

    final buffer = ByteData(totalSize);

    // RIFF chunk descriptor
    _writeAscii(buffer, 0, 'RIFF');
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    _writeAscii(buffer, 8, 'WAVE');

    // fmt sub-chunk
    _writeAscii(buffer, 12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little); // PCM subchunk size
    buffer.setUint16(20, 1, Endian.little); // Audio format: 1 = PCM
    buffer.setUint16(22, numChannels, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    final byteRate = sampleRate * numChannels * bytesPerSample;
    buffer.setUint32(28, byteRate, Endian.little);
    const blockAlign = numChannels * bytesPerSample;
    buffer.setUint16(32, blockAlign, Endian.little);
    buffer.setUint16(34, bitsPerSample, Endian.little);

    // data sub-chunk
    _writeAscii(buffer, 36, 'data');
    buffer.setUint32(40, dataSize, Endian.little);

    final fadeSamples = math.max(1, math.min(numSamples ~/ 5, sampleRate ~/ 250));
    final clampedPeak = peakAmplitude.clamp(0.0, 1.0);

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final rawWave = math.sin(2.0 * math.pi * frequencyHz * t);

      // Apply linear fade-in and fade-out to smooth transients.
      double envelope = 1.0;
      if (i < fadeSamples) {
        envelope = i / fadeSamples;
      } else if (i > numSamples - fadeSamples) {
        envelope = (numSamples - i) / fadeSamples;
      }

      final sampleValue = (rawWave * envelope * clampedPeak * 32767.0)
          .round()
          .clamp(-32768, 32767);
      buffer.setInt16(44 + i * bytesPerSample, sampleValue, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  static void _writeAscii(ByteData buffer, int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      buffer.setUint8(offset + i, value.codeUnitAt(i));
    }
  }
}