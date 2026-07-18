import 'package:dio/dio.dart';

/// Generic client for the 7 structurally-identical financial document
/// endpoints (sales, purchases, receipts, payments, vouchers, challans,
/// receiving). [endpoint] is the URL segment, e.g. `'sales'`.
abstract class TransactionRemoteRepository {
  Future<Map<String, dynamic>> listDocuments(
    String endpoint, {
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? status,
    int page = 1,
    int size = 20,
  });

  Future<Map<String, dynamic>> getDocument(String endpoint, String id);

  Future<Map<String, dynamic>> createDocument(
    String endpoint,
    Map<String, dynamic> payload,
  );

  Future<Map<String, dynamic>> cancelDocument(String endpoint, String id);
}

class TransactionRemoteRepositoryImpl implements TransactionRemoteRepository {
  final Dio dio;
  final String baseUrl;

  TransactionRemoteRepositoryImpl({required this.dio, required this.baseUrl});

  @override
  Future<Map<String, dynamic>> listDocuments(
    String endpoint, {
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? status,
    int page = 1,
    int size = 20,
  }) async {
    try {
      final response = await dio.get(
        '$baseUrl/api/v1/$endpoint',
        queryParameters: {
          'page': page,
          'size': size,
          if (dateFrom != null) 'date_from': dateFrom.toIso8601String(),
          if (dateTo != null) 'date_to': dateTo.toIso8601String(),
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
          if (steelItemId != null) 'steel_item_id': steelItemId,
          if (status != null) 'status': status,
        },
      );
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to list $endpoint: ${_message(e)}');
    }
  }

  @override
  Future<Map<String, dynamic>> getDocument(String endpoint, String id) async {
    try {
      final response = await dio.get('$baseUrl/api/v1/$endpoint/$id');
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to load $endpoint record: ${_message(e)}');
    }
  }

  @override
  Future<Map<String, dynamic>> createDocument(
    String endpoint,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await dio.post('$baseUrl/api/v1/$endpoint', data: payload);
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception(_message(e));
    }
  }

  @override
  Future<Map<String, dynamic>> cancelDocument(String endpoint, String id) async {
    try {
      final response = await dio.delete('$baseUrl/api/v1/$endpoint/$id');
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception(_message(e));
    }
  }

  String _message(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }
      if (data is Map && data['detail'] is String) {
        return data['detail'] as String;
      }
    }
    return error.toString();
  }
}
