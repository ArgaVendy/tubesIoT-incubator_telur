import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/services/mqtt_service.dart';
import '../../shared/models/sensor_data.dart';

class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  final MqttService mqtt = MqttService();

  // ===== MQTT DATA (TETAP) =====
  double suhu = 0;
  String status = '-';
  String gas = '-';

  // ===== CHART DATA =====
  final List<FlSpot> suhuSpots = [];
  int index = 0;

  StreamSubscription<SensorData>? _sub;

  @override
  void initState() {
    super.initState();

    // ✅ LISTEN KE sensorStream
    _sub = mqtt.sensorStream.listen((SensorData data) {
      setState(() {
        suhu = data.temperature;
        status = data.status;
        gas = data.gas.toString();

        suhuSpots.add(FlSpot(index.toDouble(), suhu));
        index++;

        if (suhuSpots.length > 20) {
          suhuSpots.removeAt(0);
        }
      });
    });
  }

  double get avgSuhu {
    if (suhuSpots.isEmpty) return 0;
    return suhuSpots.map((e) => e.y).reduce((a, b) => a + b) /
        suhuSpots.length;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MONITORING',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // ================= ROW 1 =================
          SizedBox(
            height: 340,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// CALENDAR
                Expanded(
                  flex: 2,
                  child: _Box(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        _CalendarHeader(),
                        SizedBox(height: 12),
                        Expanded(child: _CalendarMock()),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                /// AVG + GRAPH
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _SmallCard(
                              title: 'Avg. Temperature',
                              value: '${avgSuhu.toStringAsFixed(2)} °C',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SmallCard(
                              title: 'Status',
                              value: status,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SmallCard(
                              title: 'Gas',
                              value: gas,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: _Box(
                          child: _FilteredChart(spots: suhuSpots),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ================= ROW 2 =================
          SizedBox(
            height: 220,
            child: Row(
              children: const [
                Expanded(child: _Box(title: 'Data')),
                SizedBox(width: 16),
                Expanded(child: _Box(title: 'Minimum & Maksimum')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ===================== BOX =====================
class _Box extends StatelessWidget {
  final Widget? child;
  final String? title;

  const _Box({this.child, this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2F4F2F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title!,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          if (title != null) const SizedBox(height: 12),
          if (child != null) Expanded(child: child!),
        ],
      ),
    );
  }
}

// ===================== CALENDAR HEADER =====================
class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    const months = [
      'JANUARY', 'FEBRUARY', 'MARCH', 'APRIL',
      'MAY', 'JUNE', 'JULY', 'AUGUST',
      'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER'
    ];

    return Text(
      '${months[now.month - 1]} ${now.year}',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// ===================== CALENDAR REAL =====================
class _CalendarMock extends StatelessWidget {
  const _CalendarMock();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final year = now.year;
    final month = now.month;
    final today = now.day;

    final daysInMonth = DateTime(year, month + 1, 0).day;

    return GridView.builder(
      itemCount: daysInMonth,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemBuilder: (_, i) {
        final day = i + 1;
        final isToday = day == today;

        return Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isToday
                ? Colors.orangeAccent
                : const Color(0xFF9FA58E),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$day',
            style: TextStyle(
              fontWeight:
                  isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );
      },
    );
  }
}

// ===================== SMALL CARD =====================
class _SmallCard extends StatelessWidget {
  final String title;
  final String value;

  const _SmallCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF9FA58E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== CHART =====================
class _FilteredChart extends StatelessWidget {
  final List<FlSpot> spots;

  const _FilteredChart({required this.spots});

  @override
  Widget build(BuildContext context) {
    return LineChart(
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
    );
  }
}
