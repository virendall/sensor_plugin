import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensor/sensor.dart';

void main() {
  const channel = MethodChannel('sensor/device_info');

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      switch (call.method) {
        case 'toggleFlashlight':
          return true; // Simulate flashlight turned ON
        case 'getDeviceInfo':
          return {
            'battery': 90,
            'deviceName': 'Test Device',
            'osVersion': '1.0',
          };
        default:
          throw PlatformException(code: '404', message: 'Not implemented');
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('Sensor.toggleFlashlight returns true from platform channel', () async {
    final sensor = Sensor();
    final result = await sensor.toggleFlashlight();
    expect(result, isTrue);
  });

  test('Sensor fetch device information returns device info', () async {
    final sensor = Sensor();
    final result = await sensor.getDeviceInfo();
    expect(result.batteryPercent, 90);
    expect(result.deviceName, "Test Device");
    expect(result.osVersion, "1.0");
  });
}
