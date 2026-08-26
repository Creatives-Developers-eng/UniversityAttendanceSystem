import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'web_auth_interceptor.dart';

/// Typed exception representing Web API errors with localized Arabic messages
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final dynamic details;

  const ApiException({
    this.statusCode,
    required this.message,
    this.details,
  });

  /// Factory constructor to parse DioException into localized ApiException
  factory ApiException.fromDioException(DioException dioError) {
    final status = dioError.response?.statusCode;
    final responseData = dioError.response?.data;

    String? serverMessage;
    if (responseData is Map) {
      serverMessage = responseData['message']?.toString() ??
          responseData['detail']?.toString() ??
          responseData['error']?.toString();
    }

    if (serverMessage != null && serverMessage.isNotEmpty) {
      return ApiException(
        statusCode: status,
        message: serverMessage,
        details: responseData,
      );
    }

    // Default status code mappings in Arabic
    switch (status) {
      case 400:
        return ApiException(
          statusCode: 400,
          message: 'طلب غير صالح، يرجى التحقق من صحة البيانات المدخلة.',
          details: responseData,
        );
      case 401:
        return ApiException(
          statusCode: 401,
          message: 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً.',
          details: responseData,
        );
      case 403:
        return ApiException(
          statusCode: 403,
          message: 'ليس لديك الصلاحية الكافية لتنفيذ هذه العملية.',
          details: responseData,
        );
      case 404:
        return ApiException(
          statusCode: 404,
          message: 'العنصر المطلوب غير موجود في النظام.',
          details: responseData,
        );
      case 409:
        return ApiException(
          statusCode: 409,
          message: 'تعارض في البيانات، العنصر موجود مسبقاً أو مرتبط بسجلات أخرى.',
          details: responseData,
        );
      case 422:
        return ApiException(
          statusCode: 422,
          message: 'بيانات غير مقبولة أو ناقصة، يرجى مراجعة الحقول.',
          details: responseData,
        );
      case 500:
      case 502:
        return ApiException(
          statusCode: status ?? 500,
          message: 'حدث خطأ في الخادم السحابي، يرجى المحاولة لاحقاً.',
          details: responseData,
        );
      case 503:
        return ApiException(
          statusCode: 503,
          message: 'الخدمة غير متوفرة حالياً بسبب أعمال الصيانة.',
          details: responseData,
        );
      default:
        if (dioError.type == DioExceptionType.connectionTimeout ||
            dioError.type == DioExceptionType.receiveTimeout ||
            dioError.type == DioExceptionType.sendTimeout) {
          return const ApiException(
            statusCode: null,
            message: 'انتهت مهلة الاتصال بالخادم، يرجى التحقق من اتصال الشبكة.',
          );
        }
        if (dioError.type == DioExceptionType.connectionError) {
          return const ApiException(
            statusCode: null,
            message: 'تعذر الاتصال بالخادم المركزي، تأكد من الاتصال بالإنترنت.',
          );
        }
        return ApiException(
          statusCode: status,
          message: 'حدث خطأ غير متوقع أثناء الاتصال بالخادم.',
          details: responseData,
        );
    }
  }

  @override
  String toString() => 'ApiException(code: $statusCode, message: $message)';
}

/// WebApiClient: Central REST API client for Admin Web Dashboard
class WebApiClient {
  final Dio dio;
  late final WebAuthInterceptor authInterceptor;

  WebApiClient({
    String baseUrl = ApiEndpoints.defaultBaseUrl,
    Dio? customDio,
    String? initialToken,
    OnUnauthorizedCallback? onUnauthorized,
  }) : dio = customDio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 15),
                responseType: ResponseType.json,
              ),
            ) {
    authInterceptor = WebAuthInterceptor(
      initialToken: initialToken,
      onUnauthorized: onUnauthorized,
    );
    dio.interceptors.add(authInterceptor);
  }

  /// Sets the authentication token
  void setAuthToken(String? token) {
    authInterceptor.setToken(token);
  }

  /// Clears the authentication token
  void clearAuthToken() {
    authInterceptor.clearToken();
  }

  /// Executes GET request
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Executes POST request
  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Executes PUT request
  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Executes PATCH request
  Future<dynamic> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Executes DELETE request
  Future<dynamic> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
