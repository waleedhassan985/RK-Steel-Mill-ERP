import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_client.dart';
import 'auth_models.dart';
import 'auth_repository.dart';

class AuthRemoteRepository implements AuthRepository {
  AuthRemoteRepository({required ApiClient apiClient, http.Client? httpClient})
      : _apiClient = apiClient,
        _httpClient = httpClient ?? http.Client();

  final ApiClient _apiClient;
  final http.Client _httpClient;

  @override
  Future<AuthSession> login({required String username, required String password}) async {
    final response = await _httpClient.post(
      _apiClient.endpoint('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final payload = _decodeResponse(response);
    return AuthSession.fromJson(payload['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout({required String accessToken}) async {
    await _httpClient.post(
      _apiClient.endpoint('/auth/logout'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400 || body['success'] != true) {
      final message = body['message'] as String? ?? body['detail'] as String? ?? 'Authentication request failed.';
      throw AuthRemoteException(message);
    }
    return body;
  }
}

class AuthRemoteException implements Exception {
  AuthRemoteException(this.message);

  final String message;

  @override
  String toString() => message;
}
