import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/client.dart';
import '../models.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._api) {
    _api.onTokens = (access, refresh) async {
      await _storage.write(key: 'access', value: access);
      await _storage.write(key: 'refresh', value: refresh);
    };
    _api.onAuthLost = () async {
      user = null;
      preferShop = false;
      await _storage.deleteAll();
      notifyListeners();
    };
  }

  final ApiClient _api;
  final _storage = const FlutterSecureStorage();

  AuthUser? user;
  bool ready = false;
  bool preferShop = false;

  bool get isAdmin => user?.isAdmin == true;
  bool get isAdminView => isAdmin && !preferShop;

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      preferShop = prefs.getBool('preferShop') ?? false;
      final token = await _storage.read(key: 'access');
      final refresh = await _storage.read(key: 'refresh');
      final raw = await _storage.read(key: 'user');
      if (token != null && raw != null) {
        _api.accessToken = token;
        _api.refreshToken = refresh;
        user = AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {}
    ready = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final data = await _api.post<Map<String, dynamic>>('/v1/auth/login', body: {
      'email': email.trim(),
      'password': password,
    });
    await _save(data);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final data = await _api.post<Map<String, dynamic>>('/v1/auth/register', body: {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
    });
    await _save(data);
  }

  Future<void> logout() async {
    final refresh = _api.refreshToken;
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _api.post('/v1/auth/logout', body: {'refreshToken': refresh});
      } catch (_) {}
    }
    await _storage.deleteAll();
    _api.accessToken = null;
    _api.refreshToken = null;
    user = null;
    preferShop = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('preferShop', false);
    } catch (_) {}
    notifyListeners();
  }

  Future<Map<String, dynamic>> forgotPassword(String email) {
    return _api.post<Map<String, dynamic>>('/v1/auth/forgot-password', body: {
      'email': email.trim(),
      'destination': 'app',
    });
  }

  Future<void> resetPassword({required String token, required String password}) async {
    await _api.post('/v1/auth/reset-password', body: {
      'token': token.trim(),
      'password': password,
    });
  }

  Future<void> updateProfile({required String name, required String email, String? phone}) async {
    final data = await _api.patch<Map<String, dynamic>>('/v1/auth/me', body: {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone == null || phone.trim().isEmpty ? null : phone.trim(),
    });
    final userJson = data['user'] as Map<String, dynamic>;
    user = AuthUser.fromJson({
      ...userJson,
      'permissions': userJson['permissions'] ?? user?.permissions ?? const [],
    });
    notifyListeners();
    try {
      await _storage.write(key: 'user', value: jsonEncode(user!.toJson()));
    } catch (_) {}
  }

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    await _api.post('/v1/auth/me/password', body: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  Future<void> viewShop() => _setPreferShop(true);

  Future<void> viewAdmin() => _setPreferShop(false);

  Future<void> _setPreferShop(bool value) async {
    preferShop = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('preferShop', value);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _save(Map<String, dynamic> data) async {
    final token = data['accessToken'] as String;
    final refresh = data['refreshToken'] as String? ?? '';
    final userJson = data['user'] as Map<String, dynamic>;
    _api.accessToken = token;
    _api.refreshToken = refresh;
    user = AuthUser.fromJson(userJson);
    preferShop = false;
    notifyListeners();
    try {
      await _storage.write(key: 'access', value: token);
      await _storage.write(key: 'refresh', value: refresh);
      await _storage.write(key: 'user', value: jsonEncode(userJson));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('preferShop', false);
    } catch (_) {}
  }
}
