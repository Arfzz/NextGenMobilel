import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import '../models/user_model.dart';


class AuthResult {
  final bool success;
  final String? token;
  final UserModel? user;
  final String? error;

  const AuthResult({
    required this.success,
    this.token,
    this.user,
    this.error,
  });
}

class AuthService {
  final _client = ApiClient();

  // ── Login ────────────────────────────────────────────
  Future<AuthResult> login(String email, String password) async {
    try {
      final res = await _client.post(
        ApiConstants.login,
        data: FormData.fromMap({'email': email, 'password': password}),
      );
      final data = res.data as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

      await TokenStorage.saveToken(token);
      await TokenStorage.saveUserInfo(
        role: user.role,
        name: user.name,
        userId: user.id,
      );

      return AuthResult(success: true, token: token, user: user);
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e, 'Login gagal. Periksa email dan password Anda.'),
      );
    }
  }

  // ── Register ─────────────────────────────────────────
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? university,
  }) async {
    try {
      final fields = <String, dynamic>{
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
      if (university != null && university.isNotEmpty) {
        fields['university'] = university;
      }

      final res = await _client.post(
        ApiConstants.register,
        data: FormData.fromMap(fields),
      );
      final data = res.data as Map<String, dynamic>;
      final token = data['token'] as String? ?? '';
      final user = data['user'] != null
          ? UserModel.fromJson(data['user'] as Map<String, dynamic>)
          : null;

      if (token.isNotEmpty) {
        await TokenStorage.saveToken(token);
        if (user != null) {
          await TokenStorage.saveUserInfo(
            role: user.role,
            name: user.name,
            userId: user.id,
          );
        }
      }

      return AuthResult(success: true, token: token, user: user);
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e, 'Registrasi gagal. Coba lagi.'),
      );
    }
  }

  // ── Forgot Password ────────────────────────────────────
  Future<AuthResult> forgotPassword(String email) async {
    try {
      final res = await _client.post(
        '/api/v1/auth/forgot-password',
        data: {'email': email},
      );
      return AuthResult(
        success: true,
        error: (res.data as Map<String, dynamic>)['message'] as String?,
      );
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e, 'Gagal mengirim kode OTP.'),
      );
    }
  }

  // ── Reset Password ─────────────────────────────────────
  Future<AuthResult> resetPassword(String email, String token, String password) async {
    try {
      final res = await _client.post(
        '/api/v1/auth/reset-password',
        data: {
          'email': email,
          'token': token,
          'password': password,
        },
      );
      return AuthResult(
        success: true,
        error: (res.data as Map<String, dynamic>)['message'] as String?,
      );
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _extractError(e, 'Kode OTP tidak valid atau salah.'),
      );
    }
  }

  // ── Logout ───────────────────────────────────────────
  Future<void> logout() async {
    try {
      await _client.post(ApiConstants.logout);
    } catch (_) {
      // Ignore errors — always clear local token
    } finally {
      await TokenStorage.clear();
    }
  }

  // ── Get Current User ─────────────────────────────────
  Future<UserModel?> getCurrentUser() async {
    try {
      final res = await _client.get(ApiConstants.me);
      return UserModel.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ── Error Extractor ──────────────────────────────────
  String _extractError(DioException e, String fallback) {
    try {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        if (data['message'] != null) return data['message'].toString();
        // Laravel validation errors
        if (data['errors'] is Map) {
          final errors = data['errors'] as Map<String, dynamic>;
          return errors.values
              .expand((v) => v is List ? v : [v])
              .first
              .toString();
        }
      }
    } catch (_) {}
    return fallback;
  }
}
