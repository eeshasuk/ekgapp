import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/ecg_models.dart';
import '../services/ecg_analysis_service.dart';
import '../services/ecg_simulator.dart';
import '../theme/app_theme.dart';
import '../widgets/ecg_chart.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({
    super.key,
    required this.onSaveReading,
  });

  final Future<void> Function(EcgReading reading) onSaveReading;

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final EcgSimulator _simulator = EcgSimulator();
  final EcgAnalysisService _analysisService = const EcgAnalysisService();

  Timer? _recordingTimer;
  EcgSessionProfile? _profile;
  List<EcgPoint> _livePoints = <EcgPoint>[];
  List<EcgPoint> _recordedPoints = <EcgPoint>[];
  bool _isRecording = false;
  double _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _profile = _simulator.createProfile(leadLabel: 'Lead II');
    SystemChrome.setPreferredOrientations(
      const <DeviceOrientation>[
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
    );
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    SystemChrome.setPreferredOrientations(
      const <DeviceOrientation>[
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ],
    );
    super.dispose();
  }

  void _startRecording() {
    _recordingTimer?.cancel();
    final EcgSessionProfile nextProfile = _simulator.createProfile(leadLabel: 'Lead II');

    setState(() {
      _profile = nextProfile;
      _isRecording = true;
      _elapsedSeconds = 0;
      _livePoints = <EcgPoint>[];
      _recordedPoints = <EcgPoint>[];
    });

    final Duration sampleInterval = Duration(
      milliseconds: (1000 / EcgSimulator.sampleRateHz).round(),
    );

    _recordingTimer = Timer.periodic(sampleInterval, (Timer timer) {
      if (_profile == null) {
        return;
      }

      // Each tick generates the next synthetic sample and appends it to the live strip.
      final double nextTime = _elapsedSeconds + (1 / EcgSimulator.sampleRateHz);
      final EcgPoint point = _simulator.samplePoint(
        timeSeconds: nextTime,
        profile: _profile!,
      );

      setState(() {
        _elapsedSeconds = nextTime;
        _recordedPoints = <EcgPoint>[..._recordedPoints, point];
        _livePoints = <EcgPoint>[..._livePoints, point];

        // Keep the scrolling viewport focused on the most recent segment.
        if (_livePoints.length > 320) {
          _livePoints = _livePoints.sublist(_livePoints.length - 320);
        }
      });
    });
  }

  void _stopRecording() {
    _recordingTimer?.cancel();
    setState(() {
      _isRecording = false;
    });
  }

  Future<void> _saveRecording() async {
    if (_profile == null || _recordedPoints.isEmpty) {
      return;
    }

    // Analysis is intentionally deferred until the session is finished, per the PDF instructions.
    final EcgReading reading = _analysisService.buildReading(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      recordedAt: DateTime.now(),
      durationSeconds: max(_elapsedSeconds.round(), 1),
      profile: _profile!,
      points: _recordedPoints,
    );

    await widget.onSaveReading(reading);
    if (!mounted) {
      return;
    }

    await Navigator.of(context).pushReplacementNamed(
      AppRoutes.analysis,
      arguments: reading,
    );
  }

  @override
  Widget build(BuildContext context) {
    final EcgSessionProfile profile = _profile ?? _simulator.createProfile(leadLabel: 'Lead II');

    return Scaffold(
      backgroundColor: AppTheme.blush,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.landing,
                      (Route<dynamic> route) => false,
                    ),
                    icon: const Icon(Icons.home_rounded, color: AppTheme.blushStrong),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Live Monitor',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.navy,
                          ),
                        ),
                        Text(
                          'Horizontal dashboard with start, stop, and save',
                          style: TextStyle(color: AppTheme.mutedText),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.favorite_rounded,
                          color: _isRecording ? AppTheme.blushStrong : Colors.grey,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${profile.heartRateBpm.round()} BPM',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 250,
                      child: Column(
                        children: <Widget>[
                          _MetricPanel(
                            title: 'Session Time',
                            value: _formatDuration(_elapsedSeconds.round()),
                            accent: AppTheme.blushStrong,
                          ),
                          const SizedBox(height: 12),
                          _MetricPanel(
                            title: 'Signal Quality',
                            value: '${(profile.signalQuality * 100).round()}%',
                            accent: AppTheme.success,
                          ),
                          const SizedBox(height: 12),
                          _MetricPanel(
                            title: 'Current Rhythm',
                            value: _isRecording ? 'Recording' : 'Standby',
                            accent: _isRecording ? AppTheme.warning : Colors.blueGrey,
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const <Widget>[
                                  Text(
                                    'Recording flow',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  SizedBox(height: 10),
                                  Text('1. Press Start to begin the live strip.'),
                                  SizedBox(height: 8),
                                  Text('2. Press Stop when the session is complete.'),
                                  SizedBox(height: 8),
                                  Text('3. Press Save to store the reading and open analysis.'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Row(
                                children: <Widget>[
                                  Icon(Icons.multiline_chart_rounded, color: AppTheme.blushStrong),
                                  SizedBox(width: 8),
                                  Text(
                                    'Live ECG Monitoring',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '25 mm/s | 10 mm/mV | Lead II',
                                style: TextStyle(color: AppTheme.mutedText),
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    Expanded(
                                      child: EcgChart(
                                        points: _livePoints.isEmpty
                                            ? List<EcgPoint>.generate(
                                                80,
                                                (int index) => EcgPoint(
                                                  timeSeconds: index / EcgSimulator.sampleRateHz,
                                                  millivolts: 0,
                                                ),
                                              )
                                            : _livePoints,
                                        scrollable: true,
                                        height: 280,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Scroll horizontally to inspect the waveform across the full session.',
                                      style: TextStyle(fontSize: 12, color: AppTheme.mutedText),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: _isRecording ? null : _startRecording,
                                      icon: const Icon(Icons.play_arrow_rounded),
                                      label: const Text('Start'),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _isRecording ? _stopRecording : null,
                                      icon: const Icon(Icons.stop_rounded),
                                      label: const Text('Stop'),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton.tonalIcon(
                                      onPressed: (!_isRecording && _recordedPoints.isNotEmpty)
                                          ? _saveRecording
                                          : null,
                                      icon: const Icon(Icons.save_alt_rounded),
                                      label: const Text('Save'),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class _MetricPanel extends StatelessWidget {
  const _MetricPanel({
    required this.title,
    required this.value,
    required this.accent,
  });

  final String title;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w800,
                color: AppTheme.mutedText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
