import 'dart:async';

import 'package:flutter/services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'src/types.dart';
export 'src/types.dart';

/// Abstract platform interface for the federated sensor plugin.
abstract class SensorPlatform extends PlatformInterface {
  SensorPlatform() : super(token: _token);

  static final Object _token = Object();

  static  SensorPlatform _instance = _DefaultSensorPlatform();

  /// The default instance of [SensorPlatform] to use.
  static SensorPlatform get instance => _instance;

  static set instance(SensorPlatform instance) {
    PlatformInterface.verify(instance, _token);
    _instance = instance;
  }
  /// Fetches device info via platform-specific code.
  Future<DeviceInfo> getDeviceInfo();

  /// A broadcast stream of gyroscope events.
  Stream<GyroscopeEvent> gyroscopeEvents();

  /// Toggles the device's flashlight (torch) and returns the new state.
  ///
  /// Returns true if the flashlight is now on, false if off.
  Future<bool> toggleFlashlight();
}

/// A fallback that throws to make failures obvious if no implementation bound.
class _DefaultSensorPlatform extends SensorPlatform {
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
