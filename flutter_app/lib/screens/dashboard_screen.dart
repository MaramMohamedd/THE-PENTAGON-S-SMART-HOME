
import 'package:flutter/material.dart';

import '../models/device_module.dart';
import '../services/device_service.dart';
import '../widgets/device_summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final Stream<List<DeviceModule>> _devicesStream;

  @override
  void initState() {
    super.initState();
    _devicesStream = DeviceService.instance.watchAll();
  }

  String _value(dynamic value, {String fallback = 'N/A'}) {
    return value == null ? fallback : value.toString();
  }

  List<String> _doorReadings(DeviceModule d) {
    return [
      'User: ${_value(d.auth['userName'], fallback: 'None')}',
      'Authentication: ${_value(d.auth['status'])}',
      'Door: ${d.state['locked'] == true ? 'LOCKED' : 'UNLOCKED'}',
      'Buzzer: ${d.state['buzzerOn'] == true ? 'ON' : 'OFF'}',
      'Button: ${d.sensors['buttonPressed'] == true ? 'Pressed' : 'Not pressed'}',
    ];
  }

  List<String> _parkingReadings(DeviceModule d) {
    return [
      'Distance: ${_value(d.sensors['distanceCm'])} cm',
      'Sensor: ${d.sensors['sensorOk'] == true ? 'OK' : 'Error'}',
      'Vehicle: ${d.state['carDetected'] == true ? 'Detected' : 'Not detected'}',
      'Barrier: ${d.state['barrierOpen'] == true ? 'OPEN' : 'CLOSED'}',
    ];
  }

  List<String> _lightingReadings(DeviceModule d) {
    return [
      'Light level: ${_value(d.sensors['lightLevel'])}',
      'Sensor: ${d.sensors['sensorOk'] == true ? 'OK' : 'Error'}',
      'Light: ${d.state['lightOn'] == true ? 'ON' : 'OFF'}',
      'Brightness: ${_value(d.state['brightness'])}%',
      'Mode: ${_value(d.commands['mode'])}',
    ];
  }

  Widget _buildDashboard(List<DeviceModule> devices) {
    final byId = {
      for (final device in devices) device.id: device,
    };

    final door = byId['door_module']!;
    final parking = byId['parking_module']!;
    final lighting = byId['lighting_module']!;

    final onlineCount = devices.where((d) => d.online).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome Home 👋',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172B4D),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Here is your smart home overview.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 22),

          // Overall system status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF087E8B),
                  Color(0xFF064B61),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.home_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Smart Home Status',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '$onlineCount / 3 Modules Online',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Live Firebase readings',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Your Devices',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172B4D),
            ),
          ),
          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
            children: [
              DeviceSummaryCard(
                title: 'Smart Door',
                subtitle: 'Access control',
                icon: Icons.fingerprint,
                color: Colors.purple,
                status: door.online ? 'Online' : 'Offline',
                isOnline: door.online,
                readings: _doorReadings(door),
              ),
              DeviceSummaryCard(
                title: 'Smart Parking',
                subtitle: 'Parking management',
                icon: Icons.local_parking,
                color: Colors.blue,
                status: parking.online ? 'Online' : 'Offline',
                isOnline: parking.online,
                readings: _parkingReadings(parking),
              ),
              DeviceSummaryCard(
                title: 'Smart Lighting',
                subtitle: 'Home illumination',
                icon: Icons.lightbulb_outline,
                color: Colors.orange,
                status: lighting.online ? 'Online' : 'Offline',
                isOnline: lighting.online,
                readings: _lightingReadings(lighting),
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            'Live Monitoring',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172B4D),
            ),
          ),
          const SizedBox(height: 10),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Text(
              'Device readings update automatically when Firebase data changes. '
              'Sensor history is available in the History tab.',
              style: TextStyle(fontSize: 13),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DeviceModule>>(
      stream: _devicesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Unable to load device data.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: Text('No device data available.'),
          );
        }

        return _buildDashboard(snapshot.data!);
      },
    );
  }
}
