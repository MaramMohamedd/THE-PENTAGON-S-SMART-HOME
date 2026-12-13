class DeviceModule {
  final String id;
  final Map<String, dynamic> sensors;
  final Map<String, dynamic> auth;
  final Map<String, dynamic> commands;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> state;
  final Map<String, dynamic> status;

  const DeviceModule({
    required this.id,
    required this.sensors,
    required this.auth,
    required this.commands,
    required this.settings,
    required this.state,
    required this.status,
  });

  static Map<String, dynamic> _toMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  factory DeviceModule.fromMap(String id, dynamic value) {
    final data = _toMap(value);

    return DeviceModule(
      id: id,
      sensors: _toMap(data['sensors']),
      auth: _toMap(data['auth']),
      commands: _toMap(data['commands']),
      settings: _toMap(data['settings']),
      state: _toMap(data['state']),
      status: _toMap(data['status']),
    );
  }

  /// Last heartbeat received from the hardware, in Unix milliseconds.
  int get lastSeen {
    final value = status['lastSeen'];
    return value is num ? value.toInt() : 0;
  }

  /// A module is online if its last heartbeat was received
  /// within the last 30 seconds.
  bool get online {
    if (lastSeen <= 0) return false;

    final now = DateTime.now().millisecondsSinceEpoch;
    const heartbeatTimeoutMs = 30000;

    return now - lastSeen <= heartbeatTimeoutMs;
  }
}
