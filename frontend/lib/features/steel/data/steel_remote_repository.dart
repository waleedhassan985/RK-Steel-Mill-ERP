import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_client.dart';
import 'steel_models.dart';
import 'steel_repository.dart';

class SteelRemoteRepository implements SteelRepository {
  SteelRemoteRepository({
    required ApiClient apiClient,
    required String? Function() accessTokenProvider,
    http.Client? httpClient,
  }) : _apiClient = apiClient,
       _accessTokenProvider = accessTokenProvider,
       _httpClient = httpClient ?? http.Client();

  final ApiClient _apiClient;
  final String? Function() _accessTokenProvider;
  final http.Client _httpClient;

  @override
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final uri = _apiClient
        .endpoint('/steel')
        .replace(
          queryParameters: <String, String>{
            if (search != null && search.trim().isNotEmpty)
              'search': search.trim(),
            if (category != null && category.trim().isNotEmpty)
              'category': category.trim(),
            'status': status,
            'page': '$page',
            'size': '$size',
            'sort_by': sortBy,
            'sort_order': sortOrder,
          },
        );
    final response = await _httpClient.get(uri, headers: _headers());
    return SteelListResult.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) async {
    final response = await _httpClient.post(
      _apiClient.endpoint('/steel'),
      headers: _headers(),
      body: jsonEncode(request.toJson()),
    );
    return SteelItem.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) async {
    final response = await _httpClient.put(
      _apiClient.endpoint('/steel/$id'),
      headers: _headers(),
      body: jsonEncode(request.toJson()),
    );
    return SteelItem.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<SteelItem> deleteSteel(String id) async {
    final response = await _httpClient.delete(
      _apiClient.endpoint('/steel/$id'),
      headers: _headers(),
    );
    return SteelItem.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  Map<String, String> _headers() {
    final token = _accessTokenProvider();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400 || body['success'] != true) {
      final message =
          body['message'] as String? ??
          body['detail'] as String? ??
          'Steel request failed.';
      throw SteelRemoteException(message);
    }
    return body;
  }
}

class SteelRemoteException implements Exception {
  SteelRemoteException(this.message);

  final String message;

  @override
  String toString() => message;
}
