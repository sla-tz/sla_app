import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:myapp/models/api/auth_api_response_model.dart';

// Import the refined models
import 'package:myapp/models/user_model.dart';
import 'package:myapp/services/dio_service.dart';

class AuthProvider extends ChangeNotifier {
  // 1. Naming: Use private fields (_) for state variables
  UserModel? _currentUser;
  bool _isAuthenticated = false; // Renamed to clarify its purpose
  String _accessToken = ""; // Renamed from _token to _accessToken

  // Naming: Renamed storage instance
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // 2. Getters: Use descriptive names matching private fields
  bool get isAuthenticated => _isAuthenticated;
  UserModel? get currentUser => _currentUser;
  String get accessToken => _accessToken;

  static const String _tokenKey =
      'auth_token'; // Use a constant for the storage key

  // --- Core Methods ---

  Future<void> login({required Map<String, dynamic> credentials}) async {
    try {
      Response response = await dioService().post(
        "/login",
        data: credentials, // Renamed parameter for clarity
      );

      final apiResponse = AuthApiResponseModel.fromJson(response.data);

      if (response.statusCode == 200 && apiResponse.data != null) {
        final data = apiResponse.data!;

        // Use dedicated, internal method to process successful auth data
        await _processAuthSuccess(
          token: data.token.accessToken,
          user: data.user,
        );
      } else {
        if (kDebugMode) print("Login failed: ${apiResponse.message}");
        // Optional: Throw a custom exception here
      }
    } on DioException catch (e) {
      if (kDebugMode)
        print("Login Dio Error: ${e.response?.data ?? e.message}");
      // Handle login specific errors (e.g., wrong password)
    } catch (e) {
      if (kDebugMode) print("An unexpected error occurred during login: $e");
    }
  }

  Future<void> register({required Map<String, dynamic> userData}) async {
    try {
      Response response = await dioService().post(
        "/register",
        data: userData, // Renamed parameter for clarity
      );

      final apiResponse = AuthApiResponseModel.fromJson(response.data);

      if (response.statusCode == 200 && apiResponse.data != null) {
        final data = apiResponse.data!;

        await _processAuthSuccess(
          token: data.token.accessToken,
          user: data.user,
        );
      } else {
        if (kDebugMode) print("Registration failed: ${apiResponse.message}");
      }
    } on DioException catch (e) {
      if (kDebugMode)
        print("Register Dio Error: ${e.response?.data ?? e.message}");
    } catch (e) {
      if (kDebugMode)
        print("An unexpected error occurred during registration: $e");
    }
  }

  // Private helper to handle post-API-call success logic
  Future<void> _processAuthSuccess({
    required String token,
    required UserModel user,
  }) async {
    _accessToken = token;
    await _storeToken(token); // Store token first
    await _fetchAndSetUser(token: token, userModel: user);
  }

  // Renamed from setUser to clarify it might involve a network call
  Future<void> _fetchAndSetUser({
    required String token,
    required UserModel userModel,
  }) async {
    try {
      // Keep the /me endpoint call as an optional validation/data refresh step
      Response response = await dioService().get(
        "/me",
        options: Options(headers: {'Authorization': "Bearer $token"}),
      );

      // On successful /me, update state
      if (response.statusCode == 200) {
        _currentUser = userModel;
        _isAuthenticated = true;
        notifyListeners();
      } else {
        // If /me fails, invalidate the state
        if (kDebugMode)
          print("/me endpoint failed with status: ${response.statusCode}");
        await _clearSessionData();
        notifyListeners();
      }
    } on DioException catch (e) {
      if (kDebugMode)
        print(
          "Token Validation Error (Set User): ${e.response?.data ?? e.message}",
        );
      await _clearSessionData(); // Log out user on token error
      notifyListeners();
    } catch (e) {
      if (kDebugMode)
        print("An unexpected error occurred while setting user: $e");
    }
  }

  // Private helper for token storage
  Future<void> _storeToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  // Public method for token retrieval during app initialization
  Future<String?> retrieveToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  Future<void> logout() async {
    if (_accessToken.isNotEmpty) {
      try {
        await dioService().post(
          "/logout",
          options: Options(headers: {'Authorization': "Bearer $_accessToken"}),
        );
        // We clean up regardless of the API response, as the user initiated logout
      } on DioException catch (e) {
        if (kDebugMode)
          print(
            "Logout API Error (Likely token expired): ${e.response?.data ?? e.message}",
          );
      } catch (e) {
        if (kDebugMode) print("An unexpected error occurred during logout: $e");
      }
    }

    await _clearSessionData();
    notifyListeners();
  }

  // Renamed from cleanUp to clarify its function: clearing internal session state
  Future<void> _clearSessionData() async {
    _isAuthenticated = false;
    _currentUser = null;
    _accessToken = "";
    // Naming: Use the defined constant key
    await _secureStorage.delete(key: _tokenKey);
  }
}
