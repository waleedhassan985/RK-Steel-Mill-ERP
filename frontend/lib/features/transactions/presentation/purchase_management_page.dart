import 'transaction_document_page.dart';

class PurchaseManagementPage extends TransactionDocumentPage {
  const PurchaseManagementPage({super.key})
    : super(
        endpoint: 'purchases',
        title: 'Purchases',
        partyKind: PartyKind.supplier,
        lineKind: LineKind.items,
        showVehicleFields: true,
      );
}
