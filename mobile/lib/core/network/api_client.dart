/// HTTP client wrapper for API communication.
/// Handles request/response processing and error handling.
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../storage/local_storage.dart';
import 'api_response.dart';

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  String? _token;

  Future<void> loadToken() async {
    _token = await LocalStorage.instance.loadToken();
  }

  Future<String?> getToken() async {
    if (_token == null) await loadToken();
    return _token;
  }

  Future<void> setToken(String token) async {
    _token = token;
    await LocalStorage.instance.saveToken(token);
  }

  Future<void> clearToken() async {
    _token = null;
    await LocalStorage.instance.clearAll();
  }

  bool get isAuthenticated => _token != null;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    required T Function(Map<String, Object?> json) parser,
    bool auth = false,
  }) async {
    if (auth && _token == null) await loadToken();
    return _request('GET', endpoint, parser: parser);
  }

  Future<ApiResponse<T>> getList<T>(
    String endpoint, {
    required T Function(List<Object?> json) parser,
    bool auth = false,
  }) async {
    if (auth && _token == null) await loadToken();
    return _requestList('GET', endpoint, parser: parser);
  }

  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    required T Function(Map<String, Object?> json) parser,
    Map<String, Object?>? body,
    bool auth = false,
    int expectedStatus = 200,
  }) async {
    if (auth && _token == null) await loadToken();
    return _request('POST', endpoint, parser: parser, body: body, expectedStatus: expectedStatus);
  }

  Future<ApiResponse<void>> postVoid(
    String endpoint, {
    Map<String, Object?>? body,
    bool auth = false,
    int expectedStatus = 200,
  }) async {
    if (auth && _token == null) await loadToken();
    return _requestVoid('POST', endpoint, body: body, expectedStatus: expectedStatus);
  }

  Future<ApiResponse<void>> delete(
    String endpoint, {
    bool auth = false,
  }) async {
    if (auth && _token == null) await loadToken();
    return _requestVoid('DELETE', endpoint);
  }

  Future<ApiResponse<T>> _request<T>(
    String method,
    String endpoint, {
    required T Function(Map<String, Object?> json) parser,
    Map<String, Object?>? body,
    int expectedStatus = 200,
  }) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');

    try {
      final response = await _sendRequest(method, url, body);

      if (response.body.isEmpty) {
        return ApiResponse(status: 'error', message: 'Server returned empty response');
      }

      final json = jsonDecode(response.body) as Map<String, Object?>;
      final status = json['status'] as String? ?? 'error';
      final message = json['message'] as String? ?? '';

      if (response.statusCode == expectedStatus && status == 'success') {
        final data = json['data'] as Map<String, Object?>?;
        return ApiResponse(
          status: status,
          message: message,
          data: data != null ? parser(data) : null,
        );
      }

      return ApiResponse(status: status, message: message);
    } catch (e) {
      return ApiResponse(status: 'error', message: 'Network error: $e');
    }
  }

  Future<ApiResponse<T>> _requestList<T>(
    String method,
    String endpoint, {
    required T Function(List<Object?> json) parser,
    Map<String, Object?>? body,
    int expectedStatus = 200,
  }) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');

    try {
      final response = await _sendRequest(method, url, body);

      if (response.body.isEmpty) {
        return ApiResponse(status: 'error', message: 'Server returned empty response');
      }

      final json = jsonDecode(response.body) as Map<String, Object?>;
      final status = json['status'] as String? ?? 'error';
      final message = json['message'] as String? ?? '';

      if (response.statusCode == expectedStatus && status == 'success') {
        final data = json['data'] as List<Object?>?;
        return ApiResponse(
          status: status,
          message: message,
          data: data != null ? parser(data) : null,
        );
      }

      return ApiResponse(status: status, message: message);
    } catch (e) {
      return ApiResponse(status: 'error', message: 'Network error: $e');
    }
  }

  Future<ApiResponse<void>> _requestVoid(
    String method,
    String endpoint, {
    Map<String, Object?>? body,
    int expectedStatus = 200,
  }) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');

    try {
      final response = await _sendRequest(method, url, body);

      if (response.body.isEmpty && response.statusCode == 204) {
        return const ApiResponse(status: 'success', message: 'Success');
      }

      final json = jsonDecode(response.body) as Map<String, Object?>;
      final status = json['status'] as String? ?? 'error';
      final message = json['message'] as String? ?? '';

      return ApiResponse(status: status, message: message);
    } catch (e) {
      return ApiResponse(status: 'error', message: 'Network error: $e');
    }
  }

  Future<http.Response> _sendRequest(String method, Uri url, Map<String, Object?>? body) async {
    switch (method) {
      case 'POST':
        return http.post(url, headers: _headers, body: body != null ? jsonEncode(body) : null)
            .timeout(AppConfig.requestTimeout);
      case 'DELETE':
        return http.delete(url, headers: _headers).timeout(AppConfig.requestTimeout);
      default:
        return http.get(url, headers: _headers).timeout(AppConfig.requestTimeout);
    }
  }
}
