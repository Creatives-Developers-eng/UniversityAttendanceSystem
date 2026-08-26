/// Error Categories for REST API and Network Failures
enum ApiErrorType {
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  serverError,
  networkTimeout,
  noInternet,
  cancelled,
  unknown,
}

/// Standardized API and Network Exception for the Mobile Application
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final String? technicalMessage;
  final ApiErrorType errorType;

  const ApiException({
    required this.message,
    required this.errorType,
    this.statusCode,
    this.technicalMessage,
  });

  /// Factory constructor to map HTTP Status Codes to Arabic user-friendly messages
  factory ApiException.fromStatusCode(int? statusCode, [String? serverMessage]) {
    switch (statusCode) {
      case 400:
        return ApiException(
          statusCode: 400,
          errorType: ApiErrorType.badRequest,
          message: serverMessage ?? 'البيانات المرسلة غير صحيحة أو ناقصة',
          technicalMessage: serverMessage,
        );
      case 401:
        return ApiException(
          statusCode: 401,
          errorType: ApiErrorType.unauthorized,
          message: 'انتهت صلاحية جلسة تسجيل الدخول، يرجى إعادة التوثيق',
          technicalMessage: serverMessage,
        );
      case 403:
        return ApiException(
          statusCode: 403,
          errorType: ApiErrorType.forbidden,
          message: 'ليس لديك الصلاحية الأكاديمية للوصول إلى هذا المورد',
          technicalMessage: serverMessage,
        );
      case 404:
        return ApiException(
          statusCode: 404,
          errorType: ApiErrorType.notFound,
          message: 'المورد المطلوب أو السجل غير موجود في النظام',
          technicalMessage: serverMessage,
        );
      case 409:
        return ApiException(
          statusCode: 409,
          errorType: ApiErrorType.conflict,
          message: serverMessage ?? 'تعارض في البيانات؛ السجل أو المعاملة مسجلة مسبقاً',
          technicalMessage: serverMessage,
        );
      case 500:
      case 502:
      case 503:
        return ApiException(
          statusCode: statusCode,
          errorType: ApiErrorType.serverError,
          message: 'حدث خطأ في الخادم المركزي، يرجى المحاولة لاحقاً',
          technicalMessage: serverMessage,
        );
      default:
        return ApiException(
          statusCode: statusCode,
          errorType: ApiErrorType.unknown,
          message: serverMessage ?? 'حدث خطأ غير متوقع أثناء الاتصال بالخادم',
          technicalMessage: serverMessage,
        );
    }
  }

  /// Network Timeout Exception
  factory ApiException.timeout([String? detail]) {
    return ApiException(
      errorType: ApiErrorType.networkTimeout,
      message: 'استغرق الاتصال بالخادم وقتاً أطول من المتوقع، يرجى التحقق من الشبكة',
      technicalMessage: detail,
    );
  }

  /// No Internet Connection Exception
  factory ApiException.noInternet([String? detail]) {
    return ApiException(
      errorType: ApiErrorType.noInternet,
      message: 'تعذر الاتصال بالشبكة، يرجى التأكد من تشغيل الإنترنت أو شبكة الكلية',
      technicalMessage: detail,
    );
  }

  @override
  String toString() => 'ApiException(code: $statusCode, type: $errorType, message: $message)';
}
