class DeviceInfo {
  final int batteryPercent; // 0-100
  final String deviceName;
  final String osVersion;

  const DeviceInfo({
    required this.batteryPercent,
    required this.deviceName,
    required this.osVersion,
  });

  factory DeviceInfo.fromMap(Map<String, Object?> map) => DeviceInfo(
        batteryPercent: (map['battery'] as num).toInt(),
        deviceName: map['deviceName'] as String,
        osVersion: map['osVersion'] as String,
      );

  Map<String, Object?> toMap() => {
        'battery': batteryPercent,
        'deviceName': deviceName,
        'osVersion': osVersion,
      };
}

class GyroscopeEvent {
  final double x;
  final double y;
  final double z;

  const GyroscopeEvent(this.x, this.y, this.z);

  factory GyroscopeEvent.fromList(List<dynamic> values) => GyroscopeEvent(
        (values[0] as num).toDouble(),
        (values[1] as num).toDouble(),
        (values[2] as num).toDouble(),
      );

  List<double> toList() => [x, y, z];
}

