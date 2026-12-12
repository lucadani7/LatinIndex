import 'dart:math' as math;
import 'dart:typed_data';

import '../models/subgenre.dart';

/// Offline PCM WAV synthesizer that renders a sample-accurate rhythmic loop
/// for any [Subgenre] and set of active instrument IDs, requiring zero external
/// audio assets.
class PercussionSynthesizer {
  PercussionSynthesizer._();

  static const int sampleRate = 22050;

  /// Computes the total loop duration for one cycle of [subgenre] at [bpm].
  static Duration loopDurationFor(Subgenre subgenre, int bpm) {
    final steps = subgenre.beatPattern.steps;
    final subdivisionFactor = steps >= 8 ? 2 : 1;
    final stepMs = 60000.0 / (bpm * subdivisionFactor);
    return Duration(milliseconds: (stepMs * steps).round());
  }

  /// Renders a 16-bit mono PCM WAV buffer for [subgenre] at [bpm], mixing only
  /// instruments whose IDs are in [activeInstrumentIds].
  static Uint8List synthesizeLoop({
    required Subgenre subgenre,
    required int bpm,
    required Set<String> activeInstrumentIds,
  }) {
    final steps = subgenre.beatPattern.steps;
    final subdivisionFactor = steps >= 8 ? 2 : 1;
    final stepSeconds = 60.0 / (bpm * subdivisionFactor);
    final totalSeconds = stepSeconds * steps;
    final totalSamples = math.max(1, (totalSeconds * sampleRate).round());
    final mix = Float64List(totalSamples);

    for (final instrument in subgenre.instruments) {
      if (!activeInstrumentIds.contains(instrument.id)) continue;
      _renderInstrumentLayer(
        mix: mix,
        instrumentId: instrument.id,
        subgenreId: subgenre.id,
        steps: steps,
        stepSeconds: stepSeconds,
        pauseBeats: subgenre.beatPattern.pauseBeats,
      );
    }

    return _encodeWav(mix);
  }

  static void _renderInstrumentLayer({
    required Float64List mix,
    required String instrumentId,
    required String subgenreId,
    required int steps,
    required double stepSeconds,
    required List<int> pauseBeats,
  }) {
    final totalSamples = mix.length;
    final rand = math.Random(instrumentId.hashCode ^ subgenreId.hashCode);

    // Determine which 1-based steps this instrument strikes.
    final hitSteps = _hitStepsFor(
      instrumentId: instrumentId,
      subgenreId: subgenreId,
      steps: steps,
      pauseBeats: pauseBeats,
    );

    for (final step in hitSteps) {
      final startSample = (((step - 1) * stepSeconds) * sampleRate).round();
      if (startSample >= totalSamples) continue;

      switch (_timbreFor(instrumentId)) {
        case _Timbre.clave:
          _addWoodClick(mix, startSample, freq: 2350, gain: 0.42);
        case _Timbre.kick:
          _addDrumSweep(
            mix,
            startSample,
            startFreq: 135,
            endFreq: 48,
            decaySec: 0.13,
            gain: 0.55,
          );
        case _Timbre.membrane:
          final isAccent = step == 1 || step == 4 || step == 5;
          _addDrumSweep(
            mix,
            startSample,
            startFreq: isAccent ? 230 : 165,
            endFreq: isAccent ? 120 : 88,
            decaySec: 0.10,
            gain: 0.40,
          );
        case _Timbre.snareOrRim:
          _addSnareTransient(
            mix,
            startSample,
            rand: rand,
            bodyFreq: instrumentId == 'bongos' ? 320 : 195,
            gain: 0.38,
          );
        case _Timbre.shaker:
          _addShakerBurst(mix, startSample, rand: rand, gain: 0.22);
        case _Timbre.plucked:
          const scale = [329.63, 392.00, 440.00, 523.25, 587.33];
          final noteFreq = scale[(step - 1) % scale.length];
          _addPluckedTone(mix, startSample, freq: noteFreq, gain: 0.30);
      }
    }
  }

