import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/customer/application/customer_controller.dart';
import 'package:frontend/features/customer/data/customer_models.dart';
import 'package:frontend/features/customer/data/customer_repository.dart';
import 'package:frontend/features/reports/data/reports_remote_repository.dart';
import 'package:frontend/features/reports/presentation/reports_controller.dart';
import 'package:frontend/features/reports/presentation/reports_page.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';
import 'package:frontend/features/supplier/application/supplier_controller.dart';
import 'package:frontend/features/supplier/data/supplier_models.dart';
import 'package:frontend/features/supplier/data/supplier_repository.dart';

class _FakeReportsRepository implements ReportsRemoteRepository {
  @override
  Future<Map<String, dynamic>> getSaleRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? customerId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  }) async {
    return {
      'group_by': groupBy,
      'total_quantity': '10',
      'total_amount': '1000',
      'rows': [
        {
          'document_no': 'SAL-00001',
          'date': '2026-01-01T00:00:00Z',
          'party_name': 'Test Customer',
          'item_name': '6mm Round',
          'quantity_kg': '10',
          'rate': '100',
          'amount': '1000',
          'vehicle_no': 'TRK-1',
        },
      ],
      'groups': null,
    };
  }

  @override
  Future<Map<String, dynamic>> getPurchaseRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? supplierId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  }) async => {'group_by': groupBy, 'total_quantity': '0', 'total_amount': '0', 'rows': <Map<String, dynamic>>[]};

  @override
  Future<List<Map<String, dynamic>>> getTransactionReport({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? documentType,
    String? vehicleNo,
  }) async => [];

  @override
  Future<List<Map<String, dynamic>>> getStockReport({String filter = 'all'}) async => [];
}

class _FakeCustomerRepo implements CustomerRepository {
  @override
  Future<CustomerListResult> listCustomers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async => CustomerListResult(
    items: const [],
    pagination: CustomerPagination(
      total: 0,
      page: 1,
      size: size,
      totalPages: 0,
      sortBy: sortBy,
      sortOrder: sortOrder,
      search: search,
      status: status,
    ),
  );

  @override
  Future<CustomerItem> createCustomer(CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> updateCustomer(String id, CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> deleteCustomer(String id) => throw UnimplementedError();
}

class _FakeSupplierRepo implements SupplierRepository {
  @override
  Future<SupplierListResult> listSuppliers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async => SupplierListResult(
    items: const [],
    pagination: SupplierPagination(
      total: 0,
      page: 1,
      size: size,
      totalPages: 0,
      sortBy: sortBy,
      sortOrder: sortOrder,
      search: search,
      status: status,
    ),
  );

  @override
  Future<SupplierItem> createSupplier(SupplierUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SupplierItem> updateSupplier(String id, SupplierUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SupplierItem> deleteSupplier(String id) => throw UnimplementedError();
}

class _FakeSteelRepo implements SteelRepository {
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
  group('Reports Feature', () {
    testWidgets('ReportsPage defaults to Sale Register and shows its rows', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportsRepositoryProvider.overrideWithValue(_FakeReportsRepository()),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepo()),
            supplierRepositoryProvider.overrideWithValue(_FakeSupplierRepo()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepo()),
          ],
          child: const MaterialApp(home: Scaffold(body: ReportsPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reports'), findsWidgets);
      expect(find.text('SAL-00001'), findsOneWidget);
      expect(find.text('Test Customer'), findsOneWidget);
    });

    testWidgets('Can switch to the Stock Report view', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportsRepositoryProvider.overrideWithValue(_FakeReportsRepository()),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepo()),
            supplierRepositoryProvider.overrideWithValue(_FakeSupplierRepo()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepo()),
          ],
          child: const MaterialApp(home: Scaffold(body: ReportsPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sale Register'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stock Report').last);
      await tester.pumpAndSettle();

      expect(find.text('Filter'), findsOneWidget);
    });
  });
}
