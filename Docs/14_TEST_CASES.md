# 14_TEST_CASES.md

# Legacy Parity Test Cases

Project: RK Steel Mill ERP

Purpose: define the behavior-focused test cases that should be used to validate parity between the legacy workbook and the target modern application.

This is reverse-engineering documentation only. It does not authorize implementation without approval.

---

## Evidence Sources

- Workbook: `MiniSoft Version 2.0.1 (1).xlsm`
- `guide.md`
- Screenshots folder
- Docs `01` through `13`
- Observed workbook totals, formulas, procedures, and print templates

---

## Test Strategy Summary

The highest-value tests are parity tests, because the workbook already defines the expected legacy behavior.

Focus areas:

- startup and login flow,
- master data maintenance,
- transaction create/update/delete flows,
- stock recalculation,
- ledger/item report generation,
- print/template fidelity,
- migration import and reconciliation,
- security and permission boundaries.

---

## Test Case Format

Each test case below includes:

- ID
- Objective
- Preconditions
- Steps
- Expected result
- Legacy evidence source

---

## Authentication And Shell Tests

### TC-001 Startup opens login form

- Objective: verify the app starts by presenting the login gate.
- Preconditions: workbook or target app is launched from a clean state.
- Steps: open the application.
- Expected result: login screen appears and the main shell remains hidden until successful authentication.
- Legacy evidence source: `ThisWorkbook.Workbook_Open`, `FRMLOGIN.UserForm_Initialize`.

### TC-002 Valid credentials open the main shell

- Objective: verify successful authentication reaches the main menu shell.
- Preconditions: valid credentials are available.
- Steps: enter a valid username/password and submit.
- Expected result: `FRMDISPLAY` or its modern equivalent opens.
- Legacy evidence source: `FRMLOGIN.CommandButton2_Click`.

### TC-003 Invalid credentials do not open the shell

- Objective: verify failed login blocks access.
- Preconditions: login form is open.
- Steps: enter invalid credentials.
- Expected result: shell does not open; failure state is shown.
- Legacy evidence source: `FRMLOGIN` hardcoded login gate.

### TC-004 Exit/cancel closes the login screen without exposing Excel

- Objective: verify the app can be exited from login without exposing the workbook host.
- Preconditions: login screen is open.
- Steps: click the cancel/exit action.
- Expected result: login closes and Excel stays hidden or closes according to policy.
- Legacy evidence source: `FRMLOGIN.CommandButton1_Click`.

---

## Master Data Tests

### TC-010 Create a steel/item master row

- Objective: verify item master add flow.
- Preconditions: steel master screen is open.
- Steps: enter a new steel/item name and save.
- Expected result: item appears in the master list and can be reused in transaction screens.
- Legacy evidence source: `FRMSTEELMANAGMENT.CMDADD_Click`.

### TC-011 Update an existing steel/item row

- Objective: verify item edits persist.
- Preconditions: an existing item row is selected.
- Steps: edit the row and update it.
- Expected result: the list reflects the changed value.
- Legacy evidence source: `FRMSTEELMANAGMENT.CMDUPDATE_Click`.

### TC-012 Export steel master data

- Objective: verify the workbook export behavior for master data.
- Preconditions: steel master contains rows.
- Steps: trigger export.
- Expected result: a new workbook/export file is created with the expected rows.
- Legacy evidence source: `FRMSTEELMANAGMENT.CMDEXPORTTOEXCEL_Click`.

### TC-013 Create or update an account ledger row

- Objective: verify account master maintenance.
- Preconditions: account ledger screen is open.
- Steps: add or update an account record.
- Expected result: account appears in the ledger list and is available to search forms.
- Legacy evidence source: `FRMLEDGER.CMDADD_Click`, `FRMLEDGER.CMDUPDATE_Click`.

### TC-014 Export account ledger data

- Objective: verify account master export.
- Preconditions: account ledger contains rows.
- Steps: trigger export.
- Expected result: a workbook export is created.
- Legacy evidence source: `FRMLEDGER.CMDEXPORTTOEXCEL_Click`.

