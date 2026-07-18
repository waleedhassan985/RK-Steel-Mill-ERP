# 10_SCREEN_MAPPING.md

# Legacy Screen Mapping

Project: RK Steel Mill ERP

Purpose: map every observed legacy menu, screen, UserForm, worksheet template, and screenshot to the target Flutter modules and database/report sources.

This is reverse-engineering documentation only. It does not define new features and does not authorize implementation without approval.

---

## Evidence Sources

- Workbook: `MiniSoft Version 2.0.1 (1).xlsm`
- Screenshots folder: 22 JPEG screenshots captured on 2026-07-16
- `guide.md`
- Docs `01` through `09`
- Workbook XML: 17 visible worksheets, fixed print areas, drawings, media, printer settings
- Macro inventory from `guide.md`: 14 UserForms, 36 VBA components, 173 detected procedures

---

## Legacy Navigation Model

The screenshots show a dark desktop shell with a horizontal menu bar.

Top-level menu:

| Menu | Screenshot Evidence | Commands Seen | Confirmed VBA Form(s) | Status |
| --- | --- | --- | --- | --- |
| Invoices | Screenshots 15, 19 | Sale, Purchase, Stock Items, Services | Partially overlaps with `FRMSTEELMANAGMENT`, `FRMINVOICEFORM`, `FRMPURREPORT` | Partially confirmed |
| Transaction | Screenshots 08, 09, 17 | Receipt, Payments, Journal | Not found as separate extracted UserForms in `guide.md` | Screenshot-only |
| Reports | Screenshots 02, 03, 04, 07, 12, 18, 21, 22 | Ledger Statement, Item Statement, Cash Book, Credit Book, Stock Book, Other Reports | `FRMSTATEMENTS`, `FRMLDRSEARCH`, `FRMITEMSEARCH`, `FRMLEDGERSTATEMENT`, `FRMITEMSTATEMENT` | Partially confirmed |
| Accounts | Screenshots 13, 14 | Current Acc, Old Accounts, Employees Acc, Selling DP Acc | Overlaps with `FRMLEDGER` but categories are not present in workbook sheets | Partially confirmed |
| Report Slip | Screenshots 01, 10, 20 | Receiving, Delivery Challan, Purchase Report | `FRMRECEIVING`, `FRMINVOICEFORM`, `FRMPURREPORT` | Confirmed |

Important mismatch: the screenshots show broader accounting and invoice modules than the workbook analysis exposes as persistent worksheets/UserForms. These modules must be validated with the owner before implementation.

---

## Screenshot Mapping

