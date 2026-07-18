import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../auth/application/auth_controller.dart';
import '../data/steel_models.dart';
import '../data/steel_remote_repository.dart';
import '../data/steel_repository.dart';

class SteelQuery {
  const SteelQuery({
    this.search,
    this.category,
    this.status = 'all',
    this.page = 1,
    this.size = 10,
    this.sortBy = 'name',
    this.sortOrder = 'asc',
  });

  final String? search;
  final String? category;
  final String status;
  final int page;
  final int size;
  final String sortBy;
  final String sortOrder;

  SteelQuery copyWith({
    String? search,
    String? category,
    String? status,
    int? page,
    int? size,
    String? sortBy,
    String? sortOrder,
  }) {
    return SteelQuery(
      search: search ?? this.search,
      category: category ?? this.category,
      status: status ?? this.status,
      page: page ?? this.page,
      size: size ?? this.size,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class SteelManagementState {
  const SteelManagementState({
    required this.query,
    required this.items,
    required this.pagination,
    required this.isLoading,
    required this.isSubmitting,
    required this.errorMessage,
  });

  factory SteelManagementState.initial() {
    return const SteelManagementState(
      query: SteelQuery(),
      items: <SteelItem>[],
      pagination: SteelPagination(
        total: 0,
        page: 1,
        size: 10,
        totalPages: 0,
        sortBy: 'name',
        sortOrder: 'asc',
        search: null,
        category: null,
        status: 'all',
      ),
      isLoading: false,
      isSubmitting: false,
      errorMessage: null,
    );
  }

  final SteelQuery query;
  final List<SteelItem> items;
  final SteelPagination pagination;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;

  SteelManagementState copyWith({
    SteelQuery? query,
    List<SteelItem>? items,
    SteelPagination? pagination,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return SteelManagementState(
      query: query ?? this.query,
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}

final steelRepositoryProvider = Provider<SteelRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final authState = ref.watch(authControllerProvider);
  return SteelRemoteRepository(
    apiClient: apiClient,
    accessTokenProvider: () => authState.tokens?.accessToken,
  );
});

final steelManagementControllerProvider =
    StateNotifierProvider<SteelManagementController, SteelManagementState>((
      ref,
    ) {
      final repository = ref.watch(steelRepositoryProvider);
      return SteelManagementController(repository);
    });

class SteelManagementController extends StateNotifier<SteelManagementState> {
  SteelManagementController(this._repository)
    : super(SteelManagementState.initial());

  final SteelRepository _repository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _repository.listSteel(
        search: state.query.search,
        category: state.query.category,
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
  Future<void> setCategory(String? value) async => _reload(
    query: state.query.copyWith(category: _normalize(value), page: 1),
  );
  Future<void> setStatus(String value) async =>
      _reload(query: state.query.copyWith(status: value, page: 1));
  Future<void> setSort(String sortBy, String sortOrder) async => _reload(
    query: state.query.copyWith(sortBy: sortBy, sortOrder: sortOrder, page: 1),
  );
  Future<void> setPage(int page) async =>
      _reload(query: state.query.copyWith(page: page));
  Future<void> clearFilters() async => _reload(query: const SteelQuery());

  Future<void> createSteel(SteelUpsertRequest request) async {
    await _mutate(() async {
      await _repository.createSteel(request);
      await load();
    });
  }

  Future<void> updateSteel(String id, SteelUpsertRequest request) async {
    await _mutate(() async {
      await _repository.updateSteel(id, request);
      await load();
    });
  }

  Future<void> deleteSteel(String id) async {
    await _mutate(() async {
      await _repository.deleteSteel(id);
      await load();
    });
  }

  Future<void> _reload({required SteelQuery query}) async {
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
