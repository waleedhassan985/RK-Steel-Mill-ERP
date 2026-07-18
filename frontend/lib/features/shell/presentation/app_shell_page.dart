import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../shared/widgets/section_card.dart';
import '../../auth/application/auth_controller.dart';
import '../../customer/presentation/customer_management_page.dart';
import '../../supplier/presentation/supplier_management_page.dart';
import '../../steel/presentation/steel_management_page.dart';
import '../../transactions/presentation/transactions_hub_page.dart';
import '../../inventory/presentation/inventory_page.dart';
import '../../accounting/presentation/accounting_page.dart';
import '../../reports/presentation/reports_page.dart';
import '../../migration/presentation/migration_page.dart';

class SteelAppShellPage extends ConsumerStatefulWidget {
  const SteelAppShellPage({super.key});

  @override
  ConsumerState<SteelAppShellPage> createState() => _SteelAppShellPageState();
}

class _SteelAppShellPageState extends ConsumerState<SteelAppShellPage> {
  int _selectedIndex = 0;

  static const _navigationItems = [
    _ShellNavigationItem(Icons.view_list_outlined, 'Steel Management'),
    _ShellNavigationItem(Icons.people_outline, 'Customer Management'),
    _ShellNavigationItem(Icons.local_shipping_outlined, 'Supplier Management'),
    _ShellNavigationItem(Icons.receipt_long_outlined, 'Transactions'),
    _ShellNavigationItem(Icons.inventory_2_outlined, 'Inventory'),
    _ShellNavigationItem(Icons.account_balance_outlined, 'Accounting'),
    _ShellNavigationItem(Icons.bar_chart_outlined, 'Reports'),
    _ShellNavigationItem(Icons.cloud_upload_outlined, 'Migration'),
    _ShellNavigationItem(Icons.dashboard_outlined, 'Dashboard'),
    _ShellNavigationItem(Icons.view_module_outlined, 'Workspace'),
    _ShellNavigationItem(Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final appConfig = ref.watch(appConfigProvider);
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      drawer: Builder(
        builder: (drawerContext) {
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 1080) {
                return const SizedBox.shrink();
              }

              return _Sidebar(
                appName: appConfig.appName,
                selectedIndex: _selectedIndex,
                items: _navigationItems,
                authState: authState,
                onSelect: (index) {
                  setState(() => _selectedIndex = index);
                  Navigator.of(drawerContext).pop();
                },
                onLogout: () =>
                    ref.read(authControllerProvider.notifier).logout(),
              );
            },
          );
        },
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 1080;
          final selectedItem = _navigationItems[_selectedIndex];

          return SafeArea(
            child: Row(
              children: [
                if (!isCompact)
                  _Sidebar(
                    appName: appConfig.appName,
                    selectedIndex: _selectedIndex,
                    items: _navigationItems,
                    authState: authState,
                    onSelect: (index) => setState(() => _selectedIndex = index),
                    onLogout: () =>
                        ref.read(authControllerProvider.notifier).logout(),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      _TopToolbar(
                        appName: appConfig.appName,
                        apiBaseUrl: appConfig.apiBaseUrl,
                        selectedItem: selectedItem,
                        onMenuPressed: isCompact
                            ? () => Scaffold.of(context).openDrawer()
                            : null,
                        onLogout: () =>
                            ref.read(authControllerProvider.notifier).logout(),
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.surface,
                                Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerLowest,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: _ShellContent(selectedItem: selectedItem),
                          ),
                        ),
                      ),
                      _StatusBar(
                        selectedItem: selectedItem,
                        authState: authState,
                        apiBaseUrl: appConfig.apiBaseUrl,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.appName,
    required this.selectedIndex,
    required this.items,
    required this.authState,
    required this.onSelect,
    required this.onLogout,
  });

  final String appName;
  final int selectedIndex;
  final List<_ShellNavigationItem> items;
  final AuthState authState;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 300,
      child: Drawer(
        backgroundColor: colorScheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appName,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Desktop application shell',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _ShellIdentityCard(authState: authState),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _NavigationTile(
                      item: item,
                      selected: index == selectedIndex,
                      onTap: () => onSelect(index),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.refresh_outlined),
                      label: const Text('Refresh shell'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: onLogout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopToolbar extends StatelessWidget {
  const _TopToolbar({
    required this.appName,
    required this.apiBaseUrl,
    required this.selectedItem,
    required this.onMenuPressed,
    required this.onLogout,
  });

  final String appName;
  final String apiBaseUrl;
  final _ShellNavigationItem selectedItem;
  final VoidCallback? onMenuPressed;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface.withOpacity(0.96),
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant.withOpacity(0.5),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          if (onMenuPressed != null)
            IconButton(onPressed: onMenuPressed, icon: const Icon(Icons.menu))
          else
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.layers_outlined,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  appName,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${selectedItem.label} · API ${apiBaseUrl.isEmpty ? 'not configured' : apiBaseUrl}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.account_circle_outlined),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _ShellContent extends StatelessWidget {
  const _ShellContent({required this.selectedItem});

  final _ShellNavigationItem selectedItem;

  @override
  Widget build(BuildContext context) {
    switch (selectedItem.label) {
      case 'Steel Management':
        return const SteelManagementPage();
      case 'Customer Management':
        return const CustomerManagementPage();
      case 'Supplier Management':
        return const SupplierManagementPage();
      case 'Transactions':
        return const TransactionsHubPage();
      case 'Inventory':
        return const InventoryPage();
      case 'Accounting':
        return const AccountingPage();
      case 'Reports':
        return const ReportsPage();
      case 'Migration':
        return const MigrationPage();
      default:
        return SectionCard(
          title: selectedItem.label,
          subtitle: 'Shell surface reserved for later modules.',
          child: Text(
            '${selectedItem.label} is a navigation placeholder only. Steel, Customer, and Supplier Management are the implemented business modules.',
          ),
        );
    }
  }
}

class _ShellIdentityCard extends StatelessWidget {
  const _ShellIdentityCard({required this.authState});

  final AuthState authState;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = authState.user;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: colorScheme.primaryContainer,
            child: Text(
              (user?.username ?? 'S').substring(0, 1).toUpperCase(),
              style: TextStyle(color: colorScheme.onPrimaryContainer),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? user?.username ?? 'Session user',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  authState.isAuthenticated
                      ? 'Protected shell access'
                      : 'Authentication required',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationTile extends StatelessWidget {
  const _NavigationTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _ShellNavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colorScheme.primaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(
                item.icon,
                color: selected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.selectedItem,
    required this.authState,
    required this.apiBaseUrl,
  });

  final _ShellNavigationItem selectedItem;
  final AuthState authState;
  final String apiBaseUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _StatusPill(label: 'View', value: selectedItem.label),
          _StatusPill(
            label: 'Session',
            value: authState.isAuthenticated ? 'Active' : 'Locked',
          ),
          _StatusPill(
            label: 'API',
            value: apiBaseUrl.isEmpty ? 'Unset' : 'Connected',
          ),
          const _StatusPill(label: 'Layout', value: 'Desktop responsive'),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

class _ShellNavigationItem {
  const _ShellNavigationItem(this.icon, this.label);

  final IconData icon;
  final String label;
}
