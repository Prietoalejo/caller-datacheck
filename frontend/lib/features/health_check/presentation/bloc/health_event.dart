import 'package:equatable/equatable.dart';

/// Base class for every event the HealthBloc can receive.
abstract class HealthEvent extends Equatable {
  const HealthEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when the user requests a manual health check
/// (e.g. by pressing the "test connection" button).
class HealthCheckRequested extends HealthEvent {
  const HealthCheckRequested();
}