import 'package:dio/dio.dart';

abstract class AccountingRemoteRepository {
  Future<List<Map<String, dynamic>>> listAccountLedgers({String? search});

  Future<Map<String, dynamic>> getAccountLedger(String id);

  Future<Map<String, dynamic>> createAccountLedger(Map<String, dynamic> payload);

  Future<Map<String, dynamic>> updateAccountLedger(String id, Map<String, dynamic> payload);

  Future<void> deleteAccountLedger(String id);

  Future<List<Map<String, dynamic>>> getTrialBalance();

  Future<Map<String, dynamic>> getLedgerStatement(String accountId, {DateTime? dateFrom, DateTime? dateTo});

  Future<List<Map<String, dynamic>>> getCashBook({DateTime? dateFrom, DateTime? dateTo});

  Future<List<Map<String, dynamic>>> getBankBook({DateTime? dateFrom, DateTime? dateTo});

  Future<List<Map<String, dynamic>>> getCreditBook({DateTime? dateFrom, DateTime? dateTo});

  Future<List<Map<String, dynamic>>> getReceivables();

  Future<List<Map<String, dynamic>>> getPayables();

  Future<Map<String, dynamic>> getReconciliation();
}

class AccountingRemoteRepositoryImpl implements AccountingRemoteRepository {
  final Dio dio;
  final String baseUrl;

  AccountingRemoteRepositoryImpl({required this.dio, required this.baseUrl});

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

  Map<String, dynamic> _dateRangeQuery(DateTime? dateFrom, DateTime? dateTo) => {
    if (dateFrom != null) 'date_from': dateFrom.toIso8601String(),
    if (dateTo != null) 'date_to': dateTo.toIso8601String(),
  };

  @override
  Future<List<Map<String, dynamic>>> listAccountLedgers({String? search}) {
    return _get(
      '/account-ledgers',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: {if (search != null && search.trim().isNotEmpty) 'search': search.trim()},
    );
  }

  @override
  Future<Map<String, dynamic>> getAccountLedger(String id) {
    return _get('/account-ledgers/$id', (data) => data as Map<String, dynamic>);
  }

  @override
  Future<Map<String, dynamic>> createAccountLedger(Map<String, dynamic> payload) async {
    try {
      final response = await dio.post('$baseUrl/api/v1/account-ledgers', data: payload);
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception(_message(e, 'Failed to create account ledger'));
    }
  }

  @override
  Future<Map<String, dynamic>> updateAccountLedger(String id, Map<String, dynamic> payload) async {
    try {
      final response = await dio.put('$baseUrl/api/v1/account-ledgers/$id', data: payload);
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception(_message(e, 'Failed to update account ledger'));
    }
  }

  @override
  Future<void> deleteAccountLedger(String id) async {
    try {
      await dio.delete('$baseUrl/api/v1/account-ledgers/$id');
    } catch (e) {
      throw Exception(_message(e, 'Failed to deactivate account ledger'));
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getTrialBalance() {
    return _get('/accounting/trial-balance', (data) => List<Map<String, dynamic>>.from(data ?? []));
  }

  @override
  Future<Map<String, dynamic>> getLedgerStatement(String accountId, {DateTime? dateFrom, DateTime? dateTo}) {
    return _get(
      '/accounting/ledger-statement/$accountId',
      (data) => data as Map<String, dynamic>,
      query: _dateRangeQuery(dateFrom, dateTo),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getCashBook({DateTime? dateFrom, DateTime? dateTo}) {
    return _get(
      '/accounting/cash-book',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: _dateRangeQuery(dateFrom, dateTo),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getBankBook({DateTime? dateFrom, DateTime? dateTo}) {
    return _get(
      '/accounting/bank-book',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: _dateRangeQuery(dateFrom, dateTo),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getCreditBook({DateTime? dateFrom, DateTime? dateTo}) {
    return _get(
      '/accounting/credit-book',
      (data) => List<Map<String, dynamic>>.from(data ?? []),
      query: _dateRangeQuery(dateFrom, dateTo),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getReceivables() {
    return _get('/accounting/receivables', (data) => List<Map<String, dynamic>>.from(data ?? []));
  }

  @override
  Future<List<Map<String, dynamic>>> getPayables() {
    return _get('/accounting/payables', (data) => List<Map<String, dynamic>>.from(data ?? []));
  }

  @override
  Future<Map<String, dynamic>> getReconciliation() {
    return _get('/accounting/reconciliation', (data) => data as Map<String, dynamic>);
  }
}
