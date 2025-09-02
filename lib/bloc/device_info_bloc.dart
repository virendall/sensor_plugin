import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:sensor/sensor.dart';

part 'device_info_event.dart';
part 'device_info_state.dart';

class DeviceInfoBloc extends Bloc<DeviceInfoEvent, DeviceInfoState> {
  final Sensor _sensor;

  DeviceInfoBloc({Sensor? sensor})
      : _sensor = sensor ?? Sensor(),
        super(DeviceInfoInitial()) {
    on<DeviceInfoRequested>(_onRequested);
  }

  Future<void> _onRequested(DeviceInfoRequested event, Emitter<DeviceInfoState> emit) async {
    emit(DeviceInfoLoading());
    try {
      final info = await _sensor.getDeviceInfo();
      await Future.delayed(Duration(milliseconds: 500));
      emit(DeviceInfoLoaded(info));
    } catch (e) {
      emit(DeviceInfoError(e.toString()));
    }
  }
}

