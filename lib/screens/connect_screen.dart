import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mqtt_provider.dart';
import 'dashboard_screen.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hostController = TextEditingController(text: '10.0.2.2'); // Default emulator
  final _portController = TextEditingController(text: '1883');
  final _userController = TextEditingController();
  final _passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final mqttProvider = Provider.of<MqttProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('MQTT Broker Connection')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _hostController,
                  decoration: const InputDecoration(labelText: 'Broker Host / IP Address'),
                  validator: (value) => value!.isEmpty ? 'Host tidak boleh kosong' : null,
                ),
                TextFormField(
                  controller: _portController,
                  decoration: const InputDecoration(labelText: 'Port'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty ? 'Port tidak boleh kosong' : null,
                ),
                TextFormField(
                  controller: _userController,
                  decoration: const InputDecoration(labelText: 'Username (Opsional)'),
                ),
                TextFormField(
                  controller: _passController,
                  decoration: const InputDecoration(labelText: 'Password (Opsional)'),
                  obscureText: true,
                ),
                const SizedBox(height: 30),
                mqttProvider.isConnecting
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            bool success = await mqttProvider.connect(
                              host: _hostController.text.trim(),
                              port: int.parse(_portController.text.trim()),
                              username: _userController.text.trim(),
                              password: _passController.text.trim(),
                            );
                            if (success) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('⚠️ Gagal terhubung ke MQTT Broker!')),
                              );
                            }
                          }
                        },
                        child: const Text('Connect to Broker'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}