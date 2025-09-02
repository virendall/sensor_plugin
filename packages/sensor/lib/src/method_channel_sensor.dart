import 'dart:async';
import 'package:flutter/services.dart';
import 'package:sensor_platform_interface/sensor_platform_interface.dart';

class MethodChannelSensor extends SensorPlatform {
  static const MethodChannel _methodChannel = MethodChannel('sensor/device_info');
  static const EventChannel _gyroChannel = EventChannel('sensor/gyroscope');

  @override
  Future<DeviceInfo> getDeviceInfo() async {
    final result = await _methodChannel.invokeMapMethod<String, Object?>('getDeviceInfo');
    if (result == null) {
      throw PlatformException(code: 'NULL', message: 'Null device info');
    }
    return DeviceInfo.fromMap(result);
  }

  @override
  Stream<GyroscopeEvent> gyroscopeEvents() {
    return _gyroChannel
        .receiveBroadcastStream()
        .where((e) => e is List)
        .map((e) => GyroscopeEvent.fromList((e as List).cast()));
  }

  @override
  Future<bool> toggleFlashlight() async {
    final result = await _methodChannel.invokeMethod<bool>('toggleFlashlight');
    if (result == null) {
      throw PlatformException(code: 'NULL', message: 'Null flashlight result');
    }
    return result;
  }
}