  static List<int> _hitStepsFor({
    required String instrumentId,
    required String subgenreId,
    required int steps,
    required List<int> pauseBeats,
  }) {
    // Authentic rhythmic placements per instrument & pattern length
    if (instrumentId == 'clave') {
      // Classic 3-2 / 2-3 approximation over 8 steps
      return steps >= 8 ? [1, 3, 5, 6, 8] : [1, 3, 4];
    }
    if (instrumentId == 'dembow_kick') {
      return steps >= 8 ? [1, 3, 5, 7] : [1, 2, 3, 4];
    }
    if (instrumentId == 'dembow_snare') {
      // Iconic 3+3+2 tresillo snare placement
      return steps >= 8 ? [4, 7] : [2, 4];
    }
    if (instrumentId == 'bongos') {
      return steps >= 8 ? [1, 3, 4, 5, 7, 8] : [1, 2, 3, 4];
    }
    if (instrumentId == 'guira' ||
        instrumentId == 'guache' ||
        instrumentId == 'brushes') {
      return List<int>.generate(steps, (i) => i + 1);
    }
    if (instrumentId == 'llamador') {
      return steps >= 8 ? [2, 4, 6, 8] : [2, 4];
    }
    if (instrumentId == 'palmas') {
      return steps >= 8 ? [1, 4, 5, 7] : [1, 3];
    }
    if (instrumentId == 'cajon') {
      return List<int>.generate(steps, (i) => i + 1)
          .where((s) => !pauseBeats.contains(s))
          .toList();
    }
    if (instrumentId == 'tololoche') {
      return steps >= 6 ? [1, 3, 5] : [1, 3];
    }
    if (instrumentId == 'requinto' ||
        instrumentId == 'nylon_guitar' ||
        instrumentId == 'piano_montuno' ||
        instrumentId == 'bandoneon') {
      return List<int>.generate(steps, (i) => i + 1)
          .where((s) => !pauseBeats.contains(s))
          .toList();
    }
    return List<int>.generate(steps, (i) => i + 1)
        .where((s) => !pauseBeats.contains(s) && (s.isOdd || steps <= 4))
        .toList();
  }

  static _Timbre _timbreFor(String instrumentId) {
    switch (instrumentId) {
      case 'clave':
        return _Timbre.clave;
      case 'dembow_kick':
      case 'upright_bass':
      case 'synth_bass':
      case 'tololoche':
        return _Timbre.kick;
      case 'congas':
      case 'tambora':
      case 'tambor_alegre':
      case 'llamador':
      case 'cajon':
        return _Timbre.membrane;
      case 'timbales':
      case 'bongos':
      case 'dembow_snare':
      case 'palmas':
        return _Timbre.snareOrRim;
      case 'guira':
      case 'guache':
      case 'brushes':
        return _Timbre.shaker;
      case 'bandoneon':
      case 'requinto':
      case 'segunda_guitar':
      case 'piano_montuno':
      case 'nylon_guitar':
      case 'accordion':
      case 'gaita':
      default:
        return _Timbre.plucked;
    }
  }

  static void _addWoodClick(
    Float64List mix,
    int startSample, {
    required double freq,
    required double gain,
  }) {
    final len = (0.045 * sampleRate).round();
    for (int i = 0; i < len && startSample + i < mix.length; i++) {
      final t = i / sampleRate;
      final env = math.exp(-t / 0.008);
      final wave =
          math.sin(2 * math.pi * freq * t) +
          0.45 * math.sin(2 * math.pi * (freq * 1.52) * t);
      mix[startSample + i] += wave * env * gain;
    }
  }

  static void _addDrumSweep(
    Float64List mix,
    int startSample, {
    required double startFreq,
    required double endFreq,
    required double decaySec,
    required double gain,
  }) {
    final len = (decaySec * 2.5 * sampleRate).round();
    double phase = 0;
    for (int i = 0; i < len && startSample + i < mix.length; i++) {
      final t = i / sampleRate;
      final progress = (t / decaySec).clamp(0.0, 1.0);
      final freq = startFreq + (endFreq - startFreq) * progress;
      phase += 2 * math.pi * freq / sampleRate;
      final env = math.exp(-t / (decaySec * 0.45));
      mix[startSample + i] += math.sin(phase) * env * gain;
    }
  }

