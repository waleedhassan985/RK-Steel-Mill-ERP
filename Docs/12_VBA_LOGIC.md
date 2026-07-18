# 12_VBA_LOGIC.md

# VBA Logic Reverse Engineering

Project: RK Steel Mill ERP

Purpose: document the observable VBA control flow, module responsibilities, worksheet interactions, and workbook-generated business logic extracted from the legacy MiniSoft workbook.

This is documentation only. It does not define a new implementation and does not authorize code generation without approval.

---

## Evidence Sources

- Workbook: `MiniSoft Version 2.0.1 (1).xlsm`
- `guide.md`
- Screenshots folder
- Existing docs `01` through `11`
- Macro inventory in `guide.md`: 36 VBA components, 14 UserForms, 173 detected procedures

---

## Macro Architecture Summary

The workbook is a VBA-driven desktop ERP shell built on Excel worksheets and UserForms.

Core characteristics:

- Startup hides Excel and opens a login form.
- Main navigation happens through `FRMDISPLAY`.
- Transaction entry is centered on `frmsalepurchase` and `FRMVOUCHER`.
- Master data maintenance is handled by `FRMSTEELMANAGMENT` and `FRMLEDGER`.
- Reporting and filtering are handled by `FRMSTATEMENTS`, `FRMLDRSEARCH`, `FRMITEMSEARCH`, `FRMLEDGERSTATEMENT`, and `FRMITEMSTATEMENT`.
- Print forms are worksheet templates for `RECEIVING`, `CHALLAN`, and `PUR REPORT`.
- The main stock view is generated from `SALE PURCHASE` using VBA formulas and AutoFilter copy/paste flows.

---

## Startup And Shell Flow

### `ThisWorkbook.Workbook_Open`

Observed behavior:

- Hides Excel.
- Shows `FRMLOGIN`.

Meaning:

- The workbook is intended to behave like a standalone app rather than a normal spreadsheet.
- Excel itself is treated as the host runtime, not the user-facing UI.

### `FRMLOGIN`

Observed procedures:

- `UserForm_Initialize`: hides Excel.
- `CommandButton2_Click`: shows `FRMDISPLAY`.

Observed security behavior from the guide:

- Login uses hardcoded credentials `USER` / `user` with password `1234`.
- The failed-login counter is buggy and not reliably implemented.

Inference:

- Authentication is only a gate to the shell and is not a real identity system.
- Any modern implementation must replace this with persisted users, passwords, and roles.

### `FRMDISPLAY`

Observed responsibilities:

- Acts as the main menu shell.
- Opens all major module forms.
- Can reveal Excel again from a label double-click.
- Saves and hides Excel when the form closes.

Observed command routing:

- `CMDACCOUNTS_Click` opens `FRMLEDGER`.
- `CMDITEMLDR_Click` opens `FRMITEMSEARCH`.
- `CMDLDRSTATEMENT_Click` opens `FRMLDRSEARCH`.
- `CMDPURREPORT_Click` opens `FRMPURREPORT`.
- `CMDREPORTS_Click` opens `FRMSTATEMENTS`.
- `CommandButton1_Click` opens `FRMINVOICEFORM`.
- `CMDRECEIVING_Click` opens `FRMRECEIVING`.
- `CMDSALEPURCHASE_Click` opens `frmsalepurchase`.
- `CMDSIZE_Click` opens `FRMSTEELMANAGMENT`.

Inference:

- `FRMDISPLAY` is the functional equivalent of the app shell/sidebar.
- Most workbook workflows are just navigation from this screen into a specific form.

---

## Master Data Logic

### `FRMSTEELMANAGMENT`

Observed procedures:

- `UserForm_Activte` and `UserForm_Initialize`: load current steel master rows.
- `SHOWDATA`: reads `STEEL MANAGMENT`.
- `CMDADD_Click`: clears the target range then adds a row.
- `CMDUPDATE_Click`: clears then updates a row.
- `CMDEXPORTTOEXCEL_Click`: opens a workbook and exports data.
- `ListBox1_DblClick`: reloads display data.

Workbook dependency:

- Sheet: `STEEL MANAGMENT`

Inference:

- The steel master is a very small static list.
- Add and update appear to rewrite the sheet rather than perform normalized table editing.
- The export action suggests the workbook can generate a standalone master-data copy.

### `FRMLEDGER`

Observed procedures:

