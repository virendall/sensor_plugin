import 'dart:async';
import 'package:sensor_platform_interface/sensor_platform_interface.dart';
export 'package:sensor_platform_interface/src/types.dart';

class Sensor {
  static SensorPlatform get _platform => SensorPlatform.instance;

  Future<DeviceInfo> getDeviceInfo() => _platform.getDeviceInfo();

  Stream<GyroscopeEvent> gyroscopeEvents() => _platform.gyroscopeEvents();

  Future<bool> toggleFlashlight() => _platform.toggleFlashlight();
}
