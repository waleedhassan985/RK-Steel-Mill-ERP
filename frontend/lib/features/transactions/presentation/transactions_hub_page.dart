import 'package:flutter/material.dart';

import 'sales_management_page.dart';
import 'purchase_management_page.dart';
import 'receipt_management_page.dart';
import 'payment_management_page.dart';
import 'voucher_management_page.dart';

class TransactionsHubPage extends StatelessWidget {
  const TransactionsHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTransactionCard(
            context,
            title: 'Sales',
            subtitle: 'Create and manage sales invoices',
            onTap: () => _open(context, const SalesManagementPage()),
          ),
          const SizedBox(height: 12),
          _buildTransactionCard(
            context,
            title: 'Purchases',
            subtitle: 'Create and manage purchase invoices',
            onTap: () => _open(context, const PurchaseManagementPage()),
          ),
          const SizedBox(height: 12),
          _buildTransactionCard(
            context,
            title: 'Receipts',
            subtitle: 'Record customer payments',
            onTap: () => _open(context, const ReceiptManagementPage()),
          ),
          const SizedBox(height: 12),
          _buildTransactionCard(
            context,
            title: 'Payments',
            subtitle: 'Record supplier payments',
            onTap: () => _open(context, const PaymentManagementPage()),
          ),
          const SizedBox(height: 12),
          _buildTransactionCard(
            context,
            title: 'Vouchers',
            subtitle: 'Journal and accounting vouchers',
            onTap: () => _open(context, const VoucherManagementPage()),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _buildTransactionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward),
        onTap: onTap,
      ),
    );
  }
}
