import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/device_info_bloc.dart';
import 'package:sensor/sensor.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<DeviceInfoBloc, DeviceInfoState>(
          builder: (context, state) {
            if (state is DeviceInfoLoading || state is DeviceInfoInitial) {
              return _LoadingCard();
            } else if (state is DeviceInfoLoaded) {
              final info = state.info;
              return Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Device: ${info.deviceName}', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('OS: ${info.osVersion}'),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.battery_full),
                          const SizedBox(width: 8),
                          Text('${info.batteryPercent}%'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => context.read<DeviceInfoBloc>().add(DeviceInfoRequested()),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final sensor = Sensor();
                          try {
                            final on = await sensor.toggleFlashlight();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Flashlight ${on ? 'ON' : 'OFF'}'), duration: Duration(milliseconds: 500),),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Flashlight error: $e')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.flashlight_on),
                        label: const Text('Toggle Flashlight'),
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is DeviceInfoError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error, color: Colors.red),
                  const SizedBox(height: 8),
                  Text(state.message),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => context.read<DeviceInfoBloc>().add(DeviceInfoRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _LoadingCard extends StatefulWidget {
  @override
  State<_LoadingCard> createState() => _LoadingCardState();
}

class _LoadingCardState extends State<_LoadingCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  late final Animation<double> _animation = Tween<double>(
    begin:  1.0,
    end: 0.0,
  ).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RotationTransition(
              turns: _animation,
              child: const Icon(Icons.sync, size: 48),
            ),
            const SizedBox(height: 12),
            const Text('Fetching device info...'),
          ],
        ),
      ),
    );
  }
}
