import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/services/mqtt_service.dart';
import '../../shared/models/sensor_data.dart';

class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  final MqttService mqtt = MqttService();

  // ===== MQTT DATA =====
  String temperature = '-';
  String gas = '-';
  String humidity = '-';
  String statusFan = '-';
  String statusLamp = '-';
  String statusFlame = '-';
  String condition = '-';

  // ===== MANUAL ENDOG =====
  int jumlahEndog = 0;

  // ===== CHART =====
  final List<FlSpot> tempSpots = [];
  int index = 0;

  StreamSubscription<SensorData>? _sub;

  @override
  void initState() {
    super.initState();

    _sub = mqtt.sensorStream.listen((SensorData data) {
      setState(() {
        // ===== SENSOR =====
        temperature = data.temperature.toStringAsFixed(1);
        humidity = data.humidity.toStringAsFixed(1);
        gas = data.gas.toString();

        // ===== STATUS =====
        statusLamp = data.lampu; // ON / OFF
        statusFan = data.kipas;  // ON / OFF
        statusFlame = data.api;  // TERDETEKSI / AMAN
        condition = data.status; // AUTO / MANUAL

        // ===== CHART =====
        tempSpots.add(FlSpot(index.toDouble(), data.temperature));
        index++;
        if (tempSpots.length > 20) {
          tempSpots.removeAt(0);
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DASHBOARD',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          /// ================= ROW 1 =================
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  title: 'Temperature',
                  value: '$temperature °C',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoCard(
                  title: 'Gas',
                  value: gas,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoCard(
                  title: 'Humidity',
                  value: '$humidity %',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoCard(
                  title: 'Jumlah ENDOG',
                  value: jumlahEndog.toString(),
                  withControl: true,
                  onAdd: () => setState(() => jumlahEndog++),
                  onRemove: () {
                    if (jumlahEndog > 0) {
                      setState(() => jumlahEndog--);
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          /// ================= ROW 2 =================
          Row(
            children: [
              Expanded(
                child: StatusCard(
                  title: 'Status Fan',
                  value: statusFan,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatusCard(
                  title: 'Status Lamp',
                  value: statusLamp,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatusCard(
                  title: 'Status Flame',
                  value: statusFlame,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatusCard(
                  title: 'Mode',
                  value: condition,
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          /// ================= CHART =================
          TemperatureChart(spots: tempSpots),
        ],
      ),
    );
  }
}

/// ================= INFO CARD =================
class InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final bool withControl;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  const InfoCard({
    super.key,
    required this.title,
    required this.value,
    this.withControl = false,
    this.onAdd,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF9FA58E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (withControl) ...[
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: onRemove,
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: onAdd,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// ================= STATUS CARD =================
class StatusCard extends StatelessWidget {
  final String title;
  final String value;

  const StatusCard({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDanger = value == 'TERDETEKSI';

    return Container(
      height: 90,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDanger ? Colors.red : const Color(0xFF2F4F2F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= CHART =================
class TemperatureChart extends StatelessWidget {
  final List<FlSpot> spots;

  const TemperatureChart({super.key, required this.spots});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF9FA58E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Real-Time Temperature (°C)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
