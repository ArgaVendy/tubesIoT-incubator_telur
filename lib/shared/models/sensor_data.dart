class SensorData {
  final double temperature;
  final double humidity;
  final int gas;
  final String status;
  final String lampu;
  final String kipas;
  final String api; // 🔥 TAMBAHAN
  final DateTime timestamp;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.gas,
    required this.status,
    required this.lampu,
    required this.kipas,
    required this.api,
    required this.timestamp,
  });

  SensorData copyWith({
    double? temperature,
    double? humidity,
    int? gas,
    String? status,
    String? lampu,
    String? kipas,
    String? api,
    DateTime? timestamp,
  }) {
    return SensorData(
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      gas: gas ?? this.gas,
      status: status ?? this.status,
      lampu: lampu ?? this.lampu,
      kipas: kipas ?? this.kipas,
      api: api ?? this.api,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
