import 'package:dio/dio.dart';
import 'api_endpoints.dart';

/*
Singles HTTP cliente instance for entire application

Any repository, in any feature, must consume this isntance

Never instantiate a new Dios cliente inside a repository


*/

class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        //The /heatl endpoint return plain text, not JSON.
        //Future JSON endpoints will ne handle wti their own
        //models (freezed/json_serializable) per feature
        responseType: ResponseType.plain,
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
      request: true,
     responseBody: true
     )
    );
  }

  //Placeholder for the future JWT interceptor 
  //(Authorization: Bearer <token>) once Auth is implemented

  static final DioClient _isntance = DioClient._internal();

  static DioClient get instance => _isntance;

  late final Dio _dio;
  Dio get dio => _dio;
}
