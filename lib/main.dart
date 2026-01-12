import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/services/navigation_service.dart';
import 'core/services/mqtt_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔌 MQTT CONNECT SATU KALI
  final mqtt = MqttService();
  await mqtt.connect();

  runApp(
    ChangeNotifierProvider(
      create: (_) => NavigationService(),
      child: const TelorPemecahApp(),
    ),
  );
}
