import 'package:firebase_database/firebase_database.dart';

import '../models/device_module.dart';

class DeviceService {
  DeviceService._();

  static final DeviceService instance = DeviceService._();

  final DatabaseReference _database =
      FirebaseDatabase.instance.ref();

  static const List<String> moduleIds = [
    'door_module',
    'parking_module',
    'lighting_module',
  ];

  // Listen to all three modules in real time.
  Stream<List<DeviceModule>> watchAll() {
    return _database.child('devices').onValue.map((event) {
      final value = event.snapshot.value;

      final Map<String, dynamic> root =
          value is Map
              ? Map<String, dynamic>.from(value)
              : {};

      return moduleIds.map((id) {
        return DeviceModule.fromMap(id, root[id]);
      }).toList();
    });
  }

  // Listen to a user's role from Firebase.
  Stream<String?> watchRole(String uid) {
    return _database.child('roles/$uid').onValue.map((event) {
      final value = event.snapshot.value;

      return value is String ? value : null;
    });
  }

  // Write a value to a specific device path.
  Future<void> setValue(
    String moduleId,
    String path,
    dynamic value,
  ) async {
    if (!moduleIds.contains(moduleId)) {
      throw ArgumentError('Unknown device module: $moduleId');
    }

    await _database
        .child('devices/$moduleId/$path')
        .set(value);
  }
}