import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/services/mqtt_service.dart';
import '../../core/services/calculation_service.dart';
import '../../core/services/event_log_service.dart';
import '../../shared/models/sensor_data.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final MqttService mqtt = MqttService();

  final List<SensorData> history = [];
  StreamSubscription<SensorData>? _sub;

  @override
  void initState() {
    super.initState();

    // ✅ LISTEN KE sensorStream (BUKAN dataStream)
    _sub = mqtt.sensorStream.listen((SensorData data) {
      // Simpan data ke history (1 jam terakhir)
      history.add(
        SensorData(
          temperature: data.temperature,
          humidity: data.humidity, // jika belum ada, default 0 di model
          gas: data.gas,
          status: data.status,
          lampu: data.lampu,
          kipas: data.kipas,
          api: data.api,
          timestamp: DateTime.now(),
        ),
      );

      // simpan hanya 1 jam terakhir
      history.removeWhere(
        (e) => DateTime.now().difference(e.timestamp).inMinutes > 60,
      );

      // contoh event log suhu tinggi
      if (data.temperature > 38) {
        EventLogService.add(
          'Alarm suhu',
          'Suhu tinggi ${data.temperature.toStringAsFixed(1)}°C',
        );
      }

      setState(() {});
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avgTemp = CalculationService
        .averageTemperatureLastHour(history)
        .toStringAsFixed(1);

    final avgHum = CalculationService
        .averageHumidityLastHour(history)
        .toStringAsFixed(1);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REPORT',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),

          /// ================= TOP SECTION =================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// LEFT SIDE
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'One Hour Average',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Temperature',
                            value: avgTemp,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Humidity',
                            value: avgHum,
                            valueColor: Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Eggs',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: const [
                        Expanded(
                          child: _StatCard(
                            title: 'Active',
                            value: '120', // placeholder
                            valueColor: Colors.blue,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Hatched',
                            value: '100', // placeholder
                            valueColor: Colors.yellow,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              /// RIGHT SIDE CHART (placeholder)
              Expanded(
                flex: 3,
                child: Container(
                  height: 260,
                  padding: const EdgeInsets.all(16),
                  decoration: _box(),
                  child: Column(
                    children: const [
                      Text(
                        'One Hour Average',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 16),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Chart Placeholder',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          /// ================= EVENT LOG =================
          const Text(
            'Event Log',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: _box(),
            child: Column(
              children: EventLogService.logs
                  .map(
                    (e) => Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(e.event)),
                            Expanded(
                              child: Text(
                                '${e.description} '
                                '(${e.time.hour}:${e.time.minute.toString().padLeft(2, '0')})',
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= COMPONENTS =================

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;

  const _StatCard({
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _box() => BoxDecoration(
      color: const Color(0xFF9FA58E),
      borderRadius: BorderRadius.circular(16),
    );
