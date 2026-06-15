class SensorLog {
  final int? id;
  final DateTime timestamp;
  final String sensorType;
  final double payloadValue;

  SensorLog({this.id, required this.timestamp, required this.sensorType, required this.payloadValue});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'sensor_type': sensorType,
      'payload_value': payloadValue,
    };
  }

  factory SensorLog.fromMap(Map<String, dynamic> map) {
    return SensorLog(
      id: map['id'],
      timestamp: DateTime.parse(map['timestamp']),
      sensorType: map['sensor_type'],
      payloadValue: map['payload_value'],
    );
  }
}