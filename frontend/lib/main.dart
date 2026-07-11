import 'package:flutter/material.dart';
import 'core/di/injector.dart';
import 'features/health_check/presentation/screens/health_check_screen.dart';

void main() {
  // Wire up all dependencies before the app starts.
  setupInjector();
  runApp(const DatacheckApp());
}

class DatacheckApp extends StatelessWidget {
  const DatacheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Datacheck Caller Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, primarySwatch: Colors.blue),
      home: const HealthCheckScreen(),
    );
  }
}