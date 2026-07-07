//对应后端 Spring Boot 的 Result<T> 类
class ApiResponse<T> {
  final int? code;
  final String? msg;
  final T? data;

  ApiResponse({this.code, this.data, this.msg});

  bool get isSuccess => code == 200; //判断是否请求成功

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse<T>(
      code: json['code'] as int?,
      msg: json['msg'] as String?,
      data: json['data'] as T?, // data 可能是 Map, List 或者 String
    );
  }
}
