part of 'gyro_bloc.dart';

class GyroState extends Equatable {
  final bool active;
  final GyroscopeEvent? latest;
  final String? error;

  const GyroState._({required this.active, this.latest, this.error});

  const GyroState.inactive() : this._(active: false);
  const GyroState.active(GyroscopeEvent? latest) : this._(active: true, latest: latest);
  const GyroState.error(String message) : this._(active: false, error: message);

  @override
  List<Object?> get props => [active, latest, error];
}

