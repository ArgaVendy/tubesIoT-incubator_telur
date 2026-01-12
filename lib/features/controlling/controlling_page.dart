import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/mqtt_service.dart';
import '../../shared/models/sensor_data.dart';

class ControllingPage extends StatefulWidget {
  const ControllingPage({super.key});

  @override
  State<ControllingPage> createState() => _ControllingPageState();
}

class _ControllingPageState extends State<ControllingPage> {
  final MqttService mqtt = MqttService();

  bool lampOn = false;
  bool fanOn = false;
  bool isManual = false;

  StreamSubscription<SensorData>? _sub;

  @override
  void initState() {
    super.initState();

    _sub = mqtt.sensorStream.listen((SensorData data) {
      setState(() {
        lampOn = data.lampu == 'ON';
        fanOn  = data.kipas == 'ON';
        isManual = data.status == 'MANUAL';
      });
    });
  }

  // ================= MODE =================
  void setAutoMode() {
    mqtt.publish('tubesIoT/control/mode', 'AUTO');
  }

  void setManualMode() {
    mqtt.publish('tubesIoT/control/mode', 'MANUAL');
  }

  // ================= CONTROL =================
  void toggleLamp(bool value) {
    setManualMode();
    mqtt.publish('tubesIoT/control/lampu', value ? 'ON' : 'OFF');
  }

  void toggleFan(bool value) {
    setManualMode();
    mqtt.publish('tubesIoT/control/kipas', value ? 'ON' : 'OFF');
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CONTROLLING',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 24),

            // ================= MODE SWITCH =================
            Row(
              children: [
                const Text(
                  'Mode:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 16),
                ChoiceChip(
                  label: const Text('AUTO'),
                  selected: !isManual,
                  onSelected: (_) => setAutoMode(),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('MANUAL'),
                  selected: isManual,
                  onSelected: (_) => setManualMode(),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ================= RESPONSIVE LAYOUT =================
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 700;

                final cards = [
                  ControlCard(
                    title: 'Lamp',
                    icon: Icons.lightbulb,
                    value: lampOn,
                    enabled: isManual,
                    onChanged: toggleLamp,
                  ),
                  ControlCard(
                    title: 'Fan',
                    icon: Icons.toys,
                    value: fanOn,
                    enabled: isManual,
                    onChanged: toggleFan,
                  ),
                ];

                if (isMobile) {
                  return Column(
                    children: cards
                        .map((c) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: c,
                            ))
                        .toList(),
                  );
                }

                return Row(
                  children: cards
                      .map((c) => Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: c,
                            ),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ================= CONTROL CARD =================
class ControlCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const ControlCard({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF9FA58E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Icon(
            icon,
            size: 72,
            color: value ? Colors.orange : Colors.black45,
          ),
          const SizedBox(height: 16),
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
          ),
          if (!enabled)
            const Text(
              'AUTO MODE',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
        ],
      ),
    );
  }
}
