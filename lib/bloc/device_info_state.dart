part of 'device_info_bloc.dart';

abstract class DeviceInfoState extends Equatable {
  const DeviceInfoState();

  @override
  List<Object?> get props => [];
}

class DeviceInfoInitial extends DeviceInfoState {}

class DeviceInfoLoading extends DeviceInfoState {}

class DeviceInfoLoaded extends DeviceInfoState {
  final DeviceInfo info;
  const DeviceInfoLoaded(this.info);

  @override
  List<Object?> get props => [info];
}

class DeviceInfoError extends DeviceInfoState {
  final String message;
  const DeviceInfoError(this.message);

  @override
  List<Object?> get props => [message];
}