---

## Transaction Tests

### TC-020 Create a purchase movement

- Objective: verify purchase entry creates a movement row.
- Preconditions: transaction voucher screen is open.
- Steps: enter purchase party, item, type, weight, date, and vehicle; save.
- Expected result: a row is added to `SALE PURCHASE` and stock recalculates.
- Legacy evidence source: `FRMVOUCHER.CMDADD_Click`, `frmsalepurchase.SHOWSTOCK`.

### TC-021 Create a sale movement

- Objective: verify sale entry creates a movement row.
- Preconditions: transaction voucher screen is open.
- Steps: enter sale details and save.
- Expected result: a row is added and stock decreases accordingly.
- Legacy evidence source: `FRMVOUCHER.CMDADD_Click`.

### TC-022 Create a binding wire purchase movement

- Objective: verify special movement types are preserved.
- Preconditions: voucher screen is open.
- Steps: select `B.W PURCHASE` and save.
- Expected result: row is recorded and stock summary uses the binding-wire column.
- Legacy evidence source: `frmsalepurchase` option buttons and stock formulas.

### TC-023 Create a binding wire sale movement

- Objective: verify binding wire sale movement handling.
- Preconditions: voucher screen is open.
- Steps: select `B.W SALE` and save.
- Expected result: row is recorded and stock summary reduces the correct column.
- Legacy evidence source: `frmsalepurchase` option buttons and stock formulas.

### TC-024 Create a white wire purchase movement

- Objective: verify white wire purchase handling.
- Preconditions: voucher screen is open.
- Steps: select `WT.W PURCHASE` and save.
- Expected result: row is recorded and stock summary uses the white-wire purchase column.
- Legacy evidence source: `frmsalepurchase` option buttons and stock formulas.

### TC-025 Create a white wire sale movement

- Objective: verify white wire sale handling.
- Preconditions: voucher screen is open.
- Steps: select `Wt.W SALE` or the workbook equivalent and save.
- Expected result: row is recorded and stock summary reduces the white-wire sale column.
- Legacy evidence source: stock formula rules in `guide.md`.

### TC-026 Create a reconciliation in movement

- Objective: verify `RECON - IN` is handled as stock-in.
- Preconditions: voucher screen is open.
- Steps: enter reconciliation-in details and save.
- Expected result: row is added and stock increases.
- Legacy evidence source: `SALE PURCHASE` transaction types and stock formulas.

### TC-027 Create a reconciliation out movement

- Objective: verify `RECON - OUT` is handled as stock-out.
- Preconditions: voucher screen is open.
- Steps: enter reconciliation-out details and save.
- Expected result: row is added and stock decreases.
- Legacy evidence source: `SALE PURCHASE` transaction types and stock formulas.

### TC-028 Edit an existing transaction row

- Objective: verify transaction edit flow updates the derived views.
- Preconditions: a transaction row exists and is selectable.
- Steps: open the row, change fields, and save.
- Expected result: `SALE PURCHASE DISPLAY`, `STOCK`, and report summaries refresh.
- Legacy evidence source: `FRMVOUCHER`, `frmsalepurchase`, `SHOWSTOCK`, `SHOW_NUMBERS`.

### TC-029 Delete an existing transaction row

- Objective: verify transaction deletion updates all dependent outputs.
- Preconditions: a transaction row exists.
- Steps: delete the row.
- Expected result: row disappears and stock/report totals recalculate.
- Legacy evidence source: `FRMVOUCHER.CommandButton4_Click`.

---

## Stock And Summary Tests

### TC-030 Rebuild stock from all movement rows

- Objective: verify the stock summary is derived from the movement ledger.
- Preconditions: transaction data exists.
- Steps: trigger stock refresh.
- Expected result: stock totals match the workbook `STOCK` sheet logic.
- Legacy evidence source: `frmsalepurchase.SHOWSTOCK`.

### TC-031 Stock totals reconcile to the movement ledger