- `UserForm_Initialize`, `UserForm_Activte`, `ListBox1_DblClick`: load account rows.
- `SHOWDATA`: reads `ACC LEDGER`.
- `CMDADD_Click` and `CMDUPDATE_Click`: clear/write master rows.
- `CMDEXPORTTOEXCEL_Click`: exports `ACC LEDGER`.

Workbook dependency:

- Sheet: `ACC LEDGER`

Inference:

- The ledger master is the only visible account master source in the workbook.
- The sheet stores a compact list of account titles and addresses, but screenshots show broader account categories that are not represented explicitly in the sheet.

---

## Transaction And Stock Logic

### `frmsalepurchase`

Observed role:

- Main transaction dashboard.
- Filters transactions.
- Rebuilds stock.
- Summarizes totals.
- Opens voucher entry.
- Opens print/export preview.

Observed key procedures:

- `UserForm_Initialize`: calls `SHOWSTOCK`, `SHOW_NUMBERS`, `SHOW_SALE_PURCHASE_DATA`.
- `SHOW_SALE_PURCHASE_DATA`: filters `SALE PURCHASE` into `SALE PURCHASE DISPLAY`.
- `SHOWSTOCK`: rebuilds `STOCK` and `STOCK DISPLAY` from `SALE PURCHASE` and `STEEL MANAGMENT`.
- `SHOW_NUMBERS`: recalculates `REPORT`.
- `CMDREFRESH_Click`: reruns all three refresh functions.
- `CMDVOUCHER_Click`: opens `FRMVOUCHER`.
- `ListBox2_DblClick`: refreshes and opens voucher editing.
- `CMDEXPORT_Click`: prints or exports via `DATA` and `SALE PURCHASE DISPLAY`.

Observed filters and event wiring:

- `OPTALLTRANSACTION_Click`
- `OPTPURCHASE_Click`
- `OPTSALES_Click`
- `Optbwpurchase_Click`
- `Optbwsale_Click`
- `optRin_Click`
- `OptRout_Click`
- `optwtpr_Click`
- `optwtsl_Click`
- `DTPicker1_Change`
- `DTPicker2_Change`

Inference:

- `SALE PURCHASE` is the authoritative movement ledger.
- `SALE PURCHASE DISPLAY` is a transient filtered view.
- `REPORT` is a summary sheet driven by formulas and recalculation.
- The form uses workbook sheets as both storage and query result cache.

### `FRMVOUCHER`

Observed role:

- Create, update, delete transaction rows in `SALE PURCHASE`.
- Refresh dependent views after every change.

Observed procedures:

- `UserForm_Initialize`: loads steel/account lists.
- `ADD_STEEL_LIST`: loads options from `ACC LEDGER` and `STEEL MANAGMENT`.
- `SHOW_SALE_PURCHASE_DATA`: refreshes `SALE PURCHASE DISPLAY`.
- `SHOWSTOCK`: rebuilds stock after transaction changes.
- `SHOW_NUMBERS`: recalculates `REPORT`.
- `CMDADD_Click`, `CommandButton3_Click`: write new rows.
- `CommandButton4_Click`: delete rows.

Inference:

- The transaction edit workflow is destructive to the spreadsheet data model, but it always tries to refresh the derived sheets afterward.
- The form likely serves both entry and edit, not just pure creation.

### Stock Calculation Logic

The guide states that `SHOWSTOCK` rebuilds `STOCK` from `SALE PURCHASE` and `STEEL MANAGMENT` using `SUMIFS` formulas, then calculates and pastes values back.

Observed stock formula logic:

- Purchase columns sum rows where type is `PURCHASE`, `B.W PURCHASE`, `WT.W PURCHASE`, or `RECON - IN`.
- Sale/outflow columns sum rows where type is `SALE`, `B.W SALE`, `Wt.W SALE`, or `RECON - OUT`.
- `TOTAL STOCK` is computed as inflows minus outflows.

Important legacy rule:

- Stock is derived, not manually maintained.
- The workbook treats positive weights plus transaction type as the direction signal.

### Dashboard/Report Summary Logic

The `REPORT` sheet uses `SUMIFS` formulas to generate summary counts and weight totals.

Inference:

- The dashboard is formula-driven, but the formulas are regenerated by VBA.
- The workbook relies on the exact `SALE PURCHASE` values for summary cards and totals.

---

## Reporting And Print Logic

### `FRMSTATEMENTS`

Observed role:

- Search and print sale/purchase statements.
- Search and print stock reports.

Observed procedures:

