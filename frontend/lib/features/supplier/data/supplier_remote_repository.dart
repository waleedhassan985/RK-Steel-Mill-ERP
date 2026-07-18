import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_client.dart';
import 'supplier_models.dart';
import 'supplier_repository.dart';

class SupplierRemoteRepository implements SupplierRepository {
  SupplierRemoteRepository({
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
  Future<SupplierListResult> listSuppliers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final uri = _apiClient
        .endpoint('/suppliers')
        .replace(
          queryParameters: <String, String>{
            if (search != null && search.trim().isNotEmpty)
              'search': search.trim(),
            'status': status,
            'page': '$page',
            'size': '$size',
            'sort_by': sortBy,
            'sort_order': sortOrder,
          },
        );
    final response = await _httpClient.get(uri, headers: _headers());
    return SupplierListResult.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<SupplierItem> createSupplier(SupplierUpsertRequest request) async {
    final response = await _httpClient.post(
      _apiClient.endpoint('/suppliers'),
      headers: _headers(),
      body: jsonEncode(request.toJson()),
    );
    return SupplierItem.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<SupplierItem> updateSupplier(
    String id,
    SupplierUpsertRequest request,
  ) async {
    final response = await _httpClient.put(
      _apiClient.endpoint('/suppliers/$id'),
      headers: _headers(),
      body: jsonEncode(request.toJson()),
    );
    return SupplierItem.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<SupplierItem> deleteSupplier(String id) async {
    final response = await _httpClient.delete(
      _apiClient.endpoint('/suppliers/$id'),
      headers: _headers(),
    );
    return SupplierItem.fromJson(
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
          'Supplier request failed.';
      throw SupplierRemoteException(message);
    }
    return body;
  }
}

class SupplierRemoteException implements Exception {
  SupplierRemoteException(this.message);

  final String message;

  @override
  String toString() => message;
}
