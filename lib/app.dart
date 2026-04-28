import 'package:flutter/material.dart';

import 'models/ecg_models.dart';
import 'screens/analysis_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/history_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/lead_setup_screen.dart';
import 'screens/monitoring_screen.dart';
import 'services/ecg_storage_service.dart';
import 'theme/app_theme.dart';

class AppRoutes {
  static const landing = '/';
  static const setup = '/setup';
  static const monitoring = '/monitoring';
  static const history = '/history';
  static const faqs = '/faqs';
  static const analysis = '/analysis';
}

class CardioLyteApp extends StatefulWidget {
  const CardioLyteApp({super.key});

  @override
  State<CardioLyteApp> createState() => _CardioLyteAppState();
}

class _CardioLyteAppState extends State<CardioLyteApp> {
  final EcgStorageService _storageService = const EcgStorageService();
  List<EcgReading> _readings = const <EcgReading>[];
  bool _isLoading = true;

  EcgReading? get _latestReading {
    if (_readings.isEmpty) {
      return null;
    }

    final List<EcgReading> sorted = List<EcgReading>.from(_readings)
      ..sort((EcgReading a, EcgReading b) => b.recordedAt.compareTo(a.recordedAt));
    return sorted.first;
  }

  @override
  void initState() {
    super.initState();
    _loadReadings();
  }

  Future<void> _loadReadings() async {
    // Restore prior sessions on startup so history and analysis are immediately available.
    final List<EcgReading> storedReadings = await _storageService.loadReadings();
    if (!mounted) {
      return;
    }

    setState(() {
      _readings = storedReadings;
      _isLoading = false;
    });
  }

  Future<void> _saveReading(EcgReading reading) async {
    // New readings are prepended so the landing screen can quickly surface the latest session.
    final List<EcgReading> nextReadings = <EcgReading>[reading, ..._readings];
    await _storageService.saveReadings(nextReadings);

    if (!mounted) {
      return;
    }

    setState(() {
      _readings = nextReadings;
    });
  }

  Future<void> _deleteReading(String id) async {
    final List<EcgReading> nextReadings =
        _readings.where((EcgReading reading) => reading.id != id).toList();
    await _storageService.saveReadings(nextReadings);

    if (!mounted) {
      return;
    }

    setState(() {
      _readings = nextReadings;
    });
  }

  Route<dynamic> _buildRoute(RouteSettings settings) {
    // Centralized route construction keeps screen wiring in one place for easy extension.
    switch (settings.name) {
      case AppRoutes.landing:
        return MaterialPageRoute<void>(
          builder: (BuildContext context) => LandingScreen(
            latestReading: _latestReading,
            isLoading: _isLoading,
          ),
          settings: settings,
        );
      case AppRoutes.setup:
        return MaterialPageRoute<void>(
          builder: (BuildContext context) => const LeadSetupScreen(),
          settings: settings,
        );
      case AppRoutes.monitoring:
        return MaterialPageRoute<void>(
          builder: (BuildContext context) => MonitoringScreen(
            onSaveReading: _saveReading,
          ),
          settings: settings,
        );
      case AppRoutes.history:
        return MaterialPageRoute<void>(
          builder: (BuildContext context) => HistoryScreen(
            readings: _readings,
            onDeleteReading: _deleteReading,
          ),
          settings: settings,
        );
      case AppRoutes.faqs:
        return MaterialPageRoute<void>(
          builder: (BuildContext context) => const FaqScreen(),
          settings: settings,
        );
      case AppRoutes.analysis:
        final EcgReading? reading = settings.arguments as EcgReading?;
        return MaterialPageRoute<void>(
          builder: (BuildContext context) => AnalysisScreen(
            reading: reading,
          ),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (BuildContext context) => LandingScreen(
            latestReading: _latestReading,
            isLoading: _isLoading,
          ),
          settings: settings,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CardioLyte',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppRoutes.landing,
      onGenerateRoute: _buildRoute,
    );
  }
}
