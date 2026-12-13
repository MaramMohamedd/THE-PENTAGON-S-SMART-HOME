
import 'package:flutter/material.dart';

import '../models/device_module.dart';
import '../services/device_service.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  late final Stream<List<DeviceModule>> _devicesStream;

  double? _brightnessDraft;

  @override
  void initState() {
    super.initState();
    _devicesStream = DeviceService.instance.watchAll();
  }

  Future<void> _sendCommand(
    String moduleId,
    String path,
    dynamic value,
  ) async {
    try {
      await DeviceService.instance.setValue(moduleId, path, value);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Command sent: $value'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send command: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _statusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moduleHeader(
    String title,
    IconData icon,
    Color color,
    DeviceModule device,
  ) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Icon(
          Icons.circle,
          size: 10,
          color: device.online ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 5),
        Text(
          device.online ? 'Online' : 'Offline',
          style: TextStyle(
            color: device.online ? Colors.green : Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _commandButton({
    required String label,
    required VoidCallback? onPressed,
    bool selected = false,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected
            ? const Color(0xFF087E8B)
            : Colors.white,
        foregroundColor: selected
            ? Colors.white
            : const Color(0xFF087E8B),
        side: const BorderSide(color: Color(0xFF087E8B)),
      ),
      child: Text(label),
    );
  }

  Widget _doorCard(DeviceModule door) {
    final locked = door.state['locked'] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _moduleHeader(
              'Smart Door',
              Icons.lock_outline,
              Colors.purple,
              door,
            ),
            const Divider(height: 25),
            _statusRow('Door state', locked ? 'LOCKED' : 'UNLOCKED'),
            _statusRow(
              'Authentication',
              '${door.auth['status'] ?? 'IDLE'}',
            ),
            _statusRow(
              'User',
              '${door.auth['userName'] ?? 'None'}',
            ),
            _statusRow(
              'Buzzer',
              door.state['buzzerOn'] == true ? 'ON' : 'OFF',
            ),
            const SizedBox(height: 12),
            const Text(
              'Door controls',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _commandButton(
                  label: 'Lock',
                  selected: locked,
                  onPressed: door.online
                      ? () => _sendCommand(
                            'door_module',
                            'commands/lock',
                            'LOCK',
                          )
                      : null,
                ),
                _commandButton(
                  label: 'Unlock',
                  selected: !locked,
                  onPressed: door.online
                      ? () => _sendCommand(
                            'door_module',
                            'commands/lock',
                            'UNLOCK',
                          )
                      : null,
                ),
              ],
            ),
            if (!door.online)
              const Text(
                'Controls are disabled until the door module is online.',
                style: TextStyle(color: Colors.orange, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Widget _parkingCard(DeviceModule parking) {
    final barrierOpen = parking.state['barrierOpen'] == true;
    final currentCommand = parking.commands['barrier']?.toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _moduleHeader(
              'Smart Parking',
              Icons.local_parking,
              Colors.blue,
              parking,
            ),
            const Divider(height: 25),
            _statusRow(
              'Distance',
              '${parking.sensors['distanceCm'] ?? 'N/A'} cm',
            ),
            _statusRow(
              'Sensor',
              parking.sensors['sensorOk'] == true ? 'OK' : 'Error',
            ),
            _statusRow(
              'Vehicle',
              parking.state['carDetected'] == true
                  ? 'Detected'
                  : 'Not detected',
            ),
            _statusRow(
              'Barrier state',
              barrierOpen ? 'OPEN' : 'CLOSED',
            ),
            const SizedBox(height: 12),
            const Text(
              'Barrier controls',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _commandButton(
                  label: 'Auto',
                  selected: currentCommand == 'AUTO',
                  onPressed: parking.online
                      ? () => _sendCommand(
                            'parking_module',
                            'commands/barrier',
                            'AUTO',
                          )
                      : null,
                ),
                _commandButton(
                  label: 'Open',
                  selected: currentCommand == 'OPEN',
                  onPressed: parking.online
                      ? () => _sendCommand(
                            'parking_module',
                            'commands/barrier',
                            'OPEN',
                          )
                      : null,
                ),
                _commandButton(
                  label: 'Close',
                  selected: currentCommand == 'CLOSE',
                  onPressed: parking.online
                      ? () => _sendCommand(
                            'parking_module',
                            'commands/barrier',
                            'CLOSE',
                          )
                      : null,
                ),
              ],
            ),
            if (!parking.online)
              const Text(
                'Controls are disabled until the parking module is online.',
                style: TextStyle(color: Colors.orange, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Widget _lightingCard(DeviceModule lighting) {
    final currentCommand = lighting.commands['mode']?.toString();
    final brightness = _brightnessDraft ??
        ((lighting.settings['manualBrightness'] as num?)?.toDouble() ?? 50);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _moduleHeader(
              'Smart Lighting',
              Icons.lightbulb_outline,
              Colors.orange,
              lighting,
            ),
            const Divider(height: 25),
            _statusRow(
              'Light level',
              '${lighting.sensors['lightLevel'] ?? 'N/A'}',
            ),
            _statusRow(
              'Sensor',
              lighting.sensors['sensorOk'] == true ? 'OK' : 'Error',
            ),
            _statusRow(
              'Light state',
              lighting.state['lightOn'] == true ? 'ON' : 'OFF',
            ),
            _statusRow(
              'Actual brightness',
              '${lighting.state['brightness'] ?? 'N/A'}%',
            ),
            const SizedBox(height: 12),
            const Text(
              'Lighting mode',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _commandButton(
                  label: 'Auto',
                  selected: currentCommand == 'AUTO',
                  onPressed: lighting.online
                      ? () => _sendCommand(
                            'lighting_module',
                            'commands/mode',
                            'AUTO',
                          )
                      : null,
                ),
                _commandButton(
                  label: 'Manual',
                  selected: currentCommand == 'MANUAL',
                  onPressed: lighting.online
                      ? () => _sendCommand(
                            'lighting_module',
                            'commands/mode',
                            'MANUAL',
                          )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Manual brightness',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('${brightness.round()}%'),
              ],
            ),
            Slider(
              value: brightness.clamp(0, 100),
              min: 0,
              max: 100,
              divisions: 100,
              activeColor: const Color(0xFF087E8B),
              onChanged: lighting.online
                  ? (value) {
                      setState(() {
                        _brightnessDraft = value;
                      });
                    }
                  : null,
              onChangeEnd: lighting.online
                  ? (value) async {
                      await _sendCommand(
                        'lighting_module',
                        'settings/manualBrightness',
                        value.round(),
                      );

                      if (mounted) {
                        setState(() {
                          _brightnessDraft = null;
                        });
                      }
                    }
                  : null,
            ),
            if (!lighting.online)
              const Text(
                'Controls are disabled until the lighting module is online.',
                style: TextStyle(color: Colors.orange, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDevices(List<DeviceModule> devices) {
    final byId = {
      for (final device in devices) device.id: device,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Device Controls',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Monitor and control your smart home modules.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 20),
        _doorCard(byId['door_module']!),
        _parkingCard(byId['parking_module']!),
        _lightingCard(byId['lighting_module']!),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DeviceModule>>(
      stream: _devicesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Unable to load devices.\n${snapshot.error}',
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

        return _buildDevices(snapshot.data!);
      },
    );
  }
}
