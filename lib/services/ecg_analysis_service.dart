import 'dart:math' as math;

import '../models/ecg_models.dart';

/// Converts a completed monitoring session into the derived values that power
/// the analysis screen and local history.
class EcgAnalysisService {
  const EcgAnalysisService();

  EcgReading buildReading({
    required String id,
    required DateTime recordedAt,
    required int durationSeconds,
    required EcgSessionProfile profile,
    required List<EcgPoint> points,
  }) {
    final double rrIntervalMs = 60000 / profile.heartRateBpm;
    final double qtcIntervalMs = _calculateBazettQtc(
      qtIntervalMs: profile.qtIntervalMs,
      rrIntervalMs: rrIntervalMs,
    );

    return EcgReading(
      id: id,
      recordedAt: recordedAt,
      leadLabel: profile.leadLabel,
      durationSeconds: durationSeconds,
      averageHeartRate: profile.heartRateBpm,
      rrIntervalMs: rrIntervalMs,
      prIntervalMs: profile.prIntervalMs,
      qrsDurationMs: profile.qrsDurationMs,
      qtIntervalMs: profile.qtIntervalMs,
      qtcIntervalMs: qtcIntervalMs,
      pWaveDurationMs: profile.pWaveDurationMs,
      tWaveDurationMs: profile.tWaveDurationMs,
      signalQuality: profile.signalQuality,
      rhythmLabel: _classifyRhythm(
        heartRateBpm: profile.heartRateBpm,
        prIntervalMs: profile.prIntervalMs,
        qrsDurationMs: profile.qrsDurationMs,
        qtcIntervalMs: qtcIntervalMs,
        rrVariabilityMs: profile.rrVariabilityMs,
      ),
      points: points,
    );
  }

  double _calculateBazettQtc({
    required double qtIntervalMs,
    required double rrIntervalMs,
  }) {
    final double qtSeconds = qtIntervalMs / 1000;
    final double rrSeconds = rrIntervalMs / 1000;
    return (qtSeconds / math.sqrt(rrSeconds)) * 1000;
  }

  String _classifyRhythm({
    required double heartRateBpm,
    required double prIntervalMs,
    required double qrsDurationMs,
    required double qtcIntervalMs,
    required double rrVariabilityMs,
  }) {
    if (rrVariabilityMs > 120) {
      return 'Possible Irregular Rhythm';
    }
    if (heartRateBpm < 60) {
      return 'Sinus Bradycardia';
    }
    if (heartRateBpm > 100) {
      return 'Sinus Tachycardia';
    }
    if (prIntervalMs < 120 || prIntervalMs > 200 || qrsDurationMs > 120 || qtcIntervalMs > 460) {
      return 'Conduction Review Recommended';
    }
    return 'Normal Sinus Rhythm';
  }
}
