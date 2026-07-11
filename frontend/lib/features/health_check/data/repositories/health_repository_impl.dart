import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/repositories/health_repository.dart';

/// Concrete implementation of [HealthRepository].
/// This is the only place where Dio and the real HTTP call live
/// for this feature.
class HealthRepositoryImpl implements HealthRepository {
  HealthRepositoryImpl({required DioClient dioClient})
      : _dio = dioClient.dio;

  final Dio _dio;

  @override
  Future<String> checkHealth() async {
    try {
      final response = await _dio.get<String>(ApiEndpoints.health);

      // Defensive deserialization: even though the backend returns
      // plain text today, we still validate type and nullability
      // before trusting the payload.
      final data = response.data;
      if (data == null || data.isEmpty) {
        throw Exception('Empty response from backend');
      }
      return data;
    } on DioException catch (e) {
      // Once typed Failures are introduced, translate e.type
      // (connectionTimeout, badResponse, etc.) into a concrete Failure.
      throw Exception('Backend connection error: ${e.message}');
    }
  }
}