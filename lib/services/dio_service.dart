import 'package:dio/dio.dart';

// with default Options
Dio dioService() {
  // Set default configs
  // dio.options.baseUrl = "http://172.25.240.1:3333";
  final options = BaseOptions(
    baseUrl: 'https://192.168.8.100:3333',
    // baseUrl: 'http://192.168.8.100:3333',
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  );
  options.headers["accept"] = "Application/json";

  Dio dioInstance = Dio(options);

  return dioInstance;
}
