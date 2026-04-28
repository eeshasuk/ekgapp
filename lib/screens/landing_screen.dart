import 'package:flutter/material.dart';

import '../app.dart';
import '../models/ecg_models.dart';
import '../theme/app_theme.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({
    super.key,
    required this.latestReading,
    required this.isLoading,
  });

  final EcgReading? latestReading;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    // The landing screen mirrors the wireframe's main navigation hub.
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFFFFF7FA),
              Color(0xFFFFEEF5),
              Color(0xFFFFF5F8),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: <Widget>[
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton.filledTonal(
                    onPressed: () => Navigator.of(context).pushNamed(AppRoutes.faqs),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.blushStrong,
                    ),
                    icon: const Icon(Icons.help_outline_rounded),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.blushStrong,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppTheme.blushStrong.withOpacity(0.22),
                        blurRadius: 28,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 72,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'CardioLyte',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Professional ECG Monitoring',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.mutedText,
                  ),
                ),
                const SizedBox(height: 28),
                _LandingPill(
                  label: '6-Lead ECG Analysis',
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.analysis,
                    arguments: latestReading,
                  ),
                ),
                const SizedBox(height: 14),
                _LandingPill(
                  label: 'Real-Time Monitoring',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.monitoring),
                ),
                const SizedBox(height: 14),
                _LandingPill(
                  label: 'Clinical Grade Workflow',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.setup),
                ),
                const Spacer(),
                if (latestReading != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.history_rounded, color: AppTheme.blushStrong),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Latest saved session: ${latestReading!.recordedAt.month}/${latestReading!.recordedAt.day} at ${_formatTime(latestReading!.recordedAt)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: CircularProgressIndicator(color: AppTheme.blushStrong),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pushNamed(AppRoutes.setup),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.blushStrong,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.history),
                        icon: const Icon(Icons.calendar_month_rounded),
                        label: const Text('Past Readings'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.blushStrong,
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          side: const BorderSide(color: AppTheme.cardBorder),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.faqs),
                        icon: const Icon(Icons.quiz_outlined),
                        label: const Text('FAQs'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.blushStrong,
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          side: const BorderSide(color: AppTheme.cardBorder),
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
    );
  }

  String _formatTime(DateTime dateTime) {
    final int hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
    final String minute = dateTime.minute.toString().padLeft(2, '0');
    final String period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

class _LandingPill extends StatelessWidget {
  const _LandingPill({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 20),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppTheme.navy,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