- Objective: verify the formula pattern produces the same totals as the workbook.
- Preconditions: imported data matches the legacy workbook.
- Steps: calculate totals by item from movements and compare to stock summary.
- Expected result: totals match exactly.
- Legacy evidence source: workbook reconciliation observed in `guide.md`.

### TC-032 Dashboard summary recalculates after transaction changes

- Objective: verify report totals update after create/update/delete.
- Preconditions: dashboard is visible.
- Steps: change a movement row and refresh.
- Expected result: summary totals change accordingly.
- Legacy evidence source: `frmsalepurchase.SHOW_NUMBERS`, `REPORT` formulas.

---

## Search And Report Tests

### TC-040 Search account ledger statement by date and party

- Objective: verify account statement search behavior.
- Preconditions: account ledger search screen is open.
- Steps: choose account and date range, then search.
- Expected result: matching rows populate the list-box view and statement sheet.
- Legacy evidence source: `FRMLDRSEARCH.CMDSEARCH_Click`, `SHOW_SALE_PURCHASE_DATA`.

### TC-041 Preview account ledger statement

- Objective: verify preview opens the statement sheet.
- Preconditions: search results exist.
- Steps: click preview.
- Expected result: account statement preview appears.
- Legacy evidence source: `FRMLDRSEARCH.CMDPREVIEW_Click`, `FRMLEDGERSTATEMENT.CMDPREVIEW_Click`.

### TC-042 Search item statement by date and item

- Objective: verify item statement search behavior.
- Preconditions: item search screen is open.
- Steps: choose item, filters, and search.
- Expected result: matching rows populate the list-box view and item statement sheet.
- Legacy evidence source: `FRMITEMSEARCH.CMDSEARCH_Click`, `SHOW_SALE_PURCHASE_DATA`.

### TC-043 Preview item statement

- Objective: verify item statement preview opens correctly.
- Preconditions: search results exist.
- Steps: click preview.
- Expected result: item statement preview appears.
- Legacy evidence source: `FRMITEMSEARCH.CMDPREVIEW_Click`, `FRMITEMSTATEMENT.CMDPREVIEW_Click`.

### TC-044 Generate sale/purchase statement report

- Objective: verify the transaction report output.
- Preconditions: date filters are set.
- Steps: run the report search and preview/print it.
- Expected result: filtered rows match the source `SALE PURCHASE` data.
- Legacy evidence source: `FRMSTATEMENTS.SEARCH`, `CMBPRINT_Click`.

### TC-045 Generate stock report

- Objective: verify the stock report preview is produced from the stock summary.
- Preconditions: stock summary exists.
- Steps: click stock report preview.
- Expected result: `STOCK PRINT` content matches `STOCK`.
- Legacy evidence source: `FRMSTATEMENTS.CMBPRINT1_Click`.

---

## Document And Print Tests

### TC-050 Print receiving slip

- Objective: verify receiving template output.
- Preconditions: receiving form is populated.
- Steps: click print.
- Expected result: receiving slip preview matches the sheet layout and fields.
- Legacy evidence source: `FRMRECEIVING.CMDPRINT_Click`, `RECEIVING`.

### TC-051 Print delivery challan

- Objective: verify challan template output.
- Preconditions: challan form has header and item rows.
- Steps: click print.
- Expected result: challan preview matches the workbook template and totals.
- Legacy evidence source: `FRMINVOICEFORM.CMDPRINT_Click`, `CHALLAN`, `E28` total formula.

### TC-052 Print purchase report

- Objective: verify purchase report template output.
- Preconditions: purchase report form has header and item rows.
- Steps: click print.
- Expected result: purchase report preview matches the workbook template and totals.
- Legacy evidence source: `FRMPURREPORT.CMDPRINT_Click`, `PUR REPORT`, `E28` total formula.

### TC-053 Print preview can be opened and returned from without data loss

