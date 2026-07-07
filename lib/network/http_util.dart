import 'package:bot_toast/bot_toast.dart';
import 'package:community/utils/toast_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import '../config/app_config.dart';
import '../utils/sp_util.dart';
import '../store/user_store.dart';
import 'api_response.dart';
import 'app_exceptions.dart';

class HttpUtil {
  // 1. 单例模式（确保全局只有一个网络请求实例，节省内存）
  static final HttpUtil _instance = HttpUtil._internal();

  factory HttpUtil() => _instance;

  late Dio _dio;

  // 初始化配置
  HttpUtil._internal() {
    BaseOptions options = BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    );

    _dio = Dio(options);

    // 2. 添加拦截器 (Interceptor)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // 【发请求前拦截】: 每次发请求前，自动去硬盘里找 Token，偷偷塞进请求头里
          String token = SpUtil.getString('token');
          if (token.isNotEmpty) {
            options.headers['Authorization'] =
                '$token'; // 业界标准的 token 携带方式
          }

          // 打印请求日志（方便开发时调试）
          print('=================================');
          print('请求路径: ${options.uri}');
          print('请求参数: ${options.data ?? options.queryParameters}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // 【收到响应后拦截】: 打印返回结果
          print('返回结果: ${response.data}');
          print('=================================');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          // 【发生错误时拦截】: 如果后端返回 401 (Token失效)，直接踢回登录页
          if (e.response?.statusCode == 401) {
            Get.find<UserStore>().logout();
            ToastUtil.show("登录已过期，请重新登录");
          }
          return handler.next(e);
        },
      ),
    );
  }

  // ==================== 常用请求方法 ====================

  /// GET 请求
  Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      Response response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );
      return ApiResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  /// POST 请求
  Future<ApiResponse> post(String path, {dynamic data}) async {
    try {
      Response response = await _dio.post(path, data: data);
      return ApiResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  /// 🌟 图片/文件上传核心方法
  Future<ApiResponse> upload(String path, String filePath) async {
    try {
      // 1. 获取文件名 (比如: image123.jpg)
      String fileName = filePath.split('/').last;

      // 2. 把文件包装成表单格式 (FormData)
      FormData formData = FormData.fromMap({
        // 这里的 'file' 必须和你后端 SpringBoot 接口接收的名字一模一样！
        // 比如后端是：@RequestParam("file") MultipartFile file
        "file": await MultipartFile.fromFile(filePath, filename: fileName),
      });

      // 3. 发送上传请求，并在控制台打印进度
      Response response = await _dio.post(
        path,
        data: formData,
        onSendProgress: (int sent, int total) {
          print('上传进度: ${(sent / total * 100).toStringAsFixed(0)}%');
        },
      );

      return ApiResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }
}
