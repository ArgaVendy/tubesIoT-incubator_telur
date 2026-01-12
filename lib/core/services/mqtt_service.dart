import 'dart:async';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../../shared/models/sensor_data.dart';

class MqttService {
  static final MqttService _instance = MqttService._internal();
  factory MqttService() => _instance;
  MqttService._internal();

  late MqttServerClient client;

  final String broker = 'broker.hivemq.com';
  final int port = 1883;
  final String clientId = 'flutter_tubes_iot';

  bool _isConnected = false;

  /// 🔥 SATU SUMBER DATA UNTUK SEMUA PAGE
  final StreamController<SensorData> _sensorController =
      StreamController<SensorData>.broadcast();

  SensorData _currentData = SensorData(
    temperature: 0,
    humidity: 0,
    gas: 0,
    status: 'AUTO',
    lampu: 'OFF',
    kipas: 'OFF',
    api: 'AMAN', // 🔥 DEFAULT
    timestamp: DateTime.now(),
  );

  Stream<SensorData> get sensorStream => _sensorController.stream;

  // ================= CONNECT =================
  Future<void> connect() async {
    if (_isConnected) return;

    client = MqttServerClient(broker, clientId);
    client.port = port;
    client.keepAlivePeriod = 20;
    client.logging(on: false);

    client.onConnected = () {
      _isConnected = true;
      print('✅ MQTT Connected');
      _subscribeTopics();
    };

    client.onDisconnected = () {
      _isConnected = false;
      print('❌ MQTT Disconnected');
    };

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);

    client.connectionMessage = connMessage;

    try {
      await client.connect();
      _listen();
    } catch (e) {
      print('❌ MQTT error: $e');
      _isConnected = false;
      client.disconnect();
    }
  }

  // ================= SUBSCRIBE =================
  void _subscribeTopics() {
    if (!_isConnected) return;

    client.subscribe('tubesIoT/suhu', MqttQos.atMostOnce);
    client.subscribe('tubesIoT/gas', MqttQos.atMostOnce);
    client.subscribe('tubesIoT/kelembapan', MqttQos.atMostOnce); // ✅
    client.subscribe('tubesIoT/api', MqttQos.atMostOnce);        // ✅
    client.subscribe('tubesIoT/status', MqttQos.atMostOnce);
    client.subscribe('tubesIoT/lampu', MqttQos.atMostOnce);
    client.subscribe('tubesIoT/kipas', MqttQos.atMostOnce);

    print('📡 MQTT Subscribed: suhu, gas, kelembapan, api, status, lampu, kipas');
  }

  // ================= LISTEN =================
  void _listen() {
    client.updates?.listen((events) {
      if (events.isEmpty) return;

      final recMess = events[0].payload as MqttPublishMessage;
      final payload =
          MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

      final topic = events[0].topic;

      switch (topic) {
        case 'tubesIoT/suhu':
          _currentData = _currentData.copyWith(
            temperature: double.tryParse(payload) ?? 0,
          );
          break;

        case 'tubesIoT/kelembapan':
          _currentData = _currentData.copyWith(
            humidity: double.tryParse(payload) ?? 0,
          );
          break;

        case 'tubesIoT/gas':
          _currentData = _currentData.copyWith(
            gas: int.tryParse(payload) ?? 0,
          );
          break;

        case 'tubesIoT/api':
          _currentData = _currentData.copyWith(
            api: payload,
          );
          break;

        case 'tubesIoT/status':
          _currentData = _currentData.copyWith(
            status: payload,
          );
          break;

        case 'tubesIoT/lampu':
          _currentData = _currentData.copyWith(
            lampu: payload,
          );
          break;

        case 'tubesIoT/kipas':
          _currentData = _currentData.copyWith(
            kipas: payload,
          );
          break;
      }

      _currentData =
          _currentData.copyWith(timestamp: DateTime.now());

      _sensorController.add(_currentData);
    });
  }

  // ================= PUBLISH (CONTROL) =================
  void publish(String topic, String message) {
    if (!_isConnected) return;

    final builder = MqttClientPayloadBuilder()..addString(message);
    client.publishMessage(topic, MqttQos.atMostOnce, builder.payload!);
  }

  void disconnect() {
    if (_isConnected) {
      client.disconnect();
      _isConnected = false;
    }
  }
}
