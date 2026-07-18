# 11_DATABASE_MAPPING.md

# Legacy Database Mapping

Project: RK Steel Mill ERP

Purpose: map the Excel workbook data model, report templates, and screenshot-evidenced entities into target PostgreSQL modules.

This document is reverse-engineering output only. It is not a final schema migration and does not authorize implementation without approval.

---

## Evidence Summary

Workbook inspected: `MiniSoft Version 2.0.1 (1).xlsm`

Confirmed workbook facts:

- 17 visible worksheets.
- 6,655 transaction rows in `SALE PURCHASE`.
- 8 steel/item rows in `STEEL MANAGMENT`.
- 23 account rows in `ACC LEDGER`.
- Transaction date range: 2023-11-15 to 2025-03-01.
- Total transaction weight: 10,345,263.9 KG.
- Distinct account/name values in transactions: 1,871.
- Distinct vehicle values in transactions: 583.
- Stock totals in `STOCK` reconcile to `SALE PURCHASE`.
- Persistent formula cells are limited; much of the workbook is VBA-generated and pasted as values.

---

## Worksheet Inventory And Entity Role

| Worksheet | Used Range | Role | Persistent Data? | Target Entity / View |
| --- | --- | --- | --- | --- |
| `Sheet1` | A1:A1 | Empty shell sheet with ActiveX button relationship | No | none |
| `STEEL MANAGMENT` | A1:C9 | Steel/item master | Yes | `steel_items`, `companies`, `units`, `steel_categories` |
| `SALE PURCHASE` | A1:G6656 | Authoritative movement ledger | Yes | `stock_transactions`, plus normalized sale/purchase/adjustment records if split |
| `SALE PURCHASE DISPLAY` | A1:G6658 | Filter/result staging | No | query result / report view |
| `DATA` | A1:J100002 | Print/export staging for transaction report | No | transaction report export template |
| `STOCK` | A1:K9 | Derived stock summary | Derived snapshot | `stock_balance_view` or materialized summary |
| `STOCK PRINT` | A1:K11 | Print staging for stock report | No | stock report template |
| `STOCK DISPLAY` | A1:K9 | Filter/result staging for stock | No | query result / report view |
| `REPORT` | A1:H16 | Dashboard/summary formula sheet | Derived | `dashboard_summary_view` |
| `RECEIVING` | A1:K25 | Fixed receiving print template | Template/current values | `goods_receipts`, `goods_receipt_items` |
| `CHALLAN` | A1:I31 | Fixed delivery challan print template | Template/current values | `delivery_challans`, `delivery_challan_items` |
| `PUR REPORT` | A1:R31 | Fixed purchase report print template | Template/current values | `purchase_reports` or `purchases`/`purchase_items` |
| `ACC LEDGER` | A1:D24 | Account ledger master | Yes | `account_ledgers`, `customers`, `suppliers` |
| `ACC STATEMENT` | A1:F300 | Account ledger statement output | No | `ledger_statement_view` |
| `LIST BOX VIEW 1` | A1:F292 | Account statement listbox staging | No | query result |
| `ITEM STATEMENT` | A1:F2114 | Item statement output | No | `item_statement_view` |
| `LIST BOX VIEW 2` | A1:F2104 | Item statement listbox staging | No | query result |

---

## Core Legacy Tables

### `STEEL MANAGMENT`

Legacy purpose: product/steel-size master.

| Legacy Column | Meaning | Target Field |
| --- | --- | --- |
| `SR.NO` | Legacy serial number | `steel_items.legacy_sr_no` |
| `Name` | Company/name, currently `R.K Steel` for all rows | `companies.name` or `steel_items.legacy_company_name` during import |
| `STEEL` | Steel size/item name | `steel_items.name` |

Target rules:

- Preserve legacy item names exactly for migration parity.
- Normalize company and item separately.
- Default unit appears to be KG but must be confirmed.
- Current items: `1/4"df, 6mm`, `3/8"cc, 10mm`, `1/2"cc, 12mm`, `5/8"cc, 16mm`, `3/4"cc, 20mm`, `1"cc, 25mm`, `Binding Wire`, `White Wire`.

### `SALE PURCHASE`

Legacy purpose: authoritative stock movement ledger.

