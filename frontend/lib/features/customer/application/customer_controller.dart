import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../auth/application/auth_controller.dart';
import '../data/customer_models.dart';
import '../data/customer_remote_repository.dart';
import '../data/customer_repository.dart';

class CustomerQuery {
  const CustomerQuery({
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

  CustomerQuery copyWith({
    String? search,
    String? status,
    int? page,
    int? size,
    String? sortBy,
    String? sortOrder,
  }) {
    return CustomerQuery(
      search: search ?? this.search,
      status: status ?? this.status,
      page: page ?? this.page,
      size: size ?? this.size,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class CustomerManagementState {
  const CustomerManagementState({
    required this.query,
    required this.items,
    required this.pagination,
    required this.isLoading,
    required this.isSubmitting,
    required this.errorMessage,
  });

  factory CustomerManagementState.initial() {
    return const CustomerManagementState(
      query: CustomerQuery(),
      items: <CustomerItem>[],
      pagination: CustomerPagination(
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

  final CustomerQuery query;
  final List<CustomerItem> items;
  final CustomerPagination pagination;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;

  CustomerManagementState copyWith({
    CustomerQuery? query,
    List<CustomerItem>? items,
    CustomerPagination? pagination,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return CustomerManagementState(
      query: query ?? this.query,
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final authState = ref.watch(authControllerProvider);
  return CustomerRemoteRepository(
    apiClient: apiClient,
    accessTokenProvider: () => authState.tokens?.accessToken,
  );
});

final customerManagementControllerProvider =
    StateNotifierProvider<
      CustomerManagementController,
      CustomerManagementState
    >((ref) {
      final repository = ref.watch(customerRepositoryProvider);
      return CustomerManagementController(repository);
    });

class CustomerManagementController
    extends StateNotifier<CustomerManagementState> {
  CustomerManagementController(this._repository)
    : super(CustomerManagementState.initial());

  final CustomerRepository _repository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _repository.listCustomers(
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

  Future<void> clearFilters() async => _reload(query: const CustomerQuery());

  Future<void> createCustomer(CustomerUpsertRequest request) async {
    await _mutate(() async {
      await _repository.createCustomer(request);
      await load();
    });
  }

  Future<void> updateCustomer(String id, CustomerUpsertRequest request) async {
    await _mutate(() async {
      await _repository.updateCustomer(id, request);
      await load();
    });
  }

  Future<void> deleteCustomer(String id) async {
    await _mutate(() async {
      await _repository.deleteCustomer(id);
      await load();
    });
  }

  Future<void> _reload({required CustomerQuery query}) async {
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
