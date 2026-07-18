import 'transaction_document_page.dart';

class VoucherManagementPage extends TransactionDocumentPage {
  const VoucherManagementPage({super.key})
    : super(
        endpoint: 'vouchers',
        title: 'Vouchers',
        partyKind: PartyKind.ledger,
        lineKind: LineKind.amount,
        voucherLines: true,
      );
}