| ID | Screenshot File | Legacy Screen / Menu | Visible Purpose | Confirmed Workbook/VBA Source | Main Fields / Controls | Target Module | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| S01 | `WhatsApp Image 2026-07-16 at 12.04.49.jpeg` | Delivery Challan Form | Create delivery challan and print | `FRMINVOICEFORM`, `CHALLAN` | Challan no, account title, site address, phone no, steel type, weight, description, vehicle, driver, any other, field clerk, add/delete/refresh/print | Delivery Challan | High |
| S02 | `WhatsApp Image 2026-07-16 at 12.04.50 (1).jpeg` | Account Ledger Search | Filter account ledger by date/account and preview | `FRMLDRSEARCH`, `ACC LEDGER`, `ACC STATEMENT`, `LIST BOX VIEW 1` | From date, upto date, account titles, account code, search, preview, cancel | Ledger Reports | High |
| S03 | `WhatsApp Image 2026-07-16 at 12.04.50.jpeg` | Item Account Ledger Search | Filter item ledger by item/date/type and preview | `FRMITEMSEARCH`, `ITEM STATEMENT`, `LIST BOX VIEW 2` | From date, upto date, search items, transaction type radio options, search, preview, cancel | Item Statement Report | High |
| S04 | `WhatsApp Image 2026-07-16 at 12.04.51 (1).jpeg` | Cash Book | Date-range cash ledger preview | No matching workbook UserForm confirmed | From date, upto date, preview, cancel | Cash Book Report | Medium |
| S05 | `WhatsApp Image 2026-07-16 at 12.04.51.jpeg` | Current Accounts Ledger Index | Maintain current account ledger records | Similar to `FRMLEDGER`, but extra balance fields are screenshot-only | Account title, address, phone/mobile fields unclear, opening/debit/credit balance, add/update/delete/search/grid | Account Ledger Master | Medium |
| S06 | `WhatsApp Image 2026-07-16 at 12.04.52 (1).jpeg` | Stock Ledger / Create Item | Maintain stock item master and opening stock | Similar to `FRMSTEELMANAGMENT`, but screenshot has opening stock not present in `STEEL MANAGMENT` sheet | Stock title, stock detail, opening stock, add/update/delete/search/grid | Steel/Item Master, Opening Stock | Medium |
| S07 | `WhatsApp Image 2026-07-16 at 12.04.52.jpeg` | Reports Dropdown | Shows report menu commands | `FRMDISPLAY` opens report/search forms | Ledger Statement, Item Statement, Cash Book, Credit Book, Stock Book, Other Reports | Navigation Shell | High |
| S08 | `WhatsApp Image 2026-07-16 at 12.04.53 (1).jpeg` | Receipt Voucher | Add/update/delete receipt entries and preview | No matching workbook UserForm confirmed | Account title, receipt description, source, amount, date filters, add/update/delete/save/search/preview/grid | Receipts | Medium |
| S09 | `WhatsApp Image 2026-07-16 at 12.04.53.jpeg` | Journal Voucher | Create credit/debit journal voucher | No matching workbook UserForm confirmed | Credit account title, receipt description, debit account title, payment description, source, credit amount, debit amount, add/update/delete/search/preview/grid | Vouchers / Journal | Medium |
| S10 | `WhatsApp Image 2026-07-16 at 12.04.54 (1).jpeg` | Report Slip Dropdown | Shows document slip commands | `FRMDISPLAY`, `FRMRECEIVING`, `FRMINVOICEFORM`, `FRMPURREPORT` | Receiving, Delivery Challan, Purchase Report | Navigation Shell | High |
| S11 | `WhatsApp Image 2026-07-16 at 12.04.54.jpeg` | Receipt/Payment Voucher | Blurred voucher workflow screen | No matching workbook UserForm confirmed | Looks similar to receipt voucher with account, description, source, amount, date filters, grid | Payments/Receipts | Low |
| S12 | `WhatsApp Image 2026-07-16 at 12.04.55 (1).jpeg` | Credit Book | Date-range credit ledger preview | No matching workbook UserForm confirmed | From date, upto date, preview, cancel | Credit Book Report | Medium |
| S13 | `WhatsApp Image 2026-07-16 at 12.04.55 (2).jpeg` | Accounts Dropdown | Shows account categories | `FRMDISPLAY` has account command, but categories are not in workbook sheet | Current Acc, Old Accounts, Employees Acc, Selling DP Acc | Navigation Shell, Account Masters | Medium |
| S14 | `WhatsApp Image 2026-07-16 at 12.04.55.jpeg` | Current Accounts Ledger Index | Account master list with balances | Similar to `FRMLEDGER`, but debit/credit balances are screenshot-only | Account title, address, opening balance, debit balance, credit balance, add/update/delete/search/grid | Account Ledger Master | Medium |
| S15 | `WhatsApp Image 2026-07-16 at 12.04.56 (1).jpeg` | Sales Invoice | Create sale invoice | No `sales invoice` worksheet confirmed; overlaps conceptually with sale movements and challan | Invoice no, credit sale account title, address, invoice title, invoice description, source, particulars, weight, rate, amount, toolbar buttons, grid | Sales Invoice | Medium |
| S16 | `WhatsApp Image 2026-07-16 at 12.04.56.jpeg` | Invoice Expense / Create Services | Maintain service/expense titles | No matching workbook sheet confirmed | Service title, add/update/delete/search/grid with loading, carriage, unloading, trade discount, rate difference, commission, cutting charges, other | Services / Expense Master | Medium |
| S17 | `WhatsApp Image 2026-07-16 at 12.04.57 (1).jpeg` | Transaction Dropdown | Shows accounting transaction commands | No matching workbook forms confirmed except generic voucher concepts | Receipt, Payments, Journal | Navigation Shell | Medium |
| S18 | `WhatsApp Image 2026-07-16 at 12.04.57.jpeg` | Reports Dropdown | Shows report menu commands | `FRMSTATEMENTS`, `FRMLDRSEARCH`, `FRMITEMSEARCH` plus screenshot-only reports | Ledger Statement, Item Statement, Cash Book, Credit Book, Stock Book, Other Reports | Navigation Shell | High |
| S19 | `WhatsApp Image 2026-07-16 at 12.04.58 (1).jpeg` | Invoices Dropdown | Shows invoice menu commands | Partial overlap only | Sale, Purchase, Stock Items, Services | Navigation Shell | Medium |
| S20 | `WhatsApp Image 2026-07-16 at 12.04.58.jpeg` | Steel Receiving | Fill receiving slip and print | `FRMRECEIVING`, `RECEIVING` | Delivery challan no, account title, site address, total steel, binding wire, driver name, vehicle detail, any description, field clerk, print | Receiving | High |
| S21 | `WhatsApp Image 2026-07-16 at 12.04.59 (1).jpeg` | Stock Book | Date-range stock report preview | `FRMSTATEMENTS`, `STOCK`, `STOCK PRINT` for stock print; date range is screenshot-only | From date, upto date, preview, cancel | Stock Report | Medium |
| S22 | `WhatsApp Image 2026-07-16 at 12.04.59.jpeg` | Reports Window | Tabbed statements/report grid | `FRMSTATEMENTS`, `SALE PURCHASE DISPLAY`, `STOCK PRINT`, `DATA` | Tabs: Sales & Purchase Statement, Daily Stock Report; grid columns A-G; print action | Report Center | High |

