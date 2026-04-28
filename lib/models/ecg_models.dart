import 'dart:convert';

class EcgPoint {
  const EcgPoint({
    required this.timeSeconds,
    required this.millivolts,
  });

  final double timeSeconds;
  final double millivolts;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'timeSeconds': timeSeconds,
      'millivolts': millivolts,
    };
  }

  factory EcgPoint.fromMap(Map<String, dynamic> map) {
    return EcgPoint(
      timeSeconds: (map['timeSeconds'] as num).toDouble(),
      millivolts: (map['millivolts'] as num).toDouble(),
    );
  }
}

class EcgReading {
  const EcgReading({
    required this.id,
    required this.recordedAt,
    required this.leadLabel,
    required this.durationSeconds,
    required this.averageHeartRate,
    required this.rrIntervalMs,
    required this.prIntervalMs,
    required this.qrsDurationMs,
    required this.qtIntervalMs,
    required this.qtcIntervalMs,
    required this.pWaveDurationMs,
    required this.tWaveDurationMs,
    required this.signalQuality,
    required this.rhythmLabel,
    required this.points,
  });

  final String id;
  final DateTime recordedAt;
  final String leadLabel;
  final int durationSeconds;
  final double averageHeartRate;
  final double rrIntervalMs;
  final double prIntervalMs;
  final double qrsDurationMs;
  final double qtIntervalMs;
  final double qtcIntervalMs;
  final double pWaveDurationMs;
  final double tWaveDurationMs;
  final double signalQuality;
  final String rhythmLabel;
  final List<EcgPoint> points;

  String get dayKey {
    final int month = recordedAt.month;
    final int day = recordedAt.day;
    return '${recordedAt.year}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'recordedAt': recordedAt.toIso8601String(),
      'leadLabel': leadLabel,
      'durationSeconds': durationSeconds,
      'averageHeartRate': averageHeartRate,
      'rrIntervalMs': rrIntervalMs,
      'prIntervalMs': prIntervalMs,
      'qrsDurationMs': qrsDurationMs,
      'qtIntervalMs': qtIntervalMs,
      'qtcIntervalMs': qtcIntervalMs,
      'pWaveDurationMs': pWaveDurationMs,
      'tWaveDurationMs': tWaveDurationMs,
      'signalQuality': signalQuality,
      'rhythmLabel': rhythmLabel,
      'points': points.map((EcgPoint point) => point.toMap()).toList(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory EcgReading.fromMap(Map<String, dynamic> map) {
    return EcgReading(
      id: map['id'] as String,
      recordedAt: DateTime.parse(map['recordedAt'] as String),
      leadLabel: map['leadLabel'] as String,
      durationSeconds: map['durationSeconds'] as int,
      averageHeartRate: (map['averageHeartRate'] as num).toDouble(),
      rrIntervalMs: (map['rrIntervalMs'] as num).toDouble(),
      prIntervalMs: (map['prIntervalMs'] as num).toDouble(),
      qrsDurationMs: (map['qrsDurationMs'] as num).toDouble(),
      qtIntervalMs: (map['qtIntervalMs'] as num).toDouble(),
      qtcIntervalMs: (map['qtcIntervalMs'] as num).toDouble(),
      pWaveDurationMs: (map['pWaveDurationMs'] as num).toDouble(),
      tWaveDurationMs: (map['tWaveDurationMs'] as num).toDouble(),
      signalQuality: (map['signalQuality'] as num).toDouble(),
      rhythmLabel: map['rhythmLabel'] as String,
      points: (map['points'] as List<dynamic>)
          .map((dynamic point) => EcgPoint.fromMap(point as Map<String, dynamic>))
          .toList(),
    );
  }

  factory EcgReading.fromJson(String source) {
    return EcgReading.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}

class EcgSessionProfile {
  const EcgSessionProfile({
    required this.leadLabel,
    required this.heartRateBpm,
    required this.pWaveDurationMs,
    required this.prIntervalMs,
    required this.qrsDurationMs,
    required this.qtIntervalMs,
    required this.tWaveDurationMs,
    required this.signalQuality,
    required this.rrVariabilityMs,
  });

  final String leadLabel;
  final double heartRateBpm;
  final double pWaveDurationMs;
  final double prIntervalMs;
  final double qrsDurationMs;
  final double qtIntervalMs;
  final double tWaveDurationMs;
  final double signalQuality;
  final double rrVariabilityMs;
}

