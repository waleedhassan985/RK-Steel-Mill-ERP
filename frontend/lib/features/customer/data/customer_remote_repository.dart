import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_client.dart';
import 'customer_models.dart';
import 'customer_repository.dart';

class CustomerRemoteRepository implements CustomerRepository {
  CustomerRemoteRepository({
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
  Future<CustomerListResult> listCustomers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final uri = _apiClient
        .endpoint('/customers')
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
    return CustomerListResult.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<CustomerItem> createCustomer(CustomerUpsertRequest request) async {
    final response = await _httpClient.post(
      _apiClient.endpoint('/customers'),
      headers: _headers(),
      body: jsonEncode(request.toJson()),
    );
    return CustomerItem.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<CustomerItem> updateCustomer(
    String id,
    CustomerUpsertRequest request,
  ) async {
    final response = await _httpClient.put(
      _apiClient.endpoint('/customers/$id'),
      headers: _headers(),
      body: jsonEncode(request.toJson()),
    );
    return CustomerItem.fromJson(
      _decodeResponse(response)['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<CustomerItem> deleteCustomer(String id) async {
    final response = await _httpClient.delete(
      _apiClient.endpoint('/customers/$id'),
      headers: _headers(),
    );
    return CustomerItem.fromJson(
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
          'Customer request failed.';
      throw CustomerRemoteException(message);
    }
    return body;
  }
}

class CustomerRemoteException implements Exception {
  CustomerRemoteException(this.message);

  final String message;

  @override
  String toString() => message;
}