---

## UserForm Screen Inventory From Macro Mapping

| UserForm | Legacy Screen | Main Data Source(s) | Workflow Role | Screenshot Coverage |
| --- | --- | --- | --- | --- |
| `FRMLOGIN` | Login | Hardcoded credential only | Hide Excel and authenticate user | Not shown |
| `FRMDISPLAY` | Main menu shell | None directly | Opens all module forms | Screenshots 01-22 background/menu |
| `frmsalepurchase` | Sale/Purchase dashboard | `SALE PURCHASE`, `SALE PURCHASE DISPLAY`, `REPORT`, `STOCK` | Filters transactions, rebuilds stock, dashboard totals, opens voucher | Not directly shown |
| `FRMVOUCHER` | Movement voucher | `SALE PURCHASE`, `ACC LEDGER`, `STEEL MANAGMENT` | Add/update/delete movement rows | Not directly shown |
| `FRMSTEELMANAGMENT` | Steel/item master | `STEEL MANAGMENT` | Add/update/export steel item master | Similar to S06 |
| `FRMLEDGER` | Account ledger master | `ACC LEDGER` | Add/update/export account master | Similar to S05/S14 |
| `FRMSTATEMENTS` | Statement/report search | `SALE PURCHASE`, `SALE PURCHASE DISPLAY`, `STOCK`, `STOCK PRINT` | Search and print sale/purchase and stock reports | S22, S21 |
| `FRMRECEIVING` | Receiving slip | `RECEIVING` | Fill worksheet template and print preview | S20 |
| `FRMINVOICEFORM` | Delivery challan | `CHALLAN`, `STEEL MANAGMENT` | Fill challan template and print preview | S01 |
| `FRMPURREPORT` | Purchase report | `PUR REPORT`, `STEEL MANAGMENT` | Fill purchase report template and print preview | S10 menu only |
| `FRMLDRSEARCH` | Ledger search | `ACC LEDGER`, `SALE PURCHASE`, `SALE PURCHASE DISPLAY`, `ACC STATEMENT`, `LIST BOX VIEW 1` | Filter account transactions and prepare statement | S02 |
| `FRMLEDGERSTATEMENT` | Ledger statement preview | `ACC STATEMENT`, `LIST BOX VIEW 1` | Preview/print account statement | Not directly shown |
| `FRMITEMSEARCH` | Item search | `STEEL MANAGMENT`, `SALE PURCHASE`, `SALE PURCHASE DISPLAY`, `ITEM STATEMENT`, `LIST BOX VIEW 2` | Filter item transactions and prepare statement | S03 |
| `FRMITEMSTATEMENT` | Item statement preview | `ITEM STATEMENT`, `LIST BOX VIEW 2` | Preview/print item movement statement | Not directly shown |

