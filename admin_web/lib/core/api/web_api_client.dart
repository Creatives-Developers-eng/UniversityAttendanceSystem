import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'web_auth_interceptor.dart';

/// Standardized API Exception Model for Admin Web Application
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  /// Factory constructor to map DioException into localized ApiException
  factory ApiException.fromDioException(DioException error) {
    final int? statusCode = error.response?.statusCode;
    final dynamic responseData = error.response?.data;

    String extractBackendMessage() {
      if (responseData is Map<String, dynamic>) {
        if (responseData['message'] != null) {
          if (responseData['message'] is List) {
            return (responseData['message'] as List).join(' • ');
          }
          return responseData['message'].toString();
        }
      }
      return 'حدث خطأ أثناء الاتصال بالخادم';
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'انتهت مهلة الاتصال بالخادم، يرجى إعادة المحاولة',
          statusCode: statusCode,
          data: responseData,
        );

      case DioExceptionType.badResponse:
        switch (statusCode) {
          case 400:
            return ApiException(
              message: extractBackendMessage(),
              statusCode: 400,
              data: responseData,
            );
          case 401:
            return ApiException(
              message: 'انتهت صلاحية الجلسة، يرجى إعادة تسجيل الدخول',
              statusCode: 401,
              data: responseData,
            );
          case 403:
            return ApiException(
              message: 'ليس لديك الصلاحيات الكافية لتنفيذ هذا الإجراء',
              statusCode: 403,
              data: responseData,
            );
          case 404:
            return ApiException(
              message: 'المورد أو السجل المطلوب غير موجود',
              statusCode: 404,
              data: responseData,
            );
          case 409:
            return ApiException(
              message: extractBackendMessage(),
              statusCode: 409,
              data: responseData,
            );
          case 500:
          case 502:
          case 503:
            return ApiException(
              message: 'حدث خطأ داخلي في الخادم المركزي، يرجى المحاولة لاحقاً',
              statusCode: statusCode,
              data: responseData,
            );
          default:
            return ApiException(
              message: extractBackendMessage(),
              statusCode: statusCode,
              data: responseData,
            );
        }

      case DioExceptionType.cancel:
        return const ApiException(message: 'تم إلغاء الطلب الشبكي');

      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'تعذر الاتصال بالخادم المركزي، يرجى التحقق من اتصال الشبكة',
        );

      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'شهادة التشفير الخاصة بالخادم غير موثوقة',
        );

      case DioExceptionType.unknown:
      default:
        return ApiException(
          message: error.message ?? 'حدث خطأ غير متوقع بالشبكة',
          statusCode: statusCode,
          data: responseData,
        );
    }
  }

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}

/// Central Web REST API Client for Admin Dashboard
/// Encapsulates Dio instance with WebAuthInterceptor, Timeouts, and ApiException handling
class WebApiClient {
  late final Dio dio;

  WebApiClient({Dio? dioClient, String? overrideBaseUrl}) {
    if (dioClient != null) {
      dio = dioClient;
    } else {
      dio = Dio(
        BaseOptions(
          baseUrl: overrideBaseUrl ?? ApiEndpoints.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      dio.interceptors.add(WebAuthInterceptor());
    }
  }

  /// Perform HTTP GET Request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Perform HTTP POST Request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Perform HTTP PUT Request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Perform HTTP PATCH Request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Perform HTTP DELETE Request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
