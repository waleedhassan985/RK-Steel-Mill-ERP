import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/inventory/data/inventory_remote_repository.dart';
import 'package:frontend/features/inventory/presentation/inventory_controller.dart';
import 'package:frontend/features/inventory/presentation/inventory_page.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';

class _FakeInventoryRepository implements InventoryRemoteRepository {
  @override
  Future<Map<String, dynamic>> getStockSummary({String? steelItemId}) async => {'current_stock': 250.5};

  @override
  Future<List<Map<String, dynamic>>> getStockHistory({String? steelItemId}) async => [
    {
      'transaction_date': '2026-01-01T00:00:00Z',
      'legacy_item_name': '6mm Round',
      'direction': 'in',
      'quantity_kg': '100',
      'document_no': 'ADJ-00001',
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> getStockAdjustmentHistory({String? steelItemId}) async => [];

  @override
  Future<Map<String, dynamic>> createStockAdjustment(Map<String, dynamic> payload) async => {'id': 'adj-1'};

  @override
  Future<List<Map<String, dynamic>>> getCurrentStock() async => [
    {
      'steel_item_id': 'item-1',
      'item_code': 'RND-6',
      'item_name': '6mm Round',
      'current_qty': '250.500',
      'reorder_level': '100',
      'status': 'HEALTHY',
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> getStockAging() async => [
    {
      'steel_item_id': 'item-1',
      'item_code': 'RND-6',
      'item_name': '6mm Round',
      'current_qty': '250.500',
      'aging_category': 'FRESH',
      'days_since_movement': 0,
    },
  ];

  @override
  Future<Map<String, dynamic>> getMovementAnalysis({String? steelItemId, int days = 30}) async => {
    'total_inward': '100',
    'total_outward': '50',
    'average_daily_outflow': '1.6',
    'movement_variance': '0.5',
    'trend': 'STABLE',
  };

  @override
  Future<List<Map<String, dynamic>>> getMovementSeries({String? steelItemId, int days = 30}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getVelocityRanking({int days = 30}) async => [];

  @override
  Future<Map<String, dynamic>> submitPhysicalCount(Map<String, dynamic> payload) async => {
    'document_id': null,
    'lines': [],
  };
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
  }) async {
    final item = SteelItem(
      id: 'item-1',
      code: 'RND-6',
      name: '6mm Round',
      category: null,
      unit: 'KG',
      description: null,
      legacySrNo: null,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    );
    return SteelListResult(
      items: [item],
      pagination: SteelPagination(
        total: 1,
        page: 1,
        size: size,
        totalPages: 1,
        sortBy: sortBy,
        sortOrder: sortOrder,
        search: search,
        category: category,
        status: status,
      ),
    );
  }

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> deleteSteel(String id) => throw UnimplementedError();
}

void main() {
  group('Inventory Feature', () {
    testWidgets('InventoryPage displays stock summary, aging, and recent movements', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(_FakeInventoryRepository()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepository()),
          ],
          child: const MaterialApp(home: Scaffold(body: InventoryPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Inventory Dashboard'), findsOneWidget);
      expect(find.text('RND-6'), findsOneWidget);
      expect(find.text('HEALTHY'), findsOneWidget);
      expect(find.text('FRESH'), findsWidgets);
    });

    testWidgets('Stock Adjustment dialog opens from the dashboard', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(_FakeInventoryRepository()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepository()),
          ],
          child: const MaterialApp(home: Scaffold(body: InventoryPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Stock Adjustment'));
      await tester.pumpAndSettle();

      expect(find.text('Weight (kg)'), findsWidgets);
      expect(find.text('Reason'), findsOneWidget);
    });
  });
}