---

## Target Screen Modules

| Target Flutter Module | Legacy Screen(s) | Required Tables / Views | Required Reports |
| --- | --- | --- | --- |
| Authentication | `FRMLOGIN` | `users`, `roles`, `permissions`, `sessions`, `audit_logs` | Login history |
| App Shell | `FRMDISPLAY`, all dropdown screenshots | User permissions, company settings | None |
| Steel/Item Master | `FRMSTEELMANAGMENT`, S06 | `steel_items`, `steel_categories`, `units`, `opening_stock` | Steel master, stock book |
| Account Ledger Master | `FRMLEDGER`, S05, S14 | `account_ledgers`, `customers`, `suppliers`, account category tables if confirmed | Ledger list, opening balance report |
| Sale/Purchase Movements | `frmsalepurchase`, `FRMVOUCHER` | `stock_transactions`, `sales`, `sale_items`, `purchases`, `purchase_items` or generic movement staging | Sale/purchase statement |
| Receiving | `FRMRECEIVING`, S20 | `goods_receipts`, `goods_receipt_items`, `stock_transactions` if posted | Receiving slip |
| Delivery Challan | `FRMINVOICEFORM`, S01 | `delivery_challans`, `delivery_challan_items` | Delivery challan print |
| Purchase Report | `FRMPURREPORT`, S10 | `purchase_reports` or purchase document tables | Purchase report print |
| Receipt/Payment/Journal | S08, S09, S11, S17 | `vouchers`, `voucher_items`, `payments`, `receipts`, `ledger_entries` | Cash book, credit book, journal register |
| Sales Invoice | S15 | `sales`, `sale_items`, service/expense lines if confirmed | Sales invoice |
| Service/Expense Master | S16 | `service_items`, `expense_types` if confirmed | Service/expense report |
| Report Center | `FRMSTATEMENTS`, S18, S21, S22 | Report views from transactions and ledgers | Sale/purchase statement, stock book, daily stock, ledger statement, item statement |

---

## Menu-To-Workflow Map

### Invoices

| Command | Observed Behavior | Confirmed Source | Target Workflow |
| --- | --- | --- | --- |
| Sale | Opens sales invoice form | Screenshot-only | Create sales invoice, lines, service/expense lines, stock/ledger posting |
| Purchase | Menu item visible only | Not confirmed | Create purchase invoice/report, lines, stock/ledger posting |
| Stock Items | Opens stock item master | Partial | Maintain steel items/opening stock |
| Services | Opens invoice expense/service title master | Screenshot-only | Maintain service/expense titles used on invoices |

### Transaction

| Command | Observed Behavior | Confirmed Source | Target Workflow |
| --- | --- | --- | --- |
| Receipt | Opens receipt voucher | Screenshot-only | Receive amount from account, ledger posting |
| Payments | Menu item visible and blurred voucher likely | Screenshot-only | Pay amount to account, ledger posting |
| Journal | Opens journal voucher | Screenshot-only | Balanced debit/credit journal voucher |

