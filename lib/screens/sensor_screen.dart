import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/gyro_bloc.dart';

class SensorScreen extends StatelessWidget {
  const SensorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<GyroBloc, GyroState>(
          builder: (context, state) {
            return Column(
              spacing: 16,
              mainAxisSize: MainAxisSize.min,
              children: [
                _gyroDataInfo(state, context),
                _actionButton(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  AnimatedContainer _gyroDataInfo(GyroState state, BuildContext context) {
    return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: state.active
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(state.active ? 'Gyroscope Active' : 'Gyroscope Stopped', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    if (state.error != null) ...[
                      Text(state.error!, style: const TextStyle(color: Colors.red)),
                    ] else if (state.active && state.latest != null) ...[
                      Text('x: ${state.latest!.x.toStringAsFixed(3)}'),
                      Text('y: ${state.latest!.y.toStringAsFixed(3)}'),
                      Text('z: ${state.latest!.z.toStringAsFixed(3)}'),
                    ] else ...[
                      const Text('No data'),
                    ],
                  ],
                ),
              );
  }

  FilledButton _actionButton(BuildContext context, GyroState state) {
    return FilledButton.icon(
                onPressed: () => context.read<GyroBloc>().add(GyroToggled()),
                icon: Icon(state.active ? Icons.stop : Icons.play_arrow),
                label: Text(state.active ? 'Stop' : 'Start'),
              );
  }
}
