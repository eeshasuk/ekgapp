import 'package:flutter/material.dart';

import '../app.dart';
import '../models/ecg_models.dart';
import '../services/ecg_simulator.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/ecg_chart.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({
    super.key,
    required this.reading,
  });

  final EcgReading? reading;

  @override
  Widget build(BuildContext context) {
    // If the user opens analysis before any saved session exists, we show an intentional empty state.
    return CardioAppScaffold(
      title: 'ECG Analysis',
      subtitle: 'Generated after the monitoring session ends',
      body: reading == null ? _EmptyAnalysisState() : _AnalysisContent(reading: reading!),
    );
  }
}

class _EmptyAnalysisState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.monitor_heart_outlined, size: 56, color: AppTheme.blushStrong),
                const SizedBox(height: 16),
                const Text(
                  'No completed reading yet',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Start a live monitoring session, stop it, and save it to generate the ECG analysis page requested in the wireframe.',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.45, color: AppTheme.mutedText),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.of(context).pushNamed(AppRoutes.monitoring),
                  child: const Text('Open Monitoring'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalysisContent extends StatelessWidget {
  const _AnalysisContent({required this.reading});

  final EcgReading reading;

  @override
  Widget build(BuildContext context) {
    final EcgSimulator simulator = EcgSimulator(seed: 8);
    // The composite strip visually suggests the 6-lead review page from the wireframe.
    final List<EcgPoint> compositePoints = simulator.compositeSixLeadPoints(reading.points);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Card(
          color: AppTheme.blushStrong,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Automated ECG Summary',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.favorite_rounded, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _SummaryTile(
                        label: 'Heart Rate',
                        value: '${reading.averageHeartRate.round()} BPM',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryTile(
                        label: 'Rhythm',
                        value: reading.rhythmLabel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  '6-Lead ECG Composite',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Derived for leads I, II, III, aVR, aVL, and aVF from the recorded session.',
                  style: TextStyle(color: AppTheme.mutedText),
                ),
                const SizedBox(height: 14),
                EcgChart(points: compositePoints, height: 250),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Measurement formulas used',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 12),
                const Text('Heart rate = 60 / RR interval (seconds)'),
                const SizedBox(height: 6),
                const Text('QTc = QT / sqrt(RR) using the Bazett correction'),
                const SizedBox(height: 6),
                const Text('Rhythm label is derived from heart rate, RR regularity, PR, QRS, and QTc thresholds'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _MetricCard(label: 'RR Interval', value: '${reading.rrIntervalMs.round()} ms'),
            _MetricCard(label: 'P Wave', value: '${reading.pWaveDurationMs.round()} ms'),
            _MetricCard(label: 'PR Interval', value: '${reading.prIntervalMs.round()} ms'),
            _MetricCard(label: 'QRS Duration', value: '${reading.qrsDurationMs.round()} ms'),
            _MetricCard(label: 'QT Interval', value: '${reading.qtIntervalMs.round()} ms'),
            _MetricCard(label: 'QTc', value: '${reading.qtcIntervalMs.round()} ms'),
            _MetricCard(label: 'T Wave', value: '${reading.tWaveDurationMs.round()} ms'),
            _MetricCard(label: 'Signal Quality', value: '${(reading.signalQuality * 100).round()}%'),
          ],
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: AppTheme.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
