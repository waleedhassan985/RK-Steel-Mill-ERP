import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/inventory/data/inventory_remote_repository.dart';
import 'package:frontend/features/inventory/presentation/inventory_controller.dart';
import 'package:frontend/features/inventory/presentation/stock_analysis_page.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';

class _FakeInventoryRepository implements InventoryRemoteRepository {
  @override
  Future<Map<String, dynamic>> getStockSummary({String? steelItemId}) async => {'current_stock': 0};

  @override
  Future<List<Map<String, dynamic>>> getStockHistory({String? steelItemId}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getStockAdjustmentHistory({String? steelItemId}) async => [];

  @override
  Future<Map<String, dynamic>> createStockAdjustment(Map<String, dynamic> payload) async => {};

  @override
  Future<List<Map<String, dynamic>>> getCurrentStock() async => [];

  @override
  Future<List<Map<String, dynamic>>> getStockAging() async => [];

  @override
  Future<Map<String, dynamic>> getMovementAnalysis({String? steelItemId, int days = 30}) async => {
    'total_inward': '200',
    'total_outward': '150',
    'average_daily_outflow': '5',
    'movement_variance': '2',
    'trend': 'INCREASING',
  };

  @override
  Future<List<Map<String, dynamic>>> getMovementSeries({String? steelItemId, int days = 30}) async => [
    {'movement_date': '2026-01-01', 'inward': '20', 'outward': '10'},
  ];

  @override
  Future<List<Map<String, dynamic>>> getVelocityRanking({int days = 30}) async => [
    {'item_code': 'RND-6', 'item_name': '6mm Round', 'total_inward': '200', 'total_outward': '150'},
  ];

  @override
  Future<Map<String, dynamic>> submitPhysicalCount(Map<String, dynamic> payload) async => {};
}

class _FakeSteelRepository implements SteelRepository {
  @override
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async => SteelListResult(
    items: const [],
    pagination: SteelPagination(
      total: 0,
      page: 1,
      size: size,
      totalPages: 0,
      sortBy: sortBy,
      sortOrder: sortOrder,
      search: search,
      category: category,
      status: status,
    ),
  );

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> deleteSteel(String id) => throw UnimplementedError();
}

void main() {
  group('Stock Analysis Feature', () {
    testWidgets('StockAnalysisPage shows movement trend summary and velocity ranking', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(_FakeInventoryRepository()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepository()),
          ],
          child: const MaterialApp(home: Scaffold(body: StockAnalysisPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Movement Trend'), findsOneWidget);
      expect(find.text('Trend: INCREASING'), findsOneWidget);
      expect(find.text('Velocity Ranking'), findsOneWidget);
      expect(find.textContaining('RND-6'), findsOneWidget);
    });
  });
}
