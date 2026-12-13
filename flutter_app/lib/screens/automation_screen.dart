
import 'package:flutter/material.dart';

import '../models/device_module.dart';
import '../services/device_service.dart';

class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
  final Map<String, Map<String, dynamic>> _drafts = {};
  final Set<String> _dirtyModules = {};
  final Set<String> _savingModules = {};

  Map<String, dynamic> _getSettings(
    DeviceModule module,
    Map<String, dynamic> defaults,
  ) {
    if (!_drafts.containsKey(module.id)) {
      _drafts[module.id] = {
        ...defaults,
        ...module.settings,
      };
    }

    return _drafts[module.id]!;
  }

  void _changeSetting(
    String moduleId,
    String key,
    dynamic value,
  ) {
    setState(() {
      _drafts[moduleId]![key] = value;
      _dirtyModules.add(moduleId);
    });
  }

  Future<void> _saveSettings(
    String moduleId,
  ) async {
    if (_savingModules.contains(moduleId)) return;

    setState(() {
      _savingModules.add(moduleId);
    });

    try {
      await DeviceService.instance.setValue(
        moduleId,
        'settings',
        Map<String, dynamic>.from(_drafts[moduleId]!),
      );

      if (!mounted) return;

      setState(() {
        _dirtyModules.remove(moduleId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved to Firebase.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save settings: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingModules.remove(moduleId);
        });
      }
    }
  }

  Widget _numberSetting({
    required String moduleId,
    required String key,
    required String title,
    required String description,
    required Map<String, dynamic> settings,
    required int min,
    required int max,
    required String unit,
  }) {
    final rawValue = settings[key];
    final value = rawValue is num ? rawValue.toInt() : min;
    final safeValue = value.clamp(min, max);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '$safeValue $unit',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF087E8B),
                ),
              ),
            ],
          ),
          Text(
            description,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          Slider(
            value: safeValue.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (newValue) {
              _changeSetting(
                moduleId,
                key,
                newValue.round(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _moduleCard({
    required DeviceModule module,
    required String title,
    required IconData icon,
    required Map<String, dynamic> defaults,
    required List<Widget> children,
  }) {
    final isDirty = _dirtyModules.contains(module.id);
    final isSaving = _savingModules.contains(module.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF087E8B),
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isDirty)
                  const Text(
                    'Unsaved changes',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
            const Divider(height: 25),
            ...children,
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isDirty && !isSaving
                    ? () => _saveSettings(module.id)
                    : null,
                icon: isSaving
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  isSaving ? 'Saving...' : 'Save Settings',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF087E8B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModule(
    DeviceModule module,
  ) {
    switch (module.id) {
      case 'door_module':
        final settings = _getSettings(module, {
          'autoLock': true,
          'autoLockSeconds': 5,
          'authTimeoutSeconds': 15,
          'buzzerSeconds': 3,
        });

        return _moduleCard(
          module: module,
          title: 'Smart Door',
          icon: Icons.door_front_door,
          defaults: {
            'autoLock': true,
            'autoLockSeconds': 5,
            'authTimeoutSeconds': 15,
            'buzzerSeconds': 3,
          },
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Automatic Locking',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Automatically lock the door after unlocking.',
              ),
              value: settings['autoLock'] == true,
              onChanged: (value) {
                _changeSetting(
                  module.id,
                  'autoLock',
                  value,
                );
              },
            ),
            _numberSetting(
              moduleId: module.id,
              key: 'autoLockSeconds',
              title: 'Auto-lock Duration',
              description: 'Time before the door locks automatically.',
              settings: settings,
              min: 1,
              max: 60,
              unit: 'sec',
            ),
            _numberSetting(
              moduleId: module.id,
              key: 'authTimeoutSeconds',
              title: 'Authentication Timeout',
              description: 'Maximum time to complete authentication.',
              settings: settings,
              min: 5,
              max: 60,
              unit: 'sec',
            ),
            _numberSetting(
              moduleId: module.id,
              key: 'buzzerSeconds',
              title: 'Buzzer Duration',
              description: 'How long the buzzer remains active.',
              settings: settings,
              min: 1,
              max: 10,
              unit: 'sec',
            ),
          ],
        );

      case 'parking_module':
        final settings = _getSettings(module, {
          'openDistanceCm': 15,
          'closeDelaySeconds': 3,
        });

        return _moduleCard(
          module: module,
          title: 'Smart Parking',
          icon: Icons.local_parking,
          defaults: {
            'openDistanceCm': 15,
            'closeDelaySeconds': 3,
          },
          children: [
            _numberSetting(
              moduleId: module.id,
              key: 'openDistanceCm',
              title: 'Opening Distance',
              description: 'Distance at which the barrier opens.',
              settings: settings,
              min: 2,
              max: 400,
              unit: 'cm',
            ),
            _numberSetting(
              moduleId: module.id,
              key: 'closeDelaySeconds',
              title: 'Closing Delay',
              description: 'Delay before the barrier closes.',
              settings: settings,
              min: 1,
              max: 60,
              unit: 'sec',
            ),
          ],
        );

      case 'lighting_module':
        final settings = _getSettings(module, {
          'darkThreshold': 1500,
          'autoBrightness': 100,
          'dimBrightness': 30,
          'manualBrightness': 50,
        });

        return _moduleCard(
          module: module,
          title: 'Smart Lighting',
          icon: Icons.lightbulb,
          defaults: {
            'darkThreshold': 1500,
            'autoBrightness': 100,
            'dimBrightness': 30,
            'manualBrightness': 50,
          },
          children: [
            _numberSetting(
              moduleId: module.id,
              key: 'darkThreshold',
              title: 'Darkness Threshold',
              description: 'Light sensor level used to detect darkness.',
              settings: settings,
              min: 0,
              max: 4095,
              unit: '',
            ),
            _numberSetting(
              moduleId: module.id,
              key: 'autoBrightness',
              title: 'Automatic Brightness',
              description: 'Brightness used in automatic mode.',
              settings: settings,
              min: 0,
              max: 100,
              unit: '%',
            ),
            _numberSetting(
              moduleId: module.id,
              key: 'dimBrightness',
              title: 'Dim Brightness',
              description: 'Brightness used in dim mode.',
              settings: settings,
              min: 0,
              max: 100,
              unit: '%',
            ),
            _numberSetting(
              moduleId: module.id,
              key: 'manualBrightness',
              title: 'Manual Brightness',
              description: 'Brightness used in manual mode.',
              settings: settings,
              min: 0,
              max: 100,
              unit: '%',
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DeviceModule>>(
      stream: DeviceService.instance.watchAll(),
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
                'Unable to load automation settings.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final modules = snapshot.data ?? [];

        if (modules.isEmpty) {
          return const Center(
            child: Text('No device modules available.'),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Automation Settings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Configure how your smart home devices behave.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            ...modules.map(_buildModule),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }
}
