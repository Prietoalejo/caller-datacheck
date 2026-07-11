
import 'package:equatable/equatable.dart';

/// Base class for every possible state the HealthBloc can emit.
abstract class HealthState extends Equatable {
  const HealthState();

  @override
  List<Object?> get props => [];
}

/// Default state before any check has been triggered.
class HealthInitial extends HealthState {
  const HealthInitial();
}

/// Emitted while the request to the backend is in progress.
class HealthLoading extends HealthState {
  const HealthLoading();
}

/// Emitted when the backend responds successfully.
class HealthSuccess extends HealthState {
  const HealthSuccess(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Emitted when the request fails (network error, timeout, etc.).
class HealthFailure extends HealthState {
  const HealthFailure(this.error);

  final String error;

  @override
  List<Object?> get props => [error];
}