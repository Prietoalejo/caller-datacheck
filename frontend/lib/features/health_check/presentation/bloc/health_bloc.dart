import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/health_repository.dart';
import 'health_event.dart';
import 'health_state.dart';

/// Business logic for the health check feature.
/// Pure Dart — no Flutter widget code lives here, which makes
/// this class fully unit-testable in isolation.
class HealthBloc extends Bloc<HealthEvent, HealthState> {
  HealthBloc({required HealthRepository repository})
      : _repository = repository,
        super(const HealthInitial()) {
    on<HealthCheckRequested>(_onHealthCheckRequested);
  }

  final HealthRepository _repository;

  Future<void> _onHealthCheckRequested(
    HealthCheckRequested event,
    Emitter<HealthState> emit,
  ) async {
    emit(const HealthLoading());
    try {
      final result = await _repository.checkHealth();
      emit(HealthSuccess(result));
    } catch (e) {
      emit(HealthFailure(e.toString()));
    }
  }
}