import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/device_info_bloc.dart';
import 'bloc/gyro_bloc.dart';
import 'screens/dashboard_screen.dart';
import 'screens/sensor_screen.dart';

void main() {
  runApp(const SensorApp());
}

class SensorApp extends StatefulWidget {
  const SensorApp({super.key});

  @override
  State<SensorApp> createState() => _SensorAppState();
}

class _SensorAppState extends State<SensorApp> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DeviceInfoBloc()..add(DeviceInfoRequested())),
        BlocProvider(create: (_) => GyroBloc()),
      ],
      child: MaterialApp(
        title: 'Sensor App',
        home: Scaffold(
          appBar: AppBar(title: const Text('Sensor App')),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _index == 0 ? const DashboardScreen() : const SensorScreen(),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
              BottomNavigationBarItem(icon: Icon(Icons.sensors), label: 'Sensor'),
            ],
          ),
        ),
      ),
    );
  }
}

