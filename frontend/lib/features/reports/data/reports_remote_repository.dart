import 'package:dio/dio.dart';

abstract class ReportsRemoteRepository {
  Future<Map<String, dynamic>> getSaleRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? customerId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  });

  Future<Map<String, dynamic>> getPurchaseRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? supplierId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  });

  Future<List<Map<String, dynamic>>> getTransactionReport({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? documentType,
    String? vehicleNo,
  });

  Future<List<Map<String, dynamic>>> getStockReport({String filter = 'all'});
}

class ReportsRemoteRepositoryImpl implements ReportsRemoteRepository {
  final Dio dio;
  final String baseUrl;

  ReportsRemoteRepositoryImpl({required this.dio, required this.baseUrl});

  Future<T> _get<T>(String path, T Function(dynamic data) map, {Map<String, dynamic>? query}) async {
    try {
      final response = await dio.get('$baseUrl/api/v1$path', queryParameters: query);
      return map(response.data['data']);
    } catch (e) {
      throw Exception(_message(e, 'Failed to load $path'));
    }
  }

  String _message(Object error, String fallback) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['detail'] is String) return data['detail'] as String;
      if (data is Map && data['message'] is String) return data['message'] as String;
    }
    return '$fallback: $error';
  }

  Map<String, dynamic> _query(Map<String, dynamic> raw) {
    return {for (final entry in raw.entries) if (entry.value != null) entry.key: entry.value};
  }

  @override
  Future<Map<String, dynamic>> getSaleRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? customerId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  }) {
    return _get(
      '/reports/sales',
      (data) => data as Map<String, dynamic>,
      query: _query({
        'date_from': dateFrom?.toIso8601String(),
        'date_to': dateTo?.toIso8601String(),
        'customer_id': customerId,
        'steel_item_id': steelItemId,
        'vehicle_no': vehicleNo,
        'group_by': groupBy,
      }),
    );
  }

  @override
  Future<Map<String, dynamic>> getPurchaseRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? supplierId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  }) {
    return _get(
      '/reports/purchases',
      (data) => data as Map<String, dynamic>,
      query: _query({
        'date_from': dateFrom?.toIso8601String(),
        'date_to': dateTo?.toIso8601String(),
        'supplier_id': supplierId,
        'steel_item_id': steelItemId,
        'vehicle_no': vehicleNo,
        'group_by': groupBy,
      }),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getTransactionReport({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? documentType,
    String? vehicleNo,
  }) {
    return _get(
      '/reports/transactions',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: _query({
        'date_from': dateFrom?.toIso8601String(),
        'date_to': dateTo?.toIso8601String(),
        'search': search,
        'steel_item_id': steelItemId,
        'document_type': documentType,
        'vehicle_no': vehicleNo,
      }),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getStockReport({String filter = 'all'}) {
    return _get(
      '/reports/stock',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: {'filter': filter},
    );
  }
}
