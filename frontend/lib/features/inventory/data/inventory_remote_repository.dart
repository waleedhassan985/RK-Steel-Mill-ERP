import 'package:dio/dio.dart';

abstract class InventoryRemoteRepository {
  Future<Map<String, dynamic>> getStockSummary({String? steelItemId});

  Future<List<Map<String, dynamic>>> getStockHistory({String? steelItemId});

  Future<List<Map<String, dynamic>>> getStockAdjustmentHistory({String? steelItemId});

  Future<Map<String, dynamic>> createStockAdjustment(Map<String, dynamic> payload);

  Future<List<Map<String, dynamic>>> getCurrentStock();

  Future<List<Map<String, dynamic>>> getStockAging();

  Future<Map<String, dynamic>> getMovementAnalysis({String? steelItemId, int days = 30});

  Future<List<Map<String, dynamic>>> getMovementSeries({String? steelItemId, int days = 30});

  Future<List<Map<String, dynamic>>> getVelocityRanking({int days = 30});

  Future<Map<String, dynamic>> submitPhysicalCount(Map<String, dynamic> payload);
}

class InventoryRemoteRepositoryImpl implements InventoryRemoteRepository {
  final Dio dio;
  final String baseUrl;

  InventoryRemoteRepositoryImpl({required this.dio, required this.baseUrl});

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

  @override
  Future<Map<String, dynamic>> getStockSummary({String? steelItemId}) {
    return _get(
      '/stock',
      (data) => data as Map<String, dynamic>,
      query: {if (steelItemId != null) 'steel_item_id': steelItemId},
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getStockHistory({String? steelItemId}) {
    return _get(
      '/stock/history',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: {if (steelItemId != null) 'steel_item_id': steelItemId},
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getStockAdjustmentHistory({String? steelItemId}) {
    return _get(
      '/stock/adjustments',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: {if (steelItemId != null) 'steel_item_id': steelItemId},
    );
  }

  @override
  Future<Map<String, dynamic>> createStockAdjustment(Map<String, dynamic> payload) async {
    try {
      final response = await dio.post('$baseUrl/api/v1/stock/adjustment', data: payload);
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception(_message(e, 'Failed to create stock adjustment'));
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCurrentStock() {
    return _get('/inventory/current-stock', (data) => List<Map<String, dynamic>>.from(data ?? []));
  }

  @override
  Future<List<Map<String, dynamic>>> getStockAging() {
    return _get('/inventory/stock-aging', (data) => List<Map<String, dynamic>>.from(data ?? []));
  }

  @override
  Future<Map<String, dynamic>> getMovementAnalysis({String? steelItemId, int days = 30}) {
    return _get(
      '/inventory/movement-analysis',
      (data) => data as Map<String, dynamic>,
      query: {'days': days, if (steelItemId != null) 'steel_item_id': steelItemId},
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getMovementSeries({String? steelItemId, int days = 30}) {
    return _get(
      '/inventory/movement-series',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: {'days': days, if (steelItemId != null) 'steel_item_id': steelItemId},
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getVelocityRanking({int days = 30}) {
    return _get(
      '/inventory/velocity-ranking',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: {'days': days},
    );
  }

  @override
  Future<Map<String, dynamic>> submitPhysicalCount(Map<String, dynamic> payload) async {
    try {
      final response = await dio.post('$baseUrl/api/v1/inventory/physical-count', data: payload);
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception(_message(e, 'Failed to submit physical count'));
    }
  }
}