  static void _addSnareTransient(
    Float64List mix,
    int startSample, {
    required math.Random rand,
    required double bodyFreq,
    required double gain,
  }) {
    final len = (0.08 * sampleRate).round();
    for (int i = 0; i < len && startSample + i < mix.length; i++) {
      final t = i / sampleRate;
      final env = math.exp(-t / 0.022);
      final body = math.sin(2 * math.pi * bodyFreq * t) * 0.55;
      final noise = (rand.nextDouble() * 2.0 - 1.0) * 0.65;
      mix[startSample + i] += (body + noise) * env * gain;
    }
  }

  static void _addShakerBurst(
    Float64List mix,
    int startSample, {
    required math.Random rand,
    required double gain,
  }) {
    final len = (0.045 * sampleRate).round();
    double prev = 0;
    for (int i = 0; i < len && startSample + i < mix.length; i++) {
      final t = i / sampleRate;
      final env = math.exp(-t / 0.014);
      final white = rand.nextDouble() * 2.0 - 1.0;
      // Simple high-pass difference for metallic crispness
      final high = white - prev;
      prev = white;
      mix[startSample + i] += high * 0.6 * env * gain;
    }
  }

  static void _addPluckedTone(
    Float64List mix,
    int startSample, {
    required double freq,
    required double gain,
  }) {
    final len = (0.14 * sampleRate).round();
    for (int i = 0; i < len && startSample + i < mix.length; i++) {
      final t = i / sampleRate;
      final env = math.exp(-t / 0.045);
      final wave =
          math.sin(2 * math.pi * freq * t) +
          0.35 * math.sin(2 * math.pi * (freq * 2) * t) +
          0.15 * math.sin(2 * math.pi * (freq * 3) * t);
      mix[startSample + i] += wave * env * gain;
    }
  }

  static Uint8List _encodeWav(Float64List mix) {
    final numSamples = mix.length;
    final dataSize = numSamples * 2;
    final byteData = ByteData(44 + dataSize);

    // RIFF header
    byteData.setUint8(0, 0x52); // R
    byteData.setUint8(1, 0x49); // I
    byteData.setUint8(2, 0x46); // F
    byteData.setUint8(3, 0x46); // F
    byteData.setUint32(4, 36 + dataSize, Endian.little);
    byteData.setUint8(8, 0x57); // W
    byteData.setUint8(9, 0x41); // A
    byteData.setUint8(10, 0x56); // V
    byteData.setUint8(11, 0x45); // E

    // fmt chunk
    byteData.setUint8(12, 0x66); // f
    byteData.setUint8(13, 0x6D); // m
    byteData.setUint8(14, 0x74); // t
    byteData.setUint8(15, 0x20); // ' '
    byteData.setUint32(16, 16, Endian.little); // PCM chunk size
    byteData.setUint16(20, 1, Endian.little); // AudioFormat = 1 (PCM)
    byteData.setUint16(22, 1, Endian.little); // NumChannels = 1
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
    byteData.setUint16(32, 2, Endian.little); // BlockAlign
    byteData.setUint16(34, 16, Endian.little); // BitsPerSample

    // data chunk
    byteData.setUint8(36, 0x64); // d
    byteData.setUint8(37, 0x61); // a
    byteData.setUint8(38, 0x74); // t
    byteData.setUint8(39, 0x61); // a
    byteData.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      final clamped = mix[i].clamp(-0.98, 0.98);
      final pcm = (clamped * 32767).round();
      byteData.setInt16(44 + i * 2, pcm, Endian.little);
    }

    return byteData.buffer.asUint8List();
  }
}

enum _Timbre {
  clave,
  kick,
  membrane,
  snareOrRim,
  shaker,
  plucked,
}