| Legacy Column | Meaning | Target Field |
| --- | --- | --- |
| `SrNO` | Sequential transaction number | `stock_transactions.legacy_sr_no` |
| `DATE` | Movement date | `stock_transactions.transaction_date` |
| `VEHICLE` | Vehicle/reference number | `stock_transactions.vehicle_no` |
| `NAME` | Party/account/free text | `stock_transactions.legacy_party_name`, later mapped to `account_ledger_id` |
| `SIZE` | Steel item | `stock_transactions.legacy_item_name`, later mapped to `steel_item_id` |
| `TRN TYPE` | Movement type | `stock_transactions.transaction_type` |
| `WEIGHT` | Quantity/weight in KG | `stock_transactions.weight_kg` |

Observed transaction types:

| Transaction Type | Row Count | Stock Direction |
| --- | ---: | --- |
| `PURCHASE` | 1,235 | In |
| `SALE` | 3,852 | Out |
| `B.W PURCHASE` | 133 | In |
| `B.W SALE` | 1,391 | Out |
| `RECON - IN` | 21 | In |
| `RECON - OUT` | 22 | Out |
| `WT.W PURCHASE` | 1 | In |
| `Wt.W SALE` / `WT.W SALE` | 0 rows in current data, but formulas reference it | Out |

Target movement enum candidates:

- `purchase`
- `sale`
- `binding_wire_purchase`
- `binding_wire_sale`
- `white_wire_purchase`
- `white_wire_sale`
- `recon_in`
- `recon_out`

### `ACC LEDGER`

Legacy purpose: account/customer/supplier master.

| Legacy Column | Meaning | Target Field |
| --- | --- | --- |
| `ACC NO#` | Legacy account code | `account_ledgers.legacy_account_no` |
| `DATE` | Account creation/date | `account_ledgers.legacy_date` or `created_at` during import |
| `ACCOUNT TITLE` | Account name/title | `account_ledgers.name` |
| `ADDRESS` | Address | `account_ledgers.address` |

Important:

- Workbook only contains 23 account master rows.
- `SALE PURCHASE.NAME` contains 1,871 distinct names, so many transaction parties are not present in `ACC LEDGER`.
- Target migration must preserve `legacy_party_name` even when no ledger match exists.

---

## Stock Summary Mapping

Legacy sheet: `STOCK`

| Legacy Column | Formula Meaning | Target View Field |
| --- | --- | --- |
| `Name` | Legacy company/name | `company_name` |
| `STEEL` | Steel item | `steel_item_name` |
| `PURCHASE` | Sum weight where type is `PURCHASE` | `purchase_weight` |
| `SALE` | Sum weight where type is `SALE` | `sale_weight` |
| `B.W PURCHASE` | Sum weight where type is `B.W PURCHASE` | `binding_wire_purchase_weight` |
| `B.W SALE` | Sum weight where type is `B.W SALE` | `binding_wire_sale_weight` |
| `WT.W PURCHASE` | Sum weight where type is `WT.W PURCHASE` | `white_wire_purchase_weight` |
| `Wt.W SALE` | Sum weight where type is `Wt.W SALE` or approved equivalent | `white_wire_sale_weight` |
| `RECON - IN` | Sum weight where type is `RECON - IN` | `recon_in_weight` |
| `RECON - OUT` | Sum weight where type is `RECON - OUT` | `recon_out_weight` |
| `TOTAL STOCK` | `(purchase + bw_purchase + wtw_purchase + recon_in) - (sale + bw_sale + wtw_sale + recon_out)` | `closing_weight` |

Reconciliation from workbook:

| Item | Workbook `TOTAL STOCK` | Recalculated From `SALE PURCHASE` |
| --- | ---: | ---: |
| `1/4"df, 6mm` | 740 | 740 |
| `3/8"cc, 10mm` | 4,750 | 4,750 |
| `1/2"cc, 12mm` | 4,275 | 4,275 |
| `5/8"cc, 16mm` | 2,730 | 2,730 |
| `3/4"cc, 20mm` | 715 | 715 |
| `1"cc, 25mm` | 0 | 0 |
| `Binding Wire` | 10,655.5 | 10,655.5 |
| `White Wire` | 1,270 | 1,270 |

---

## Report And Template Mapping

