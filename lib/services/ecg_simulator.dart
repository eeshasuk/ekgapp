import 'dart:math';

import '../models/ecg_models.dart';

/// Generates a deterministic synthetic ECG waveform so the app can be exercised
/// before the real sensor pipeline is wired in.
class EcgSimulator {
  EcgSimulator({int? seed}) : _random = Random(seed);

  final Random _random;

  static const double sampleRateHz = 40.0;

  EcgSessionProfile createProfile({required String leadLabel}) {
    final double heartRate = 68 + _random.nextInt(18).toDouble();
    final double pWaveMs = 90 + _random.nextInt(25).toDouble();
    final double prMs = 140 + _random.nextInt(35).toDouble();
    final double qrsMs = 82 + _random.nextInt(20).toDouble();
    final double qtMs = 360 + _random.nextInt(45).toDouble();
    final double tWaveMs = 150 + _random.nextInt(25).toDouble();
    final double quality = 0.92 + (_random.nextDouble() * 0.06);
    final double rrVariabilityMs = 18 + (_random.nextDouble() * 30);

    return EcgSessionProfile(
      leadLabel: leadLabel,
      heartRateBpm: heartRate,
      pWaveDurationMs: pWaveMs,
      prIntervalMs: prMs,
      qrsDurationMs: qrsMs,
      qtIntervalMs: qtMs,
      tWaveDurationMs: tWaveMs,
      signalQuality: quality.clamp(0.0, 1.0),
      rrVariabilityMs: rrVariabilityMs,
    );
  }

  EcgPoint samplePoint({
    required double timeSeconds,
    required EcgSessionProfile profile,
  }) {
    final double beatPeriodSeconds = 60 / profile.heartRateBpm;
    final double phase = (timeSeconds % beatPeriodSeconds) / beatPeriodSeconds;

    double millivolts = sin(timeSeconds * 2.2) * 0.02;
    millivolts += (_random.nextDouble() - 0.5) * 0.03;

    if (phase >= 0.12 && phase <= 0.18) {
      millivolts += _pulse(phase, 0.12, 0.18, 0.18);
    }
    if (phase >= 0.28 && phase <= 0.305) {
      millivolts -= _pulse(phase, 0.28, 0.305, 0.22);
    }
    if (phase >= 0.305 && phase <= 0.33) {
      millivolts += _pulse(phase, 0.305, 0.33, 1.25);
    }
    if (phase >= 0.33 && phase <= 0.355) {
      millivolts -= _pulse(phase, 0.33, 0.355, 0.32);
    }
    if (phase >= 0.46 && phase <= 0.62) {
      millivolts += _pulse(phase, 0.46, 0.62, 0.28);
    }

    return EcgPoint(
      timeSeconds: timeSeconds,
      millivolts: millivolts,
    );
  }

  List<EcgPoint> compositeSixLeadPoints(List<EcgPoint> basePoints) {
    return basePoints
        .map(
          (EcgPoint point) => EcgPoint(
            timeSeconds: point.timeSeconds,
            millivolts: (point.millivolts * 0.92) + (sin(point.timeSeconds * 0.8) * 0.015),
          ),
        )
        .toList();
  }

  double _pulse(double phase, double start, double end, double amplitude) {
    final double progress = (phase - start) / (end - start);
    return sin(progress * pi) * amplitude;
  }
}

