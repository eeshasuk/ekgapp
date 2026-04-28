import 'package:shared_preferences/shared_preferences.dart';

import '../models/ecg_models.dart';

class EcgStorageService {
  const EcgStorageService();

  static const String _storageKey = 'cardiolyte_saved_ecg_readings';

  Future<List<EcgReading>> loadReadings() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final List<String> rawReadings = preferences.getStringList(_storageKey) ?? const <String>[];

    return rawReadings
        .map(EcgReading.fromJson)
        .toList()
      ..sort((EcgReading a, EcgReading b) => b.recordedAt.compareTo(a.recordedAt));
  }

  Future<void> saveReadings(List<EcgReading> readings) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final List<String> encoded = readings.map((EcgReading reading) => reading.toJson()).toList();
    await preferences.setStringList(_storageKey, encoded);
  }
}

