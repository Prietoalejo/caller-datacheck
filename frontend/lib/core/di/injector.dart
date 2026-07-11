import 'package:get_it/get_it.dart';
import '../network/dio_client.dart';
import '../../features/health_check/domain/repositories/health_repository.dart';
import '../../features/health_check/data/repositories/health_repository_impl.dart';
import '../../features/health_check/presentation/bloc/health_bloc.dart';

/// Global service locator instance.
final GetIt sl = GetIt.instance;

/// Single registration point for every dependency in the app.
/// Called once in main(), before runApp().
///
/// This is what allows any screen to request `sl<HealthBloc>()`
/// without knowing or caring how it's internally wired.
void setupInjector() {
  // Core
  sl.registerLazySingleton<DioClient>(() => DioClient.instance);

  // Feature: health_check
  sl.registerLazySingleton<HealthRepository>(
    () => HealthRepositoryImpl(dioClient: sl()),
  );

  sl.registerFactory<HealthBloc>(
    () => HealthBloc(repository: sl()),
  );
}