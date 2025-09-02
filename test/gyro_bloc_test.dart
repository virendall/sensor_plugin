import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensor/sensor.dart';

import 'package:sensor_app/bloc/gyro_bloc.dart';

class _MockSensor extends Sensor {
  final StreamController<GyroscopeEvent> controller;
  _MockSensor(this.controller);

  @override
  Stream<GyroscopeEvent> gyroscopeEvents() => controller.stream;
}

void main() {
  group('GyroBloc', () {
    late StreamController<GyroscopeEvent> controller;
    late _MockSensor sensor;

    setUp(() {
      controller = StreamController<GyroscopeEvent>();
      sensor = _MockSensor(controller);
    });

    tearDown(() async {
      await controller.close();
    });

    blocTest<GyroBloc, GyroState>(
      'emits active and latest reading after toggle and stream event',
      build: () => GyroBloc(sensor: sensor),
      act: (bloc) async {
        bloc.add(GyroToggled());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        controller.add(const GyroscopeEvent(0.1, 0.2, 0.3));
        await Future<void>.delayed(const Duration(milliseconds: 10));
      },
      expect: () => [
        const GyroState.active(null),
        isA<GyroState>().having((s) => s.active, 'active', true).having(
              (s) => s.latest?.toList(),
              'latest',
              [0.1, 0.2, 0.3],
            ),
      ],
    );

    blocTest<GyroBloc, GyroState>(
      'emits inactive after second toggle (stop)',
      build: () => GyroBloc(sensor: sensor),
      act: (bloc) async {
        bloc.add(GyroToggled());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(GyroToggled());
      },
      expect: () => [
        const GyroState.active(null),
        const GyroState.inactive(),
      ],
    );
  });
}
