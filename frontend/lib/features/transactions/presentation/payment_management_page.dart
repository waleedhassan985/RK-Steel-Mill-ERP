import 'transaction_document_page.dart';

class PaymentManagementPage extends TransactionDocumentPage {
  const PaymentManagementPage({super.key})
    : super(
        endpoint: 'payments',
        title: 'Payments',
        partyKind: PartyKind.ledger,
        lineKind: LineKind.amount,
      );
}
