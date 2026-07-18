import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../data/inventory_remote_repository.dart';
import '../../transactions/presentation/transaction_controller.dart' show dioProvider;

String _apiOrigin(String apiBaseUrl) => apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');

final inventoryRepositoryProvider = Provider<InventoryRemoteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final appConfig = ref.watch(appConfigProvider);
  return InventoryRemoteRepositoryImpl(dio: dio, baseUrl: _apiOrigin(appConfig.apiBaseUrl));
});

final stockSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.watch(inventoryRepositoryProvider);
  return repository.getStockSummary();
});

final stockHistoryProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>(
  (ref, steelItemId) async {
    final repository = ref.watch(inventoryRepositoryProvider);
    return repository.getStockHistory(steelItemId: steelItemId);
  },
);

final stockAdjustmentHistoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(inventoryRepositoryProvider);
  return repository.getStockAdjustmentHistory();
});

final stockByItemProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, steelItemId) async {
    final repository = ref.watch(inventoryRepositoryProvider);
    return repository.getStockSummary(steelItemId: steelItemId);
  },
);

final currentStockProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(inventoryRepositoryProvider);
  return repository.getCurrentStock();
});

final stockAgingProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(inventoryRepositoryProvider);
  return repository.getStockAging();
});

class MovementQuery {
  const MovementQuery({this.steelItemId, this.days = 30});

  final String? steelItemId;
  final int days;

  @override
  bool operator ==(Object other) =>
      other is MovementQuery && other.steelItemId == steelItemId && other.days == days;

  @override
  int get hashCode => Object.hash(steelItemId, days);
}

final movementAnalysisProvider = FutureProvider.family<Map<String, dynamic>, MovementQuery>(
  (ref, query) async {
    final repository = ref.watch(inventoryRepositoryProvider);
    return repository.getMovementAnalysis(steelItemId: query.steelItemId, days: query.days);
  },
);

final movementSeriesProvider = FutureProvider.family<List<Map<String, dynamic>>, MovementQuery>(
  (ref, query) async {
    final repository = ref.watch(inventoryRepositoryProvider);
    return repository.getMovementSeries(steelItemId: query.steelItemId, days: query.days);
  },
);

final velocityRankingProvider = FutureProvider.family<List<Map<String, dynamic>>, int>(
  (ref, days) async {
    final repository = ref.watch(inventoryRepositoryProvider);
    return repository.getVelocityRanking(days: days);
  },
);
