part of 'gyro_bloc.dart';

abstract class GyroEvent extends Equatable {
  const GyroEvent();
  @override
  List<Object?> get props => [];
}

class GyroToggled extends GyroEvent {}

class _GyroData extends GyroEvent {
  final GyroscopeEvent event;
  const _GyroData(this.event);

  @override
  List<Object?> get props => [event];
}

class _GyroError extends GyroEvent {
  final String message;
  const _GyroError(this.message);

  @override
  List<Object?> get props => [message];
}

