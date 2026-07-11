/// Abstract contract for the health check feature.
/// The domain layer knows nothing about Flutter, Dio, or HTTP.
/// It only defines WHAT must exist, not HOW it is implemented.
abstract class HealthRepository {
  Future<String> checkHealth();
}