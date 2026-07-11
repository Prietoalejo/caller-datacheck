import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injector.dart';
import '../bloc/health_bloc.dart';
import '../bloc/health_event.dart';
import '../bloc/health_state.dart';

/// Entry widget for this screen. Its only job is to create
/// the BLoC (via the dependency injector) and provide it
/// down to the actual view.
class HealthCheckScreen extends StatelessWidget {
  const HealthCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HealthBloc>(),
      child: const _HealthCheckView(),
    );
  }
}

/// Fully passive UI. It never talks to the repository or Dio
/// directly — it only dispatches events and reacts to states.
class _HealthCheckView extends StatelessWidget {
  const _HealthCheckView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Datacheck Caller — Minimal Setup',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<HealthBloc>().add(const HealthCheckRequested());
              },
              child: const Text('Test backend connection'),
            ),
            const SizedBox(height: 24),
            BlocBuilder<HealthBloc, HealthState>(
              builder: (context, state) {
                if (state is HealthLoading) {
                  return const CircularProgressIndicator();
                }
                if (state is HealthSuccess) {
                  return Text(
                    '✅ ${state.message}',
                    style: const TextStyle(color: Colors.green),
                  );
                }
                if (state is HealthFailure) {
                  return Text(
                    '❌ ${state.error}',
                    style: const TextStyle(color: Colors.red),
                  );
                }
                return const Text('Waiting for action...');
              },
            ),
          ],
        ),
      ),
    );
  }
}