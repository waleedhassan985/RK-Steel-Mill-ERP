import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../auth/application/auth_controller.dart';
import '../data/supplier_models.dart';
import '../data/supplier_remote_repository.dart';
import '../data/supplier_repository.dart';

class SupplierQuery {
  const SupplierQuery({
    this.search,
    this.status = 'all',
    this.page = 1,
    this.size = 10,
    this.sortBy = 'name',
    this.sortOrder = 'asc',
  });

  final String? search;
  final String status;
  final int page;
  final int size;
  final String sortBy;
  final String sortOrder;

  SupplierQuery copyWith({
    String? search,
    String? status,
    int? page,
    int? size,
    String? sortBy,
    String? sortOrder,
  }) {
    return SupplierQuery(
      search: search ?? this.search,
      status: status ?? this.status,
      page: page ?? this.page,
      size: size ?? this.size,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class SupplierManagementState {
  const SupplierManagementState({
    required this.query,
    required this.items,
    required this.pagination,
    required this.isLoading,
    required this.isSubmitting,
    required this.errorMessage,
  });

  factory SupplierManagementState.initial() {
    return const SupplierManagementState(
      query: SupplierQuery(),
      items: <SupplierItem>[],
      pagination: SupplierPagination(
        total: 0,
        page: 1,
        size: 10,
        totalPages: 0,
        sortBy: 'name',
        sortOrder: 'asc',
        search: null,
        status: 'all',
      ),
      isLoading: false,
      isSubmitting: false,
      errorMessage: null,
    );
  }

  final SupplierQuery query;
  final List<SupplierItem> items;
  final SupplierPagination pagination;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;

  SupplierManagementState copyWith({
    SupplierQuery? query,
    List<SupplierItem>? items,
    SupplierPagination? pagination,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return SupplierManagementState(
      query: query ?? this.query,
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}

final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final authState = ref.watch(authControllerProvider);
  return SupplierRemoteRepository(
    apiClient: apiClient,
    accessTokenProvider: () => authState.tokens?.accessToken,
  );
});

final supplierManagementControllerProvider =
    StateNotifierProvider<
      SupplierManagementController,
      SupplierManagementState
    >((ref) {
      final repository = ref.watch(supplierRepositoryProvider);
      return SupplierManagementController(repository);
    });

class SupplierManagementController
    extends StateNotifier<SupplierManagementState> {
  SupplierManagementController(this._repository)
    : super(SupplierManagementState.initial());

  final SupplierRepository _repository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _repository.listSuppliers(
        search: state.query.search,
        status: state.query.status,
        page: state.query.page,
        size: state.query.size,
        sortBy: state.query.sortBy,
        sortOrder: state.query.sortOrder,
      );
      state = state.copyWith(
        items: result.items,
        pagination: result.pagination,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> search(String? value) async =>
      _reload(query: state.query.copyWith(search: _normalize(value), page: 1));

  Future<void> setStatus(String value) async =>
      _reload(query: state.query.copyWith(status: value, page: 1));

  Future<void> setSort(String sortBy, String sortOrder) async => _reload(
    query: state.query.copyWith(sortBy: sortBy, sortOrder: sortOrder, page: 1),
  );

  Future<void> setPage(int page) async =>
      _reload(query: state.query.copyWith(page: page));

  Future<void> clearFilters() async => _reload(query: const SupplierQuery());

  Future<void> createSupplier(SupplierUpsertRequest request) async {
    await _mutate(() async {
      await _repository.createSupplier(request);
      await load();
    });
  }

  Future<void> updateSupplier(String id, SupplierUpsertRequest request) async {
    await _mutate(() async {
      await _repository.updateSupplier(id, request);
      await load();
    });
  }

  Future<void> deleteSupplier(String id) async {
    await _mutate(() async {
      await _repository.deleteSupplier(id);
      await load();
    });
  }

  Future<void> _reload({required SupplierQuery query}) async {
    state = state.copyWith(query: query);
    await load();
  }

  Future<void> _mutate(Future<void> Function() action) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await action();
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
      rethrow;
    }
    state = state.copyWith(isSubmitting: false, errorMessage: null);
  }

  String? _normalize(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }
}