| Report / Output | Legacy Worksheet | Source Data | Target Report/View |
| --- | --- | --- | --- |
| Sale/Purchase Statement | `SALE PURCHASE DISPLAY`, `DATA` | `SALE PURCHASE` filtered by date/name/type | `transaction_statement_view` |
| Daily Stock Report / Stock Book | `STOCK`, `STOCK PRINT`, `STOCK DISPLAY` | Derived from `SALE PURCHASE` and `STEEL MANAGMENT` | `stock_book_view`, `stock_balance_view` |
| Dashboard Summary | `REPORT` | `SUMIFS` over `SALE PURCHASE` | `dashboard_summary_view` |
| Receiving Slip | `RECEIVING` | Manual form fields | `goods_receipts`, `goods_receipt_items` |
| Delivery Challan | `CHALLAN` | Manual form fields, item lines from form list | `delivery_challans`, `delivery_challan_items` |
| Purchase Report | `PUR REPORT` | Manual form fields, item lines from form list | `purchase_reports` or `purchases`/`purchase_items` |
| Account Ledger Statement | `ACC STATEMENT`, `LIST BOX VIEW 1` | `SALE PURCHASE` filtered by account/date/type | `ledger_statement_view` |
| Item Ledger Statement | `ITEM STATEMENT`, `LIST BOX VIEW 2` | `SALE PURCHASE` filtered by item/date/type | `item_statement_view` |
| Cash Book | Screenshot-only | Not determined | `cash_book_view` after accounting rules are confirmed |
| Credit Book | Screenshot-only | Not determined | `credit_book_view` after accounting rules are confirmed |

---

## Fixed Print Template Field Mapping

### Receiving

Legacy worksheet: `RECEIVING`

Print area: `A1:K25`

| Field | Cell / Area | Target Field |
| --- | --- | --- |
| Delivery challan number | `D10` in guide mapping | `goods_receipts.challan_no` |
| Customer/account title | `D12` | `goods_receipts.account_ledger_id` and `legacy_account_title` |
| Site address | `D14` | `goods_receipts.site_address` |
| Date | `I6` | `goods_receipts.receipt_date` |
| Total steel | `D18` | `goods_receipts.total_steel_weight` |
| Binding wire | `D20` | `goods_receipts.binding_wire_weight` |
| Vehicle number/detail | `D21` | `goods_receipts.vehicle_no` |
| Driver name | `D22` | `goods_receipts.driver_name` |
| Description | `G22` | `goods_receipts.description` |
| Field clerk | `I24` | `goods_receipts.field_clerk` |

### Delivery Challan

Legacy worksheet: `CHALLAN`

Print area: `A1:G31`

| Field | Cell / Area | Target Field |
| --- | --- | --- |
| Challan number | `D10` | `delivery_challans.challan_no` |
| Phone | `G10` | `delivery_challans.phone` |
| Customer/account title | `D12` | `delivery_challans.account_ledger_id` and `legacy_account_title` |
| Site address | `D14` | `delivery_challans.site_address` |
| Date | `G6` | `delivery_challans.challan_date` |
| Time | `G7` | `delivery_challans.challan_time` |
| Line serial | rows `19:26`, column `A` | `delivery_challan_items.line_no` |
| Line item | rows `19:26`, column `C` | `delivery_challan_items.steel_item_id` and legacy item name |
| Line weight | rows `19:26`, column `E` | `delivery_challan_items.weight_kg` |
| Line description | rows `19:26`, column `G` | `delivery_challan_items.description` |
| Total weight | `E28 = SUM(E19:E26)` | Derived total |
| Other notes | `G28` | `delivery_challans.notes` |
| Vehicle/driver/free text | `A30`, `A31` | Vehicle/driver fields after confirmation |
| Manager/field clerk | `G30` | `delivery_challans.manager_or_field_clerk` |

### Purchase Report

Legacy worksheet: `PUR REPORT`

Print area: `A1:G31`

This template follows the same pattern as `CHALLAN`, but labels the document as purchase report and writes to `PUR REPORT`. Target schema should either reuse `purchases`/`purchase_items` or create a separate persisted `purchase_reports` document after approval.

---

## Proposed Target Database Modules

### Authentication

- `users`
- `roles`
- `permissions`
- `user_roles`
- `role_permissions`
- `sessions`
- `audit_logs`

### Master Data

