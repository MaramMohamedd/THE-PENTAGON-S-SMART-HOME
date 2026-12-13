
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  DatabaseReference get _alertsRef =>
      FirebaseDatabase.instance.ref('alerts');

  Future<void> _acknowledgeAlert(
    BuildContext context,
    String alertId,
  ) async {
    try {
      await _alertsRef
          .child(alertId)
          .child('acknowledged')
          .set(true);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alert acknowledged successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not acknowledge alert: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatTimestamp(dynamic value) {
    if (value is! num || value <= 0) {
      return 'Date unavailable';
    }

    try {
      final date = DateTime.fromMillisecondsSinceEpoch(
        value.toInt(),
      );

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}  '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return 'Invalid date';
    }
  }

  Color _moduleColor(String module) {
    switch (module) {
      case 'door_module':
        return Colors.purple;
      case 'parking_module':
        return Colors.blue;
      case 'lighting_module':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _moduleName(String module) {
    switch (module) {
      case 'door_module':
        return 'Smart Door';
      case 'parking_module':
        return 'Smart Parking';
      case 'lighting_module':
        return 'Smart Lighting';
      default:
        return module;
    }
  }

  Widget _buildAlertCard(
    BuildContext context,
    String alertId,
    Map<String, dynamic> alert,
  ) {
    final module = alert['module']?.toString() ?? 'Unknown module';
    final type = alert['type']?.toString() ?? 'Unknown alert';
    final message = alert['message']?.toString() ?? 'No message';
    final acknowledged = alert['acknowledged'] == true;

    final color = _moduleColor(module);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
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
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _moduleName(module),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Icon(
                  acknowledged
                      ? Icons.check_circle
                      : Icons.error,
                  color: acknowledged ? Colors.green : Colors.red,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              type,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  size: 15,
                  color: Colors.grey,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _formatTimestamp(alert['timestamp']),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Text(
                  acknowledged ? 'Acknowledged' : 'New',
                  style: TextStyle(
                    color: acknowledged ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (!acknowledged) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _acknowledgeAlert(
                    context,
                    alertId,
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Acknowledge'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: _alertsRef.onValue,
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
                'Unable to load alerts.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final value = snapshot.data?.snapshot.value;

        if (value == null) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 55,
                  color: Colors.grey,
                ),
                SizedBox(height: 12),
                Text('No alerts available.'),
              ],
            ),
          );
        }

        if (value is! Map) {
          return const Center(
            child: Text('Invalid alerts data format.'),
          );
        }

        final alerts = <MapEntry<String, Map<String, dynamic>>>[];

        value.forEach((key, item) {
          if (item is Map) {
            alerts.add(
              MapEntry(
                key.toString(),
                Map<String, dynamic>.from(item),
              ),
            );
          }
        });

        alerts.sort((a, b) {
          final aTime = a.value['timestamp'];
          final bTime = b.value['timestamp'];

          final aTimestamp = aTime is num ? aTime.toInt() : 0;
          final bTimestamp = bTime is num ? bTime.toInt() : 0;

          return bTimestamp.compareTo(aTimestamp);
        });

        final newCount = alerts.where(
          (entry) => entry.value['acknowledged'] != true,
        ).length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'System Alerts',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Monitor notifications from your smart home modules.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF087E8B),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active,
                    color: Colors.white,
                    size: 30,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Unacknowledged Alerts',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '$newCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${alerts.length} total',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (alerts.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: Text('No alerts available.'),
                ),
              )
            else
              ...alerts.map(
                (entry) => _buildAlertCard(
                  context,
                  entry.key,
                  entry.value,
                ),
              ),
          ],
        );
      },
    );
  }
}
