import '../../shared/models/sensor_data.dart';

class CalculationService {
  static double averageTemperatureLastHour(List<SensorData> data) {
    final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));

    final filtered = data
        .where((d) => d.timestamp.isAfter(oneHourAgo))
        .map((d) => d.temperature)
        .toList();

    if (filtered.isEmpty) return 0;
    return filtered.reduce((a, b) => a + b) / filtered.length;
  }

  static double averageHumidityLastHour(List<SensorData> data) {
    final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));

    final filtered = data
        .where((d) => d.timestamp.isAfter(oneHourAgo))
        .map((d) => d.humidity)
        .toList();

    if (filtered.isEmpty) return 0;
    return filtered.reduce((a, b) => a + b) / filtered.length;
  }
}
