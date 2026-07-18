import 'transaction_document_page.dart';

class ReceiptManagementPage extends TransactionDocumentPage {
  const ReceiptManagementPage({super.key})
    : super(
        endpoint: 'receipts',
        title: 'Receipts',
        partyKind: PartyKind.ledger,
        lineKind: LineKind.amount,
      );
}
