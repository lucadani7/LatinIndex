import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:latinindex/services/pcm_rhythm_audio_engine.dart';

/// Recorded WAV playback invocation captured by the test callback.
class _PlayedWavCall {
  const _PlayedWavCall({
    required this.bytes,
    required this.isAccent,
  });

  final Uint8List bytes;
  final bool isAccent;
}

/// Reads a little-endian 32-bit unsigned integer from [bytes] at [offset].
int _readUint32Le(Uint8List bytes, int offset) {
  return ByteData.sublistView(bytes).getUint32(offset, Endian.little);
}

/// Reads a little-endian 16-bit unsigned integer from [bytes] at [offset].
int _readUint16Le(Uint8List bytes, int offset) {
  return ByteData.sublistView(bytes).getUint16(offset, Endian.little);
}

/// Reads a 4-byte ASCII tag from [bytes] starting at [offset].
String _readAscii(Uint8List bytes, int offset) {
  return String.fromCharCodes(bytes.sublist(offset, offset + 4));
}

void main() {
  group('PcmRhythmAudioEngine', () {
    test('writes a valid 44-byte mono 16-bit PCM WAV header at 44100 Hz', () {
      const sampleRate = 44100;
      const accentDurationMs = 45;
      const expectedSamples = (sampleRate * accentDurationMs) ~/ 1000;
      const expectedDataBytes = expectedSamples * 2;

      final engine = PcmRhythmAudioEngine(
        sampleRate: sampleRate,
        accentDurationMs: accentDurationMs,
      );
      addTearDown(engine.dispose);

      final wav = engine.accentWavBytes;

      expect(wav.length, 44 + expectedDataBytes);
      expect(_readAscii(wav, 0), 'RIFF');
      expect(_readAscii(wav, 8), 'WAVE');
      expect(_readAscii(wav, 12), 'fmt ');
      expect(_readAscii(wav, 36), 'data');

      // Validate PCM fmt sub-chunk fields.
      expect(_readUint32Le(wav, 16), 16);
      expect(_readUint16Le(wav, 20), 1); // Audio format: 1 = PCM
      expect(_readUint16Le(wav, 22), 1); // Mono channel
      expect(_readUint32Le(wav, 24), sampleRate);
      expect(_readUint32Le(wav, 28), sampleRate * 2); // Byte rate: 44100 * 1 * 2
      expect(_readUint16Le(wav, 32), 2); // Block align: 1 * 2
      expect(_readUint16Le(wav, 34), 16); // Bits per sample

      // Validate RIFF and data chunk byte lengths.
      expect(_readUint32Le(wav, 40), expectedDataBytes);
      expect(_readUint32Le(wav, 4), 36 + expectedDataBytes);
    });

    test('produces exact sample counts for accent and standard beat buffers', () async {
      final calls = <_PlayedWavCall>[];
      final engine = PcmRhythmAudioEngine(
        onPlayWav: (wavBytes, {required isAccent}) async {
          calls.add(_PlayedWavCall(bytes: wavBytes, isAccent: isAccent));
        },
        sampleRate: 44100,
        accentDurationMs: 45,
        beatDurationMs: 35,
      );
      addTearDown(engine.dispose);

      // 45ms at 44100 Hz = 1984 samples -> 3968 PCM bytes.
      const expectedAccentSamples = (44100 * 45) ~/ 1000;
      // 35ms at 44100 Hz = 1543 samples -> 3086 PCM bytes.
      const expectedBeatSamples = (44100 * 35) ~/ 1000;

      expect(_readUint32Le(engine.accentWavBytes, 40), expectedAccentSamples * 2);
      expect(engine.accentWavBytes.length, 44 + expectedAccentSamples * 2);

      expect(_readUint32Le(engine.beatWavBytes, 40), expectedBeatSamples * 2);
      expect(engine.beatWavBytes.length, 44 + expectedBeatSamples * 2);

      await engine.triggerStep(stepNumber: 1, isAccent: true, isPause: false);
      await engine.triggerStep(stepNumber: 2, isAccent: false, isPause: false);

      expect(calls.length, 2);
      expect(calls[0].isAccent, isTrue);
      expect(calls[0].bytes, same(engine.accentWavBytes));
      expect(calls[1].isAccent, isFalse);
      expect(calls[1].bytes, same(engine.beatWavBytes));
    });

    test('skips steps marked as pauses', () async {
      final calls = <_PlayedWavCall>[];
      final engine = PcmRhythmAudioEngine(
        onPlayWav: (wavBytes, {required isAccent}) async {
          calls.add(_PlayedWavCall(bytes: wavBytes, isAccent: isAccent));
        },
      );
      addTearDown(engine.dispose);

      // Pause steps are ignored even if isAccent is true.
      await engine.triggerStep(stepNumber: 2, isAccent: false, isPause: true);
      await engine.triggerStep(stepNumber: 1, isAccent: true, isPause: true);
      expect(calls, isEmpty);

      // Non-pause steps dispatch the expected buffer.
      await engine.triggerStep(stepNumber: 3, isAccent: false, isPause: false);
      expect(calls.length, 1);
      expect(calls.single.isAccent, isFalse);
    });

    test('ignores step triggers after dispose is called', () async {
      final calls = <_PlayedWavCall>[];
      final engine = PcmRhythmAudioEngine(
        onPlayWav: (wavBytes, {required isAccent}) async {
          calls.add(_PlayedWavCall(bytes: wavBytes, isAccent: isAccent));
        },
      );

      await engine.triggerStep(stepNumber: 1, isAccent: true, isPause: false);
      expect(calls.length, 1);

      await engine.dispose();
      await engine.dispose(); // Safe to call multiple times.

      await engine.triggerStep(stepNumber: 1, isAccent: true, isPause: false);
      await engine.triggerStep(stepNumber: 2, isAccent: false, isPause: false);
      expect(calls.length, 1);
    });
  });
}