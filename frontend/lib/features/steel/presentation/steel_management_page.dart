import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import '../application/steel_controller.dart';
import '../data/steel_models.dart';

class SteelManagementPage extends ConsumerStatefulWidget {
  const SteelManagementPage({super.key});

  @override
  ConsumerState<SteelManagementPage> createState() =>
      _SteelManagementPageState();
}

class _SteelManagementPageState extends ConsumerState<SteelManagementPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(steelManagementControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(steelManagementControllerProvider);
    final controller = ref.read(steelManagementControllerProvider.notifier);
    final categories =
        state.items
            .map((item) => item.category)
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            title: 'Steel Management',
            subtitle:
                'Create, edit, search, filter, sort, paginate, and soft-delete steel masters.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          labelText: 'Search steel',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (value) => controller.search(value),
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String>(
                        value: state.query.category ?? '',
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('All categories'),
                          ),
                          ...categories.map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                          ),
                        ],
                        onChanged: (value) => controller.setCategory(
                          value == null || value.isEmpty ? null : value,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: DropdownButtonFormField<String>(
                        value: state.query.status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All')),
                          DropdownMenuItem(
                            value: 'active',
                            child: Text('Active'),
                          ),
                          DropdownMenuItem(
                            value: 'inactive',
                            child: Text('Inactive'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            controller.setStatus(value);
                          }
                        },
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: state.isSubmitting
                          ? null
                          : () async {
                              final result =
                                  await showDialog<SteelUpsertRequest>(
                                    context: context,
                                    builder: (context) =>
                                        const _SteelFormDialog(
                                          title: 'Add Steel',
                                        ),
                                  );
                              if (result != null) {
                                await controller.createSteel(result);
                              }
                            },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Steel'),
                    ),
                    OutlinedButton.icon(
                      onPressed: state.isLoading
                          ? null
                          : controller.clearFilters,
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Reset Filters'),
                    ),
                  ],
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      state.errorMessage!,
                      style: TextStyle(color: colorScheme.onErrorContainer),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (state.isLoading)
                  const LinearProgressIndicator(minHeight: 3),
                const SizedBox(height: 16),
                _SteelTable(
                  state: state,
                  onSort: (column, ascending) =>
                      controller.setSort(column, ascending ? 'asc' : 'desc'),
                  onEdit: (item) async {
                    final result = await showDialog<SteelUpsertRequest>(
                      context: context,
                      builder: (context) => _SteelFormDialog(
                        title: 'Edit Steel',
                        initialItem: item,
                      ),
                    );
                    if (result != null) {
                      await controller.updateSteel(item.id, result);
                    }
                  },
                  onDelete: (item) async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Steel'),
                        content: Text(
                          'Deactivate ${item.name}? This will keep historical records intact.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await controller.deleteSteel(item.id);
                    }
                  },
                ),
                const SizedBox(height: 12),
                _PaginationBar(
                  pagination: state.pagination,
                  onPrevious: state.pagination.page > 1
                      ? () => controller.setPage(state.pagination.page - 1)
                      : null,
                  onNext: state.pagination.page < state.pagination.totalPages
                      ? () => controller.setPage(state.pagination.page + 1)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SteelTable extends StatelessWidget {
  const _SteelTable({
    required this.state,
    required this.onSort,
    required this.onEdit,
    required this.onDelete,
  });

  final SteelManagementState state;
  final void Function(String column, bool ascending) onSort;
  final ValueChanged<SteelItem> onEdit;
  final ValueChanged<SteelItem> onDelete;

  @override
  Widget build(BuildContext context) {
    if (state.items.isEmpty && !state.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No steel items found.'),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        sortColumnIndex: _sortIndex(state.pagination.sortBy),
        sortAscending: state.pagination.sortOrder == 'asc',
        columns: [
          DataColumn(
            label: const Text('Code'),
            onSort: (i, asc) => onSort('code', asc),
          ),
          DataColumn(
            label: const Text('Name'),
            onSort: (i, asc) => onSort('name', asc),
          ),
          DataColumn(
            label: const Text('Category'),
            onSort: (i, asc) => onSort('category', asc),
          ),
          DataColumn(
            label: const Text('Unit'),
            onSort: (i, asc) => onSort('unit', asc),
          ),
          DataColumn(label: const Text('Status')),
          const DataColumn(label: Text('Actions')),
        ],
        rows: state.items
            .map(
              (item) => DataRow(
                cells: [
                  DataCell(Text(item.code)),
                  DataCell(Text(item.name)),
                  DataCell(Text(item.category ?? '-')),
                  DataCell(Text(item.unit ?? '-')),
                  DataCell(Text(item.isActive ? 'Active' : 'Inactive')),
                  DataCell(
                    Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          onPressed: () => onEdit(item),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          onPressed: () => onDelete(item),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  int? _sortIndex(String sortBy) {
    switch (sortBy) {
      case 'code':
        return 0;
      case 'name':
        return 1;
      case 'category':
        return 2;
      case 'unit':
        return 3;
      default:
        return null;
    }
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.pagination,
    required this.onPrevious,
    required this.onNext,
  });

  final SteelPagination pagination;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Showing ${pagination.page} of ${pagination.totalPages == 0 ? 1 : pagination.totalPages} pages · ${pagination.total} records',
        ),
        const Spacer(),
        TextButton(onPressed: onPrevious, child: const Text('Previous')),
        const SizedBox(width: 8),
        TextButton(onPressed: onNext, child: const Text('Next')),
      ],
    );
  }
}

class _SteelFormDialog extends StatefulWidget {
  const _SteelFormDialog({required this.title, this.initialItem});

  final String title;
  final SteelItem? initialItem;

  @override
  State<_SteelFormDialog> createState() => _SteelFormDialogState();
}

class _SteelFormDialogState extends State<_SteelFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _unitController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _legacyController;
  late final TextEditingController _reorderLevelController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _codeController = TextEditingController(text: item?.code ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _categoryController = TextEditingController(text: item?.category ?? '');
    _unitController = TextEditingController(text: item?.unit ?? 'KG');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _legacyController = TextEditingController(
      text: item?.legacySrNo?.toString() ?? '',
    );
    _reorderLevelController = TextEditingController(
      text: item == null || item.reorderLevel == 0 ? '' : item.reorderLevel.toString(),
    );
    _isActive = item?.isActive ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    _legacyController.dispose();
    _reorderLevelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(labelText: 'Code'),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(labelText: 'Unit'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _legacyController,
                  decoration: const InputDecoration(labelText: 'Legacy SR No'),
                  keyboardType: TextInputType.number,
                  validator: _optionalPositiveInt,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reorderLevelController,
                  decoration: const InputDecoration(labelText: 'Reorder Level (kg)'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: _optionalNonNegativeDouble,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                  title: const Text('Active'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.initialItem == null ? 'Create' : 'Save'),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      SteelUpsertRequest(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        category: _normalize(_categoryController.text),
        unit: _normalize(_unitController.text),
        description: _normalize(_descriptionController.text),
        legacySrNo: int.tryParse(_legacyController.text.trim()),
        reorderLevel: double.tryParse(_reorderLevelController.text.trim()) ?? 0,
        isActive: _isActive,
      ),
    );
  }

  String? _required(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return 'Required field.';
    }
    return null;
  }

  String? _optionalPositiveInt(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return null;
    }
    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed < 1) {
      return 'Enter a valid positive number.';
    }
    return null;
  }

  String? _optionalNonNegativeDouble(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return null;
    }
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed < 0) {
      return 'Enter a valid non-negative number.';
    }
    return null;
  }

  String? _normalize(String value) {
    final normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }
}
