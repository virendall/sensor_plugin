import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:sensor/sensor.dart';

part 'gyro_event.dart';

part 'gyro_state.dart';

class GyroBloc extends Bloc<GyroEvent, GyroState> {
  final Sensor _sensor;
  StreamSubscription<GyroscopeEvent>? _sub;
  final Duration? throttle;

  GyroBloc({
    Sensor? sensor,
    this.throttle = const Duration(milliseconds: 200),
  })  : _sensor = sensor ?? Sensor(),
        super(const GyroState.inactive()) {
    on<GyroToggled>(_onToggled);
    on<_GyroData>(_onData);
    on<_GyroError>(_onError);
  }

  DateTime? _lastEmit;

  Future<void> _onToggled(GyroToggled event, Emitter<GyroState> emit) async {
    if (state.active) {
      await _sub?.cancel();
      _sub = null;
      emit(const GyroState.inactive());
    } else {
      emit(const GyroState.active(null));
      _sub = _sensor.gyroscopeEvents().listen(
        (e) {
          final now = DateTime.now();
          if (_lastEmit == null && throttle != null ||
              now.difference(_lastEmit!) > throttle!) {
            _lastEmit = now;
            add(_GyroData(e));
          }
        },
        onError: (e) => add(_GyroError(e.toString())),
      );
    }
  }

  void _onData(_GyroData event, Emitter<GyroState> emit) {
    emit(GyroState.active(event.event));
  }

  void _onError(_GyroError event, Emitter<GyroState> emit) {
    emit(GyroState.error(event.message));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
