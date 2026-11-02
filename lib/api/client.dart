import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({String? baseUrl}) : baseUrl = baseUrl ?? AppConfig.defaultApiUrl;

  String baseUrl;
  String? accessToken;
  String? refreshToken;
  Future<void> Function(String access, String refresh)? onTokens;
  Future<void> Function()? onAuthLost;
  bool _refreshing = false;

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('$baseUrl$path').replace(queryParameters: query);
  }

  Future<T> get<T>(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query);
  }

  Future<T> post<T>(String path, {Object? body}) {
    return _send('POST', path, body: body);
  }

  Future<T> patch<T>(String path, {Object? body}) {
    return _send('PATCH', path, body: body);
  }

  Future<T> delete<T>(String path) {
    return _send('DELETE', path);
  }

  Future<http.Response> _request(String method, String path, {Map<String, String>? query, Object? body}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (accessToken != null) headers['Authorization'] = 'Bearer $accessToken';
    final uri = _uri(path, query);
    final timeout = const Duration(seconds: 15);
    if (method == 'POST') {
      return http.post(uri, headers: headers, body: body == null ? null : jsonEncode(body)).timeout(timeout);
    }
    if (method == 'PATCH') {
      return http.patch(uri, headers: headers, body: body == null ? null : jsonEncode(body)).timeout(timeout);
    }
    if (method == 'DELETE') {
      return http.delete(uri, headers: headers).timeout(timeout);
    }
    return http.get(uri, headers: headers).timeout(timeout);
  }

  Future<bool> _tryRefresh() async {
    final token = refreshToken;
    if (token == null || token.isEmpty || _refreshing) return false;
    _refreshing = true;
    try {
      final res = await http.post(
        _uri('/v1/auth/refresh'),
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': token}),
      );
      if (res.statusCode < 200 || res.statusCode >= 300) return false;
      final decoded = jsonDecode(res.body);
      if (decoded is! Map) return false;
      final access = decoded['accessToken'] as String?;
      final next = decoded['refreshToken'] as String?;
      if (access == null || access.isEmpty) return false;
      accessToken = access;
      refreshToken = next ?? token;
      await onTokens?.call(accessToken!, refreshToken!);
      return true;
    } catch (_) {
      return false;
    } finally {
      _refreshing = false;
    }
  }

  Future<T> _send<T>(String method, String path, {Map<String, String>? query, Object? body}) async {
    late http.Response res;
    try {
      res = await _request(method, path, query: query, body: body);
      final canRefresh =
          res.statusCode == 401 &&
          refreshToken != null &&
          path != '/v1/auth/refresh' &&
          path != '/v1/auth/login' &&
          path != '/v1/auth/forgot-password' &&
          path != '/v1/auth/reset-password';
      if (canRefresh && await _tryRefresh()) {
        res = await _request(method, path, query: query, body: body);
      } else if (res.statusCode == 401 && canRefresh) {
        accessToken = null;
        refreshToken = null;
        await onAuthLost?.call();
      }
    } catch (error) {
      if (error is ApiException) rethrow;
      throw ApiException('Cannot reach the shop API at $baseUrl. Start the Hasan Trade BD server, then retry.');
    }

    final decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      final message = decoded is Map && decoded['error'] is String ? decoded['error'] as String : 'Request failed (${res.statusCode})';
      throw ApiException(message, statusCode: res.statusCode);
    }
    return decoded as T;
  }
}
