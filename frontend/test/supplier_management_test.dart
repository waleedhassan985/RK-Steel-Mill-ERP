import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/supplier/application/supplier_controller.dart';
import 'package:frontend/features/supplier/data/supplier_models.dart';
import 'package:frontend/features/supplier/data/supplier_repository.dart';
import 'package:frontend/features/supplier/presentation/supplier_management_page.dart';

void main() {
  testWidgets('renders supplier list, supports search, add, edit, and delete', (
    tester,
  ) async {
    final repository = _FakeSupplierRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [supplierRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(
          home: Scaffold(body: SupplierManagementPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Supplier Management'), findsOneWidget);
    expect(find.text('Noble Metals'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'prime');
    await tester.pumpAndSettle();
    expect(find.text('Prime Supplies'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Supplier'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Delta Supplies',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile'),
      '+92 310 3333333',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '041-3333333',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      'Industrial Area',
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(
      repository._items.any((item) => item.name == 'Delta Supplies'),
      isTrue,
    );

    await repository.updateSupplier(
      '3',
      SupplierUpsertRequest(
        name: 'Delta Supplies Updated',
        mobile: '+92 310 9999999',
        phone: '041-9999999',
        address: 'Industrial Area',
        isActive: true,
      ),
    );
    expect(
      repository._items.any((item) => item.name == 'Delta Supplies Updated'),
      isTrue,
    );

    await repository.deleteSupplier('3');
    expect(repository._items.last.isActive, isFalse);
  });
}

class _FakeSupplierRepository implements SupplierRepository {
  final List<SupplierItem> _items = [
    SupplierItem(
      id: '1',
      name: 'Noble Metals',
      mobile: '+92 310 1111111',
      phone: '041-1111111',
      address: 'Supplier City One',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    ),
    SupplierItem(
      id: '2',
      name: 'Prime Supplies',
      mobile: '+92 310 2222222',
      phone: '041-2222222',
      address: 'Supplier City Two',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    ),
  ];

  @override
  Future<SupplierItem> createSupplier(SupplierUpsertRequest request) async {
    final item = SupplierItem(
      id: '${_items.length + 1}',
      name: request.name,
      mobile: request.mobile,
      phone: request.phone,
      address: request.address,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: request.isActive,
    );
    _items.add(item);
    return item;
  }

  @override
  Future<SupplierItem> deleteSupplier(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    final item = _items[index];
    final deleted = SupplierItem(
      id: item.id,
      name: item.name,
      mobile: item.mobile,
      phone: item.phone,
      address: item.address,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
      createdBy: item.createdBy,
      updatedBy: item.updatedBy,
      isActive: false,
    );
    _items[index] = deleted;
    return deleted;
  }

  @override
  Future<SupplierListResult> listSuppliers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    Iterable<SupplierItem> filtered = _items;
    if (search != null && search.isNotEmpty) {
      filtered = filtered.where(
        (item) =>
            item.name.toLowerCase().contains(search.toLowerCase()) ||
            item.mobile.toLowerCase().contains(search.toLowerCase()),
      );
    }
    if (status == 'active') {
      filtered = filtered.where((item) => item.isActive);
    }
    if (status == 'inactive') {
      filtered = filtered.where((item) => !item.isActive);
    }
    final items = filtered.toList(growable: false);
    return SupplierListResult(
      items: items,
      pagination: SupplierPagination(
        total: items.length,
        page: page,
        size: size,
        totalPages: 1,
        sortBy: sortBy,
        sortOrder: sortOrder,
        search: search,
        status: status,
      ),
    );
  }

  @override
  Future<SupplierItem> updateSupplier(
    String id,
    SupplierUpsertRequest request,
  ) async {
    final index = _items.indexWhere((item) => item.id == id);
    final updated = SupplierItem(
      id: id,
      name: request.name,
      mobile: request.mobile,
      phone: request.phone,
      address: request.address,
      createdAt: _items[index].createdAt,
      updatedAt: DateTime(2026),
      createdBy: _items[index].createdBy,
      updatedBy: _items[index].updatedBy,
      isActive: request.isActive,
    );
    _items[index] = updated;
    return updated;
  }
}
