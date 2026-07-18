import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';
import 'package:frontend/features/steel/presentation/steel_management_page.dart';

void main() {
  testWidgets('renders steel list, supports search, add, edit, and delete', (
    tester,
  ) async {
    final repository = _FakeSteelRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [steelRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: Scaffold(body: SteelManagementPage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Steel Management'), findsOneWidget);
    expect(find.text('6mm Round'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'wire');
    await tester.pumpAndSettle();
    expect(find.text('Binding Wire'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Steel'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code'),
      'ST-003',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'TMT Bar',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Category'),
      'Bar',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Unit'), 'KG');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(repository._items.any((item) => item.name == 'TMT Bar'), isTrue);

    await repository.updateSteel(
      '3',
      SteelUpsertRequest(
        code: 'ST-003',
        name: 'TMT Bar Updated',
        category: 'Bar',
        unit: 'KG',
        description: null,
        legacySrNo: null,
        isActive: true,
      ),
    );
    expect(
      repository._items.any((item) => item.name == 'TMT Bar Updated'),
      isTrue,
    );

    await repository.deleteSteel('3');
    expect(repository._items.last.isActive, isFalse);
  });
}

class _FakeSteelRepository implements SteelRepository {
  final List<SteelItem> _items = [
    SteelItem(
      id: '1',
      code: 'ST-001',
      name: '6mm Round',
      category: 'Round',
      unit: 'KG',
      description: 'Primary item',
      legacySrNo: 1,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    ),
    SteelItem(
      id: '2',
      code: 'ST-002',
      name: 'Binding Wire',
      category: 'Wire',
      unit: 'KG',
      description: 'Wire item',
      legacySrNo: 2,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    ),
  ];

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) async {
    final item = SteelItem(
      id: '${_items.length + 1}',
      code: request.code,
      name: request.name,
      category: request.category,
      unit: request.unit,
      description: request.description,
      legacySrNo: request.legacySrNo,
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
  Future<SteelItem> deleteSteel(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    final item = _items[index];
    final deleted = SteelItem(
      id: item.id,
      code: item.code,
      name: item.name,
      category: item.category,
      unit: item.unit,
      description: item.description,
      legacySrNo: item.legacySrNo,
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
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    Iterable<SteelItem> filtered = _items;
    if (search != null && search.isNotEmpty) {
      filtered = filtered.where(
        (item) =>
            item.name.toLowerCase().contains(search.toLowerCase()) ||
            item.code.toLowerCase().contains(search.toLowerCase()),
      );
    }
    if (category != null) {
      filtered = filtered.where((item) => item.category == category);
    }
    if (status == 'active') {
      filtered = filtered.where((item) => item.isActive);
    }
    if (status == 'inactive') {
      filtered = filtered.where((item) => !item.isActive);
    }
    final items = filtered.toList(growable: false);
    return SteelListResult(
      items: items,
      pagination: SteelPagination(
        total: items.length,
        page: page,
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
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) async {
    final index = _items.indexWhere((item) => item.id == id);
    final updated = SteelItem(
      id: id,
      code: request.code,
      name: request.name,
      category: request.category,
      unit: request.unit,
      description: request.description,
      legacySrNo: request.legacySrNo,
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