- Objective: verify preview actions are non-destructive.
- Preconditions: a print form contains data.
- Steps: preview and close the print window.
- Expected result: form data remains intact or is restored according to legacy behavior.
- Legacy evidence source: repeated Excel `PrintPreview` patterns across forms.

---

## Migration And Reconciliation Tests

### TC-060 Import legacy workbook data without row loss

- Objective: verify migration captures all legacy rows.
- Preconditions: workbook extract is available.
- Steps: run import.
- Expected result: every movement row is imported with date, vehicle, party, item, type, and weight preserved.
- Legacy evidence source: migration rules in `08_MIGRATION.md` and workbook snapshot.

### TC-061 Import stock snapshot and reconcile totals

- Objective: verify migrated stock matches the workbook snapshot.
- Preconditions: movement import is complete.
- Steps: calculate stock balances and compare.
- Expected result: stock matches workbook totals for each item.
- Legacy evidence source: `STOCK` sheet and `guide.md` reconciliation.

### TC-062 Preserve unmatched party names during migration

- Objective: verify unknown or unmapped accounts are not lost.
- Preconditions: transaction names do not exist in `ACC LEDGER`.
- Steps: import data with unmatched parties.
- Expected result: the original legacy party name is preserved in the modern model.
- Legacy evidence source: `ACC LEDGER` vs `SALE PURCHASE` mismatch noted in `11_DATABASE_MAPPING.md`.

### TC-063 Preserve legacy transaction serial numbers

- Objective: verify sequential numbers remain traceable after migration.
- Preconditions: transactions are imported.
- Steps: inspect imported rows.
- Expected result: legacy serial number is stored and searchable.
- Legacy evidence source: `SALE PURCHASE.SrNO` mapping.

---

## Security And Permission Tests

### TC-070 Unauthorized user cannot edit masters

- Objective: verify role-based restrictions.
- Preconditions: a read-only or limited user is signed in.
- Steps: try to edit master data.
- Expected result: access is denied.
- Legacy evidence source: security gap noted in the workbook and modern requirement docs.

### TC-071 Unauthorized user cannot delete transactions

- Objective: verify delete permissions are enforced.
- Preconditions: a non-admin user is signed in.
- Steps: try to delete a transaction.
- Expected result: action is blocked and audited.
- Legacy evidence source: transaction edit/delete workflows in `FRMVOUCHER`.

### TC-072 Sensitive actions are logged

- Objective: verify audit logging for critical actions.
- Preconditions: audit logging is enabled.
- Steps: perform create/update/delete/print/export actions.
- Expected result: each action leaves an audit record.
- Legacy evidence source: modernization security requirements in `01` through `09`.

---

## Performance And Reliability Tests

### TC-080 Filter large transaction sets quickly

- Objective: verify list/report filters stay responsive.
- Preconditions: large transaction volume exists.
- Steps: run date and party filters.
- Expected result: response time is acceptable and does not freeze the UI.
- Legacy evidence source: workbook uses AutoFilter and copy/paste over large sheets.

### TC-081 Report generation remains deterministic

- Objective: verify the same inputs always produce the same report output.
- Preconditions: a fixed dataset is available.
- Steps: generate the same report twice.
- Expected result: both outputs match.
- Legacy evidence source: workbook sheet-based report behavior.

### TC-082 Repeated refresh does not duplicate rows

- Objective: verify refresh logic is idempotent.
- Preconditions: a screen is open with populated outputs.
- Steps: click refresh multiple times.
- Expected result: outputs stay consistent and do not duplicate or accumulate stale rows.
- Legacy evidence source: `SHOW_SALE_PURCHASE_DATA`, `SHOWSTOCK`, `SHOW_NUMBERS`.

---

## Notes On Missing Test Coverage

- Screenshot-only modules such as cash book, credit book, and some invoice/account screens need dedicated test cases once their business rules are confirmed.
- The legacy workbook does not fully define permissions, so security tests for roles are target-system tests rather than workbook-parity tests.
- Print fidelity should be validated with side-by-side output samples after the target PDF engine exists.

End of Test Cases documentation.

