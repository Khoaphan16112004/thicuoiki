import 'package:dio/dio.dart';
import '../utils/constants.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late final Dio _dio;

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.tmdbBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_apiKeyInterceptor());
    _dio.interceptors.add(_loggingInterceptor());
    _dio.interceptors.add(_errorInterceptor());
  }

  Dio get dio => _dio;

  // API Key Interceptor - Automatically add API key to all requests
  InterceptorsWrapper _apiKeyInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        options.queryParameters['api_key'] = AppConstants.tmdbApiKey;
        options.queryParameters['language'] = 'vi-VN';
        return handler.next(options);
      },
    );
  }

  // Logging Interceptor - Debug purposes
  InterceptorsWrapper _loggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        print('🚀 REQUEST[${options.method}] => PATH: ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print(
            '✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print(
            '❌ ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
        return handler.next(error);
      },
    );
  }

  // Error Interceptor - Handle common errors
  InterceptorsWrapper _errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        String errorMessage = 'An error occurred';

        if (error.response != null) {
          switch (error.response!.statusCode) {
            case 401:
              errorMessage = 'Unauthorized. Please check API key.';
              break;
            case 404:
              errorMessage = 'Resource not found.';
              break;
            case 500:
              errorMessage = 'Server error. Please try again later.';
              break;
            default:
              errorMessage =
                  error.response!.data['status_message'] ?? errorMessage;
          }
        } else if (error.type == DioExceptionType.connectionTimeout) {
          errorMessage = 'Connection timeout. Please check your internet.';
        } else if (error.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'Receive timeout. Server is taking too long.';
        }

        return handler.next(
          DioException(
            requestOptions: error.requestOptions,
            error: errorMessage,
            response: error.response,
            type: error.type,
          ),
        );
      },
    );
  }

  // Helper method for parallel requests
  Future<List<Response>> parallelRequests(List<String> paths) async {
    final futures = paths.map((path) => _dio.get(path)).toList();
    return await Future.wait(futures);
  }
}
