
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  DatabaseReference get _historyRef =>
      FirebaseDatabase.instance.ref('history');

  String _formatTimestamp(dynamic value) {
    if (value is! num || value <= 0) {
      return 'Date unavailable';
    }

    final date = DateTime.fromMillisecondsSinceEpoch(
      value.toInt(),
    );

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}  '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}:'
        '${date.second.toString().padLeft(2, '0')}';
  }

  String _formatChartTime(dynamic value) {
    if (value is! num || value <= 0) return '';

    final date = DateTime.fromMillisecondsSinceEpoch(
      value.toInt(),
    );

    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> _getReadings(
    dynamic value,
    String module,
    String readingKey,
  ) {
    if (value is! Map) return [];

    final readings = <Map<String, dynamic>>[];

    value.forEach((id, item) {
      if (item is Map) {
        final data = Map<String, dynamic>.from(item);

        readings.add({
          'id': id.toString(),
          'module': module,
          'value': data[readingKey],
          'timestamp': data['timestamp'],
        });
      }
    });

    return readings;
  }

  List<Map<String, dynamic>> _chartReadings(
    List<Map<String, dynamic>> readings,
    String module,
  ) {
    final validReadings = readings.where((reading) {
      return reading['module'] == module &&
          reading['value'] is num &&
          reading['timestamp'] is num &&
          reading['timestamp'] > 0;
    }).toList();

    validReadings.sort((a, b) {
      return (a['timestamp'] as num)
          .compareTo(b['timestamp'] as num);
    });

    // Keep the latest 20 readings for a readable chart.
    if (validReadings.length > 20) {
      return validReadings.sublist(validReadings.length - 20);
    }

    return validReadings;
  }

  Widget _chartCard({
    required String title,
    required String subtitle,
    required List<Map<String, dynamic>> readings,
    required Color color,
    required String unit,
  }) {
    if (readings.isEmpty) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Waiting for timestamped sensor readings.',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final spots = <FlSpot>[];

    for (int i = 0; i < readings.length; i++) {
      spots.add(
        FlSpot(
          i.toDouble(),
          (readings[i]['value'] as num).toDouble(),
        ),
      );
    }

    final maxValue = spots
        .map((spot) => spot.y)
        .reduce((a, b) => a > b ? a : b);

    final maxY = maxValue <= 0 ? 1.0 : maxValue * 1.2;

    final labelInterval = readings.length <= 4
        ? 1
        : (readings.length / 4).ceil();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: maxY,
                  minX: 0,
                  maxX: (readings.length - 1).toDouble() < 1
                      ? 1
                      : (readings.length - 1).toDouble(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(
                    show: false,
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        interval: maxY / 4,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(0),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: labelInterval.toDouble(),
                        getTitlesWidget: (value, meta) {
                          final index = value.round();

                          if (index < 0 ||
                              index >= readings.length ||
                              (value - index).abs() > 0.1) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _formatChartTime(
                                readings[index]['timestamp'],
                              ),
                              style: const TextStyle(fontSize: 9),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: readings.length <= 10,
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),
            Center(
              child: Text(
                'Latest ${readings.length} readings • $unit',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readingCard(Map<String, dynamic> reading) {
    final isParking = reading['module'] == 'parking_module';

    final title = isParking ? 'Smart Parking' : 'Smart Lighting';
    final valueLabel = isParking ? 'Distance' : 'Light Level';
    final unit = isParking ? 'cm' : '';

    final color = isParking ? Colors.blue : Colors.orange;

    final rawValue = reading['value'];
    final value = rawValue is num
        ? rawValue.toString()
        : 'Unavailable';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            isParking ? Icons.local_parking : Icons.lightbulb,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Text(
            '$valueLabel: $value $unit\n'
            '${_formatTimestamp(reading['timestamp'])}',
          ),
        ),
        isThreeLine: true,
        trailing: const Icon(
          Icons.history,
          color: Colors.grey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: _historyRef.onValue,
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
                'Unable to load sensor history.\n${snapshot.error}',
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
                  Icons.history,
                  size: 55,
                  color: Colors.grey,
                ),
                SizedBox(height: 12),
                Text('No sensor history available yet.'),
              ],
            ),
          );
        }

        if (value is! Map) {
          return const Center(
            child: Text('Invalid history data format.'),
          );
        }

        final root = Map<String, dynamic>.from(value);

        final readings = [
          ..._getReadings(
            root['parking_module'],
            'parking_module',
            'distanceCm',
          ),
          ..._getReadings(
            root['lighting_module'],
            'lighting_module',
            'lightLevel',
          ),
        ];

        readings.sort((a, b) {
          final aTime = a['timestamp'];
          final bTime = b['timestamp'];

          final aTimestamp = aTime is num ? aTime.toInt() : 0;
          final bTimestamp = bTime is num ? bTime.toInt() : 0;

          return bTimestamp.compareTo(aTimestamp);
        });

        final parkingReadings = _chartReadings(
          readings,
          'parking_module',
        );

        final lightingReadings = _chartReadings(
          readings,
          'lighting_module',
        );

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Sensor History',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Review previous readings from your smart home sensors.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    'Parking',
                    readings.where(
                      (r) => r['module'] == 'parking_module',
                    ).length,
                    Icons.local_parking,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryCard(
                    'Lighting',
                    readings.where(
                      (r) => r['module'] == 'lighting_module',
                    ).length,
                    Icons.lightbulb,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            const Text(
              'Sensor Charts',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _chartCard(
              title: 'Parking Distance',
              subtitle: 'Distance measured by the parking sensor',
              readings: parkingReadings,
              color: Colors.blue,
              unit: 'cm',
            ),

            _chartCard(
              title: 'Lighting Level',
              subtitle: 'Light intensity measured by the lighting sensor',
              readings: lightingReadings,
              color: Colors.orange,
              unit: 'sensor units',
            ),

            const SizedBox(height: 8),

            const Text(
              'Previous Readings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (readings.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.history,
                      size: 45,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 10),
                    Text('No readings recorded yet.'),
                  ],
                ),
              )
            else
              ...readings.map(_readingCard),
          ],
        );
      },
    );
  }

  Widget _summaryCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$title Readings',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
