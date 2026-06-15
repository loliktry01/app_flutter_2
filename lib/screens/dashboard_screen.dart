import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/mqtt_provider.dart';
import 'connect_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mqttProvider = Provider.of<MqttProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('IoT Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            onPressed: () {
              mqttProvider.disconnect();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ConnectScreen()));
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Real-time Telemetry
            Row(
              children: [
                Expanded(
                  child: _buildTelemetryCard(
                    title: 'Temperature',
                    value: '${mqttProvider.temperature.toStringAsFixed(1)} °C',
                    icon: Icons.thermostat,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTelemetryCard(
                    title: 'Humidity',
                    value: '${mqttProvider.humidity.toStringAsFixed(1)} %',
                    icon: Icons.water_drop,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section 2: Smart Recommendation Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blueGrey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Smart System Recommendation:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(mqttProvider.recommendation, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 3: Actuator Control
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: SwitchListTile(
                title: const Text('LED Actuator Device Control', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(mqttProvider.ledState ? 'Status: ON (Payload 1)' : 'Status: OFF (Payload 0)'),
                secondary: Icon(Icons.lightbulb, color: mqttProvider.ledState ? Colors.yellow.shade700 : Colors.grey),
                value: mqttProvider.ledState,
                onChanged: (bool value) {
                  mqttProvider.toggleLed(value);
                },
              ),
            ),
            const SizedBox(height: 24),

            // Section 4: Chart Analytical
            const Text('Historical Trends (Last 15 Logs)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: mqttProvider.historicalLogs.isEmpty
                  ? const Center(child: Text('Belum ada logs tersimpan.'))
                  : LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: true),
                        lineBarsData: [
                          LineChartBarData(
                            spots: mqttProvider.historicalLogs
                                .asMap()
                                .entries
                                .map((e) => FlSpot(e.key.toDouble(), e.value.payloadValue))
                                .toList(),
                            isCurved: true,
                            barWidth: 3,
                            color: Colors.indigo,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryCard({required String title, required String value, required IconData icon, required Color color}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}