### Reports

| Command | Observed Behavior | Confirmed Source | Target Workflow |
| --- | --- | --- | --- |
| Ledger Statement | Account/date/type search and preview | Confirmed | Account ledger report |
| Item Statement | Item/date/type search and preview | Confirmed | Item movement report |
| Cash Book | Date range preview | Screenshot-only | Cash ledger report |
| Credit Book | Date range preview | Screenshot-only | Credit ledger report |
| Stock Book | Date range preview | Partial | Stock report/stock book |
| Other Reports | Menu item visible | Not determined | TODO |

### Accounts

| Command | Observed Behavior | Confirmed Source | Target Workflow |
| --- | --- | --- | --- |
| Current Acc | Opens current accounts ledger index | Partially confirmed | Account ledger master with balances |
| Old Accounts | Menu item visible | Screenshot-only | TODO |
| Employees Acc | Menu item visible | Screenshot-only | TODO |
| Selling DP Acc | Menu item visible | Screenshot-only | TODO |

### Report Slip

| Command | Observed Behavior | Confirmed Source | Target Workflow |
| --- | --- | --- | --- |
| Receiving | Opens steel receiving slip | Confirmed | Receiving document print |
| Delivery Challan | Opens delivery challan form | Confirmed | Delivery challan print |
| Purchase Report | Opens purchase report form | Confirmed | Purchase report print |

---

## Screen-To-Database Mapping Summary

| Screen | Primary Tables | Secondary Tables / Views |
| --- | --- | --- |
| Login | `users`, `sessions` | `roles`, `permissions`, `audit_logs` |
| Main menu | none | permissions, company settings |
| Steel/item master | `steel_items` | `steel_categories`, `units`, `opening_stock`, `stock_transactions` |
| Account ledger master | `account_ledgers` | `customers`, `suppliers`, `ledger_entries`, opening balances |
| Sale/purchase dashboard | `stock_transactions` | `sales`, `purchases`, `stock_balance_view`, `dashboard_summary_view` |
| Movement voucher | `stock_transactions` | `ledger_entries`, `audit_logs`, `number_sequences` |
| Receiving | `goods_receipts`, `goods_receipt_items` | `stock_transactions`, `account_ledgers` |
| Delivery challan | `delivery_challans`, `delivery_challan_items` | `steel_items`, `account_ledgers` |
| Purchase report | `purchase_reports` or `purchases` | `purchase_items`, `steel_items`, `account_ledgers` |
| Account ledger statement | `stock_transactions`, `ledger_entries` | `account_ledgers`, report views |
| Item statement | `stock_transactions` | `steel_items`, report views |
| Stock book | `stock_transactions` | `stock_balance_view`, `stock_print_view` |
| Receipt voucher | `receipts`, `ledger_entries` | `account_ledgers`, `payment_methods` |
| Payment voucher | `payments`, `ledger_entries` | `account_ledgers`, `payment_methods` |
| Journal voucher | `vouchers`, `voucher_items`, `ledger_entries` | `account_ledgers` |
| Sales invoice | `sales`, `sale_items` | `service_items`, `ledger_entries`, `stock_transactions` |
| Service/expense master | `service_items` or `expense_types` | invoice service lines |

---

## Items That Cannot Be Determined From Screenshots Alone

- Exact behavior of Sale and Purchase invoice modules.
- Whether screenshot modules belong to the same exact workbook version as `MiniSoft Version 2.0.1 (1).xlsm`.
- Exact source worksheets/tables for receipt, payment, journal, cash book, credit book, services, old accounts, employee accounts, and selling DP accounts.
- Exact field validation, numbering rules, posting rules, tax/rate/amount calculations, and balance formulas for screenshot-only accounting modules.
- Exact colors, fonts, spacing, and dimensions. Screenshots are camera photos and need design extraction/confirmation.

End of Screen Mapping.
