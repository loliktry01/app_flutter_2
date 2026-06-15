import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../models/sensor_log.dart';
import '../services/db_helper.dart';

class MqttProvider with ChangeNotifier {
  MqttServerClient? _client;
  final DbHelper _dbHelper = DbHelper();

  bool _isConnected = false;
  bool _isConnecting = false;
  double _temperature = 0.0;
  double _humidity = 0.0;
  bool _ledState = false;
  String _recommendation = "Menerima data...";
  List<SensorLog> _historicalLogs = [];

  // Getters
  bool get isConnected => _isConnected;
  bool get isConnecting => _isConnecting;
  double get temperature => _temperature;
  double get humidity => _humidity;
  bool get ledState => _ledState;
  String get recommendation => _recommendation;
  List<SensorLog> get historicalLogs => _historicalLogs;

  Future<bool> connect({
    required String host,
    required int port,
    required String username,
    required String password,
  }) async {
    _isConnecting = true;
    notifyListeners();

    // Inisialisasi MQTT Client unik berdasarkan timestamp agar tidak conflict id
    String clientId = 'flutter_android_${DateTime.now().millisecondsSinceEpoch}';
    _client = MqttServerClient.withPort(host, clientId, port);
    _client!.logging(on: false);
    _client!.keepAlivePeriod = 20;
    _client!.onDisconnected = _onDisconnected;

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    if (username.isNotEmpty && password.isNotEmpty) {
      connMessage.authenticateAs(username, password);
    }
    _client!.connectionMessage = connMessage;

    try {
      await _client!.connect();
    } catch (e) {
      debugPrint('MQTT Connection Exception: $e');
      _disconnectAndCleanup();
      return false;
    }

    if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
      _isConnected = true;
      _isConnecting = false;
      notifyListeners();

      // Otomatis Subscribe ke Topik sesuai spesifikasi teknis
      _client!.subscribe('polines/data/sensor/suhu', MqttQos.atMostOnce);
      _client!.subscribe('polines/data/sensor/humidity', MqttQos.atMostOnce);

      // Listen Data Stream
      _client!.updates!.listen(_onMessageReceived);
      
      // Ambil data awal dari database untuk chart
      loadLogs();
      return true;
    } else {
      _disconnectAndCleanup();
      return false;
    }
  }

  void _onMessageReceived(List<MqttReceivedMessage<MqttMessage>> event) async {
    final MqttPublishMessage recMessage = event[0].payload as MqttPublishMessage;
    final String topic = event[0].topic;
    final String payload = MqttPublishPayload.bytesToStringAsString(recMessage.payload.message);

    double? numericValue = double.tryParse(payload);
    if (numericValue == null) return;

    if (topic == 'polines/data/sensor/suhu') {
      _temperature = numericValue;
      await _saveAndLog('suhu', numericValue);
    } else if (topic == 'polines/data/sensor/humidity') {
      _humidity = numericValue;
      await _saveAndLog('humidity', numericValue);
    }

    _runRuleEngine();
    notifyListeners();
  }

  Future<void> _saveAndLog(String type, double value) async {
    SensorLog newLog = SensorLog(
      timestamp: DateTime.now(),
      sensorType: type,
      payloadValue: value,
    );
    await _dbHelper.insertLog(newLog);
    await loadLogs(); // Refresh chart data secara real-time
  }

  // Client-side Automated Rule Engine
  void _runRuleEngine() {
    if (_temperature > 32.0 && _humidity > 70.0) {
      _recommendation = "⚠️ Ruangan sangat panas & lembap! Segera nyalakan AC atau Exhaust Fan.";
    } else if (_humidity > 75.0) {
      _recommendation = "💦 Ruangan terlalu lembap. Pertimbangkan menyalakan exhaust fan.";
    } else if (_temperature > 30.0) {
      _recommendation = "🔥 Suhu agak hangat. Pastikan ventilasi udara terbuka.";
    } else {
      _recommendation = "✅ Kondisi lingkungan aman dan ideal.";
    }
  }

  // Outbound Command: Kontrol LED Aktuator (QoS 1)
  void toggleLed(bool value) {
    if (!_isConnected || _client == null) return;
    _ledState = value;
    final String payload = _ledState ? '1' : '0';
    
    final builder = MqttClientPayloadBuilder();
    builder.addString(payload);
    
    _client!.publishMessage('polines/data/led', MqttQos.atLeastOnce, builder.payload!);
    notifyListeners();
  }

  Future<void> loadLogs() async {
    _historicalLogs = await _dbHelper.getLogs(limit: 15);
    notifyListeners();
  }

  void _onDisconnected() {
    _disconnectAndCleanup();
  }

  void disconnect() {
    _client?.disconnect();
    _disconnectAndCleanup();
  }

  void _disconnectAndCleanup() {
    _isConnected = false;
    _isConnecting = false;
    _client = null;
    notifyListeners();
  }
}