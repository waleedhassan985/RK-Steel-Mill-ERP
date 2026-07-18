import 'transaction_document_page.dart';

class SalesManagementPage extends TransactionDocumentPage {
  const SalesManagementPage({super.key})
    : super(
        endpoint: 'sales',
        title: 'Sales',
        partyKind: PartyKind.customer,
        lineKind: LineKind.items,
        showVehicleFields: true,
      );
}
