import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/di/providers.dart';
import '../../auth/application/auth_controller.dart';
import '../data/transaction_remote_repository.dart';

/// Base URL with the `/api/v1` suffix stripped, since every call site below
/// appends `/api/v1/...` itself.
String _apiOrigin(String apiBaseUrl) => apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');

final dioProvider = Provider<Dio>((ref) {
  final appConfig = ref.watch(appConfigProvider);
  final dio = Dio(BaseOptions(
    baseUrl: _apiOrigin(appConfig.apiBaseUrl),
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref.read(authControllerProvider).tokens?.accessToken;
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );
  return dio;
});

final transactionRepositoryProvider = Provider<TransactionRemoteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final appConfig = ref.watch(appConfigProvider);
  return TransactionRemoteRepositoryImpl(dio: dio, baseUrl: _apiOrigin(appConfig.apiBaseUrl));
});

/// Immutable filter/pagination state for a document list, keyed on
/// [endpoint] (e.g. `'sales'`). Used as a [FutureProvider.family] argument,
/// so equality/hashCode must reflect every field that affects the request.
class DocumentQuery {
  const DocumentQuery({
    required this.endpoint,
    this.dateFrom,
    this.dateTo,
    this.search,
    this.steelItemId,
    this.status,
    this.page = 1,
    this.size = 20,
  });

  final String endpoint;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String? search;
  final String? steelItemId;
  final String? status;
  final int page;
  final int size;

  DocumentQuery copyWith({
    DateTime? dateFrom,
    bool clearDateFrom = false,
    DateTime? dateTo,
    bool clearDateTo = false,
    String? search,
    bool clearSearch = false,
    String? steelItemId,
    bool clearSteelItemId = false,
    String? status,
    bool clearStatus = false,
    int? page,
  }) {
    return DocumentQuery(
      endpoint: endpoint,
      dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
      search: clearSearch ? null : (search ?? this.search),
      steelItemId: clearSteelItemId ? null : (steelItemId ?? this.steelItemId),
      status: clearStatus ? null : (status ?? this.status),
      page: page ?? this.page,
      size: size,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentQuery &&
        other.endpoint == endpoint &&
        other.dateFrom == dateFrom &&
        other.dateTo == dateTo &&
        other.search == search &&
        other.steelItemId == steelItemId &&
        other.status == status &&
        other.page == page &&
        other.size == size;
  }

  @override
  int get hashCode => Object.hash(endpoint, dateFrom, dateTo, search, steelItemId, status, page, size);
}

final documentListProvider = FutureProvider.family<Map<String, dynamic>, DocumentQuery>(
  (ref, query) async {
    final repository = ref.watch(transactionRepositoryProvider);
    return repository.listDocuments(
      query.endpoint,
      dateFrom: query.dateFrom,
      dateTo: query.dateTo,
      search: query.search,
      steelItemId: query.steelItemId,
      status: query.status,
      page: query.page,
      size: query.size,
    );
  },
);

final documentDetailProvider = FutureProvider.family<Map<String, dynamic>, (String endpoint, String id)>(
  (ref, params) async {
    final repository = ref.watch(transactionRepositoryProvider);
    return repository.getDocument(params.$1, params.$2);
  },
);
