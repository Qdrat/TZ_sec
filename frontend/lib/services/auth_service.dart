import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  dio.options.baseUrl = 'http://localhost:8000'; // Замените на ваш API URL
  dio.options.connectTimeout = const Duration(seconds: 5);
  dio.options.receiveTimeout = const Duration(seconds: 3);
  
  // Добавляем интерцептор для автоматического добавления токена
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    },
    onError: (error, handler) async {
      if (error.response?.statusCode == 401) {
        // Токен истек, удаляем его
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('access_token');
        await prefs.remove('user_data');
      }
      handler.next(error);
    },
  ));
  
  return dio;
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.read(dioProvider));
});

class AuthService {
  final Dio _dio;
  static const String _tokenKey = 'access_token';
  static const String _userKey = 'user_data';

  AuthService(this._dio);

  Future<void> sendSmsCode(String phoneNumber) async {
    try {
      await _dio.post('/auth/send-sms', data: {
        'phone_number': phoneNumber,
      });
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> verifySmsCode(String phoneNumber, String code) async {
    try {
      final response = await _dio.post('/auth/verify', data: {
        'phone_number': phoneNumber,
        'code': code,
      });

      final token = response.data['access_token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);

      // Получаем информацию о пользователе
      final userResponse = await _dio.get('/auth/me');
      final user = User.fromJson(userResponse.data);
      
      await prefs.setString(_userKey, user.toJson().toString());
      
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      
      if (token == null) return null;

      final response = await _dio.get('/auth/me');
      return User.fromJson(response.data);
    } on DioException {
      // Токен недействителен
      await logout();
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey) != null;
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('detail')) {
        return data['detail'];
      }
    }
    return 'Произошла ошибка. Попробуйте еще раз.';
  }
}

// Провайдер для состояния аутентификации
final authStateProvider = FutureProvider<User?>((ref) async {
  final authService = ref.read(authServiceProvider);
  return await authService.getCurrentUser();
});
