import 'package:myapp/models/token_model.dart';
import 'package:myapp/models/user_model.dart';

class AuthDataModel {
  final UserModel _user;
  final TokenModel _token;

  AuthDataModel({required UserModel user, required TokenModel token})
    : _user = user,
      _token = token;

  factory AuthDataModel.fromJson(Map<String, dynamic> json) {
    return AuthDataModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      token: TokenModel.fromJson(json['token'] as Map<String, dynamic>),
    );
  }

  UserModel get user => _user;
  TokenModel get token => _token;
}

class AuthApiResponseModel {
  final AuthDataModel? _data;
  final String _message;
  final int _code;

  AuthApiResponseModel({
    AuthDataModel? data,
    required String message,
    required int code,
  }) : _data = data,
       _message = message,
       _code = code;

  factory AuthApiResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthApiResponseModel(
      data: json['data'] != null
          ? AuthDataModel.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      message: json['message'] as String,
      code: json['code'] as int,
    );
  }

  AuthDataModel? get data => _data;
  String get message => _message;
  int get code => _code;
}
