import 'package:dio/dio.dart';

class AppException implements Exception {
  final int? code;
  final String message;

  AppException({this.code, required this.message});

  @override
  String toString() => message;

  // 将 Dio 报错翻译成人类听得懂的中文
  static AppException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException(code: -1, message: '网络连接超时，请检查网络！');
      case DioExceptionType.badResponse:
        int? statusCode = error.response?.statusCode;
        return AppException(
          code: statusCode,
          message: _handleHttpError(statusCode),
        );
      case DioExceptionType.connectionError:
        return AppException(code: -2, message: '网络连接失败，请检查网络！');
      default:
        return AppException(code: -3, message: '未知网络错误！');
    }
  }

  static String _handleHttpError(int? statusCode) {
    switch (statusCode) {
      case 401:
        return '登录已过期，请重新登录';
      case 404:
        return '请求的接口不存在';
      case 500:
        return '服务器内部错误';
      default:
        return '网络请求异常 ($statusCode)';
    }
  }
}
