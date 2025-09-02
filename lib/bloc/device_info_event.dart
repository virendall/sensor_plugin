part of 'device_info_bloc.dart';

abstract class DeviceInfoEvent extends Equatable {
  const DeviceInfoEvent();

  @override
  List<Object?> get props => [];
}

class DeviceInfoRequested extends DeviceInfoEvent {}