- `companies`
- `branches`
- `financial_years`
- `steel_categories`
- `steel_items`
- `units`
- `account_ledgers`
- `customers`
- `suppliers`
- `service_items`
- `expense_types`
- `warehouses`
- `payment_methods`

### Inventory

- `stock_transactions`
- `opening_stock`
- `stock_adjustments`
- `stock_batches` if required later
- `warehouse_locations`
- `stock_balance_view`
- `stock_book_view`

### Sales/Purchases

- `sales`
- `sale_items`
- `purchases`
- `purchase_items`
- `delivery_challans`
- `delivery_challan_items`
- `goods_receipts`
- `goods_receipt_items`
- `purchase_reports` if purchase report is separate from purchase invoice

### Finance

- `vouchers`
- `voucher_items`
- `payments`
- `receipts`
- `ledger_entries`
- `journal_entries`
- `cash_book_view`
- `credit_book_view`

### Reports

- `report_templates`
- `saved_filters`
- `report_cache`
- `export_logs`
- `print_logs`

### Migration

- `migration_logs`
- `migration_errors`
- `legacy_sale_purchase_rows`
- `legacy_steel_management_rows`
- `legacy_acc_ledger_rows`
- `legacy_stock_snapshot_rows`
- `legacy_document_template_snapshots`

---

## Migration Staging Mapping

| Staging Table | Source | Purpose |
| --- | --- | --- |
| `legacy_worksheet_inventory` | Workbook metadata | Preserve worksheet dimensions, print areas, formulas |
| `legacy_steel_management_rows` | `STEEL MANAGMENT` | Import exact steel/item rows before normalization |
| `legacy_sale_purchase_rows` | `SALE PURCHASE` | Preserve every movement row exactly |
| `legacy_acc_ledger_rows` | `ACC LEDGER` | Preserve account master records |
| `legacy_stock_snapshot_rows` | `STOCK` | Reconcile calculated stock after movement import |
| `legacy_report_snapshot_rows` | `REPORT`, `DATA`, statement sheets | Reconcile dashboard/report totals |
| `legacy_template_snapshots` | `RECEIVING`, `CHALLAN`, `PUR REPORT` | Preserve print template fields/layout references |

---

## Data Integrity Rules Inferred From Legacy

- `SALE PURCHASE` is the authoritative source for stock movement history.
- `STOCK`, `STOCK DISPLAY`, and `STOCK PRINT` are derived from movements.
- `SALE PURCHASE DISPLAY`, `LIST BOX VIEW 1`, and `LIST BOX VIEW 2` are temporary display/report results, not independent data stores.
- Opening stock currently appears as dated `PURCHASE` or `B.W PURCHASE` rows with party `opening stock`.
- Stock direction is determined by transaction type.
- All visible movement weights are positive; outflow is represented by transaction type, not negative quantity.
- Transaction serial number must be preserved for reconciliation.
- Party names and item names must be preserved even when they cannot be normalized.
- Reports must be generated from database records and should not write data.

---

## Screenshot-Only Database Entities To Confirm

The screenshots show the following modules that are not clearly backed by visible workbook sheets in the current analysis:

| Screenshot Entity | Likely Target Tables | Missing Confirmation |
| --- | --- | --- |
| Current/old/employee/selling DP accounts | `account_ledgers`, `account_categories`, opening balance tables | Category meanings, required fields, balances |
| Sales invoice | `sales`, `sale_items`, service/expense lines, ledger entries | Exact invoice schema, rate/amount/tax/service posting |
| Purchase invoice | `purchases`, `purchase_items`, ledger entries | Exact fields and print layout |
| Services / invoice expense titles | `service_items`, `expense_types` | Whether these affect invoices, ledgers, or only labels |
| Receipt voucher | `receipts`, `ledger_entries` | Source field meaning, amount rules, print/report behavior |
| Payment voucher | `payments`, `ledger_entries` | Same as receipt |
| Journal voucher | `vouchers`, `voucher_items`, `ledger_entries` | Balanced posting rules, account lists, numbering |
| Cash book | `cash_book_view` | Source ledger accounts and debit/credit rules |
| Credit book | `credit_book_view` | Meaning of credit book and source records |
| Other reports | report views | Report list, filters, columns, totals |

End of Database Mapping.
