import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import '../application/supplier_controller.dart';
import '../data/supplier_models.dart';

class SupplierManagementPage extends ConsumerStatefulWidget {
  const SupplierManagementPage({super.key});

  @override
  ConsumerState<SupplierManagementPage> createState() =>
      _SupplierManagementPageState();
}

class _SupplierManagementPageState
    extends ConsumerState<SupplierManagementPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(supplierManagementControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(supplierManagementControllerProvider);
    final controller = ref.read(supplierManagementControllerProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            title: 'Supplier Management',
            subtitle:
                'Create, edit, search, filter, paginate, and soft-delete supplier masters.',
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
                          labelText: 'Search suppliers',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (value) => controller.search(value),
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
                                  await showDialog<SupplierUpsertRequest>(
                                    context: context,
                                    builder: (context) =>
                                        const _SupplierFormDialog(
                                          title: 'Add Supplier',
                                        ),
                                  );
                              if (result != null) {
                                await controller.createSupplier(result);
                              }
                            },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Supplier'),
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
                _SupplierTable(
                  state: state,
                  onSort: (column, ascending) =>
                      controller.setSort(column, ascending ? 'asc' : 'desc'),
                  onEdit: (item) async {
                    final result = await showDialog<SupplierUpsertRequest>(
                      context: context,
                      builder: (context) => _SupplierFormDialog(
                        title: 'Edit Supplier',
                        initialItem: item,
                      ),
                    );
                    if (result != null) {
                      await controller.updateSupplier(item.id, result);
                    }
                  },
                  onDelete: (item) async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Supplier'),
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
                      await controller.deleteSupplier(item.id);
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

class _SupplierTable extends StatelessWidget {
  const _SupplierTable({
    required this.state,
    required this.onSort,
    required this.onEdit,
    required this.onDelete,
  });

  final SupplierManagementState state;
  final void Function(String column, bool ascending) onSort;
  final ValueChanged<SupplierItem> onEdit;
  final ValueChanged<SupplierItem> onDelete;

  @override
  Widget build(BuildContext context) {
    if (state.items.isEmpty && !state.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No supplier records found.'),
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
            label: const Text('Name'),
            onSort: (i, asc) => onSort('name', asc),
          ),
          DataColumn(
            label: const Text('Mobile'),
            onSort: (i, asc) => onSort('mobile', asc),
          ),
          DataColumn(
            label: const Text('Phone'),
            onSort: (i, asc) => onSort('phone', asc),
          ),
          const DataColumn(label: Text('Status')),
          const DataColumn(label: Text('Actions')),
        ],
        rows: state.items
            .map(
              (item) => DataRow(
                cells: [
                  DataCell(Text(item.name)),
                  DataCell(Text(item.mobile)),
                  DataCell(Text(item.phone ?? '-')),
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
      case 'name':
        return 0;
      case 'mobile':
        return 1;
      case 'phone':
        return 2;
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

  final SupplierPagination pagination;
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

class _SupplierFormDialog extends StatefulWidget {
  const _SupplierFormDialog({required this.title, this.initialItem});

  final String title;
  final SupplierItem? initialItem;

  @override
  State<_SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<_SupplierFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _mobileController = TextEditingController(text: item?.mobile ?? '');
    _phoneController = TextEditingController(text: item?.phone ?? '');
    _addressController = TextEditingController(text: item?.address ?? '');
    _isActive = item?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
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
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mobileController,
                  decoration: const InputDecoration(labelText: 'Mobile'),
                  keyboardType: TextInputType.phone,
                  validator: _mobileValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _isActive,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active'),
                  onChanged: (value) => setState(() => _isActive = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() != true) {
              return;
            }
            Navigator.of(context).pop(
              SupplierUpsertRequest(
                name: _nameController.text.trim(),
                mobile: _mobileController.text.trim(),
                phone: _phoneController.text.trim().isEmpty
                    ? null
                    : _phoneController.text.trim(),
                address: _addressController.text.trim().isEmpty
                    ? null
                    : _addressController.text.trim(),
                isActive: _isActive,
              ),
            );
          },
          child: Text(widget.initialItem == null ? 'Create' : 'Save'),
        ),
      ],
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  String? _mobileValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Required';
    }
    if (!RegExp(r'^[0-9+()\-\s]{7,32}$').hasMatch(text)) {
      return 'Invalid mobile number';
    }
    return null;
  }
}