- `UserForm_Initialize`: loads stock summary data.
- `SEARCH`: filters `SALE PURCHASE` into `SALE PURCHASE DISPLAY`.
- `CMBPRINT_Click`: previews the sale/purchase statement.
- `CMBPRINT1_Click`: previews the stock report using `STOCK PRINT`.

Inference:

- This is the report center for movement and stock summaries.
- It depends on prefiltered workbook sheets instead of an isolated report engine.

### `FRMLDRSEARCH`

Observed role:

- Filter movement rows by account, date range, and transaction type.
- Prepare `ACC STATEMENT` and `LIST BOX VIEW 1`.

Observed procedures:

- `ACCOUNT_LIST`
- `SHOW_SALE_PURCHASE_DATA`
- `SHOW_NUMBERS`
- `CMDSEARCH_Click`
- `CMDPREVIEW_Click`

Inference:

- Ledger statement generation is a workbook-side query against the movement table.
- `LIST BOX VIEW 1` is a staging sheet for visible rows in the form.

### `FRMITEMSEARCH`

Observed role:

- Filter movement rows by item, date range, and transaction type.
- Prepare `ITEM STATEMENT` and `LIST BOX VIEW 2`.

Observed procedures:

- `SHOW_ITEM_LIST`
- `SHOW_SALE_PURCHASE_DATA`
- `SHOW_NUMBERS`
- `CMDSEARCH_Click`
- `CMDPREVIEW_Click`

Inference:

- Item statement generation is functionally the same as account statement generation, but keyed by steel/item rather than party/account.

### `FRMLEDGERSTATEMENT` and `FRMITEMSTATEMENT`

Observed role:

- Preview the generated statement sheets.
- Print via Excel preview.

Inference:

- These forms are not data entry screens.
- They are preview wrappers for sheets already populated by search forms.

### Document Templates

Observed print templates and key logic:

- `FRMRECEIVING` writes to `RECEIVING` and prints the receiving slip.
- `FRMINVOICEFORM` writes to `CHALLAN` and prints the delivery challan.
- `FRMPURREPORT` writes to `PUR REPORT` and prints the purchase report.

Important template rule:

- The templates calculate totals in-sheet, such as `E28 = SUM(E19:E26)` for challan and purchase report.

---

## Worksheet And UI Coupling

The workbook uses sheets as both persistent data and temporary output buffers.

High-coupling flows:

- `SALE PURCHASE` -> `SALE PURCHASE DISPLAY`
- `SALE PURCHASE` -> `STOCK` / `STOCK DISPLAY`
- `SALE PURCHASE` -> `REPORT`
- `SALE PURCHASE` -> `ACC STATEMENT`
- `SALE PURCHASE` -> `ITEM STATEMENT`
- `STEEL MANAGMENT` -> item selection lists
- `ACC LEDGER` -> account selection lists
- `RECEIVING`, `CHALLAN`, `PUR REPORT` -> print preview and document output

Inference:

- The VBA layer acts as a controller and query engine, but it does so by copying and recalculating worksheet cells.
- This is why the target system should move these responsibilities into backend services and report endpoints.

---

## Workbook-Specific Behaviors That Matter For Migration

1. Startup hides Excel and presents an application shell.
2. Login is a simple hardcoded gate, not a real identity system.
3. Movement edits require immediate refresh of stock and report sheets.
4. Stock is derived from movement type and weight.
5. Reporting is sheet-driven and print-preview driven.
6. Print documents are workbook templates with fixed cells and limited line-item capacity.
7. Master-data export is implemented by copying sheets into a new workbook.
8. The workbook relies heavily on manual refresh semantics, so the target app needs explicit save/update/recalculate workflows.

---

## Risks In The VBA Logic

- Business rules are embedded in form event handlers, which makes behavior hard to trace.
- The workbook depends on Excel calculation and print preview behavior.
- Some forms are screenshot-evidenced but not fully corroborated by visible workbook structures.
- Authentication is not secure.
- Several workflows mutate sheets directly, which increases the chance of hidden state bugs.

---

## Migration Implication

The VBA logic should be treated as the source behavior map, not as an architectural target.

In the modern system:

- forms become Flutter screens,
- worksheet staging becomes server-side queries and report projections,
- `SHOWSTOCK` becomes a backend stock recalculation service,
- workbook print templates become document/PDF templates,
- and hardcoded login becomes real authentication and permissions.

End of VBA Logic documentation.
