import 'dart:math';
import 'dart:typed_data';

import 'package:fftea/fftea.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/domain/entities/decoded_message.dart';
import 'package:flutter_application_1/domain/repositories/audio_repository.dart';

class AudioRepositoryImpl implements AudioRepository {
  static final Map<int, String> _frequencyMap = {
    440: "A",
    350: "B",
    260: "C",
    474: "D",
    492: "E",
    401: "F",
    584: "G",
    553: "H",
    582: "I",
    525: "J",
    501: "K",
    532: "L",
    594: "M",
    599: "N",
    528: "O",
    539: "P",
    675: "Q",
    683: "R",
    698: "S",
    631: "T",
    628: "U",
    611: "V",
    622: "W",
    677: "X",
    688: "Y",
    693: "Z",
    418: " ",
  };

  // HIGH-IMPACT OPTIMIZATION: Reuse FFT instance
  static FFT? _cachedFFT;
  static int _cachedFFTSize = 0;

  @override
  Future<DecodedMessage> decodeAudioMessage(String wavFilePath) async {
    // Load file directly as bytes
    final bytes = await rootBundle.load(wavFilePath);

    // Parse and decode in one go
    final samples = _extractSamplesFromWav(bytes);
    final sampleRate = _getSampleRate(bytes);
    final message = _decodeMessage(samples, sampleRate);

    return DecodedMessage(message: message);
  }

  // Extract sample rate directly from bytes
  static int _getSampleRate(ByteData bytes) {
    return bytes.getUint32(24, Endian.little);
  }

  // Extract audio samples directly from bytes - no intermediate conversions
  static List<double> _extractSamplesFromWav(ByteData bytes) {
    // Skip to audio data (starts at byte 44 for standard WAV)
    const dataStart = 44;
    final samples = <double>[];

    // Read 16-bit samples directly and convert to doubles
    for (int i = dataStart; i < bytes.lengthInBytes - 1; i += 2) {
      final sample = bytes.getInt16(i, Endian.little);
      samples.add(sample / 32768.0); // Normalize to -1.0 to 1.0
    }

    return samples;
  }

  static String _decodeMessage(List<double> samples, int sampleRate) {
    final message = StringBuffer();

    // Calculate timing
    final samplesPerTone = (sampleRate * 0.3).round(); // 300ms
    final samplesPerGap = (sampleRate * 0.1).round(); // 100ms gap
    final samplesPerLetter = samplesPerTone + samplesPerGap;

    print('Decoding: $sampleRate Hz, ${samples.length} samples');

    // Process each letter
    for (
      int start = 0;
      start < samples.length - samplesPerTone;
      start += samplesPerLetter
    ) {
      final end = start + samplesPerTone;
      final letterSamples = samples.sublist(start, end);

      final frequency = _detectFrequency(letterSamples, sampleRate);
      final String letter = _frequencyToLetter(frequency);

      message.write(letter);
      print('${frequency.round()}Hz → $letter');
    }

    return message.toString();
  }

  // Ultra-simple frequency detection with HIGH-IMPACT optimizations
  static double _detectFrequency(List<double> samples, int sampleRate) {
    // Pad to power of 2 for FFT efficiency
    final fftSize = _powerOf2(samples.length);
    final fftInput = List<double>.filled(fftSize, 0.0);

    // Copy samples directly
    for (int i = 0; i < samples.length; i++) {
      fftInput[i] = samples[i];
    }

    // HIGH-IMPACT OPTIMIZATION: Reuse FFT instance
    if (_cachedFFT == null || _cachedFFTSize != fftSize) {
      _cachedFFT = FFT(fftSize);
      _cachedFFTSize = fftSize;
      print('Created FFT instance for size: $fftSize');
    }

    // Run FFT with cached instance
    final result = _cachedFFT!.realFft(fftInput);

    // Find strongest frequency
    double maxPower = 0;
    int maxBin = 0;

    // HIGH-IMPACT OPTIMIZATION: Limited frequency range (200-800 Hz only)
    // result[i] tells us how much of frequency (i * sampleRate / fftSize) is present
    final startBin = max(1, (200 * fftSize / sampleRate).round());
    final endBin = min(
      (800 * fftSize / sampleRate).round(),
      result.length ~/ 2,
    );

    for (int i = startBin; i < endBin; i++) {
      final power = result[i].x * result[i].x + result[i].y * result[i].y;
      if (power > maxPower) {
        maxPower = power;
        maxBin = i;
      }
    }

    // Convert bin to frequency
    return (maxBin * sampleRate) / fftSize;
  }

  // Simple frequency matching
  static String _frequencyToLetter(double freq) {
    // Find closest match
    int bestFreq = 0;
    double bestDiff = double.infinity;

    for (final mapFreq in _frequencyMap.keys) {
      final diff = (freq - mapFreq).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestFreq = mapFreq;
      }
    }

    // Accept if close enough (within 10 Hz)
    return bestDiff < 10 ? _frequencyMap[bestFreq]! : ' ';
  }

  // Simple power of 2 calculator
  static int _powerOf2(int n) {
    int power = 1;
    while (power < n) {
      power *= 2;
    }
    return power;
  }
}
