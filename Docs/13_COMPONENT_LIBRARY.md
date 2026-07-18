# 13_COMPONENT_LIBRARY.md

# Legacy Component Library And Target Reusable Components

Project: RK Steel Mill ERP

Purpose: document the reusable UI controls, worksheet templates, report assets, and inferred target component library needed to preserve the legacy Excel/VBA experience in Flutter and FastAPI.

This is reverse-engineering documentation only. It does not authorize implementation without approval.

---

## Evidence Sources

- Workbook: `MiniSoft Version 2.0.1 (1).xlsm`
- `guide.md`
- Screenshots folder
- Docs `01` through `12`
- Workbook drawings, media, print areas, and form event inventories

---

## Component Library Overview

The legacy application is not built from a modern shared component library, but it still has a strong repeated UI vocabulary.

That vocabulary falls into four groups:

1. Navigation shell components.
2. Transaction and master-data form controls.
3. Report/search/preview components.
4. Printable document templates.

Those repeated patterns are the strongest basis for a reusable component library in the target app.

---

## Legacy Shell Components

### Main Menu Shell

Observed in `FRMDISPLAY` and screenshots.

Common elements:

- Top-level menu buttons for Invoices, Transaction, Reports, Accounts, and Report Slip.
- Large title area.
- Logo/background image.
- Toolbar-style controls.
- Hidden Excel host beneath the form.

Reuse implication:

- The target app needs a persistent shell with routed screens, not a stack of modal forms.

### Login Gate

Observed in `FRMLOGIN`.

Common elements:

- Username field.
- Password field.
- Login button.
- Exit/cancel button.

Reuse implication:

- The login surface should be a single reusable auth page, not embedded inside business screens.

---

## Master-Data Components

### Steel/Item Master Form

Observed in `FRMSTEELMANAGMENT` and related screenshots.

Reusable controls:

- Item/steel name input.
- Serial number display.
- List box/grid of existing items.
- Add button.
- Update button.
- Delete or clear action.
- Export to workbook button.

Behavioral notes:

- Data is small and list-driven.
- List items are selected for edit by double-click.

### Account Ledger Master Form

Observed in `FRMLEDGER` and account screens in screenshots.

Reusable controls:

- Account title input.
- Address field.
- Account number display.
- List/grid of existing accounts.
- Add/update controls.
- Export button.

Behavioral notes:

- The workbook master is minimal, but screenshots show more account categories and balance information than the visible sheet.

### Service/Expense Master Screen

Observed only in screenshots.

Reusable controls:

- Title input.
- Search/list panel.
- Add/update/delete controls.
- Service/expense category labels.

Status:

- Screenshot-evidenced only.
- Needs business confirmation before implementation.

---

## Transaction Components

### Sale/Purchase Dashboard

Observed in `frmsalepurchase`.

Reusable controls:

- Date-from picker.
- Date-to picker.
- Transaction-type radio buttons or option buttons.
- List box / data grid for filtered rows.
- Summary labels for totals.
- Refresh button.
- Voucher button.
- Export/preview button.

Behavioral notes:

- The screen acts like both a dashboard and a query page.
- Filters trigger regeneration of filtered output sheets.

### Voucher Entry Form

Observed in `FRMVOUCHER`.

Reusable controls:

- Account selector dropdown.
- Item selector list.
- Transaction type selector.
- Weight/quantity field.
- Vehicle field.
- Add button.
- Update button.
- Delete button.
- Save button.
- Search / refresh controls.

Behavioral notes:

- The form edits rows in the central transaction sheet.
- It must refresh downstream summaries after any change.

### Challan Form

Observed in `FRMINVOICEFORM` and `CHALLAN`.

Reusable controls:

- Challan number.
- Date and time.
- Customer/account selector.
- Site address.
- Phone number.
- Steel item selector.
- Item list box.
- Weight/description fields.
- Vehicle number.
- Driver name.
- Manager/field clerk.
- Add and refresh buttons.
- Print button.

Behavioral notes:

- The challan is a fixed document with a small line-item capacity.
- It is not a generic sales invoice engine.

### Receiving Slip Form

Observed in `FRMRECEIVING` and `RECEIVING`.

Reusable controls:

- Challan number.
- Customer/account selector.
- Site address.
- Date.
- Total steel weight.
- Binding wire weight.
- Vehicle number.
- Driver name.
- Description.
- Field clerk.
- Print button.
- Refresh button.

Behavioral notes:

- The receiving slip is a printable document template with direct field binding.

### Purchase Report Form

Observed in `FRMPURREPORT` and `PUR REPORT`.

Reusable controls:

- Same general layout as challan.
- Report/invoice number.
- Date/time.
- Supplier/account selector.
- Steel selector.
- Item list box.
- Address and phone fields.
- Print button.

Behavioral notes:

- The workbook reuses much of the challan-style pattern.
- It should become a distinct report/document component in the target app.

---

## Search And Preview Components

### Ledger Search

Observed in `FRMLDRSEARCH` and `FRMLEDGERSTATEMENT`.

Reusable controls:

- Account list selector.
- Date-from picker.
- Transaction type filters.
- Search button.
- Preview button.
- List box / staging grid.
- Statement preview pane.

### Item Search

Observed in `FRMITEMSEARCH` and `FRMITEMSTATEMENT`.

Reusable controls:

- Item list selector.
- Date-from picker.
- Transaction type filters.
- Search button.
- Preview button.
- List box / staging grid.
- Statement preview pane.

### Report Center

Observed in `FRMSTATEMENTS` and screenshots.

Reusable controls:

- Report category tabs or buttons.
- Search criteria panel.
- List boxes/grids for output.
- Print preview buttons.
- Stock report selector.

Behavioral notes:

- This is the closest legacy equivalent to a modern report center screen.

---

## Document And Template Components

### Receiving Template

Worksheet: `RECEIVING`

Reusable print elements:

- Header banner.
- Challan number block.
- Account title.
- Site address.
- Date block.
- Total steel.
- Binding wire.
- Vehicle/driver section.
- Description area.
- Field clerk signature block.

### Delivery Challan Template

Worksheet: `CHALLAN`

Reusable print elements:

- Header banner.
- Challan number.
- Phone number.
- Account title.
- Site address.
- Date/time.
- Eight-line item table.
- Total weight row.
- Notes field.
- Vehicle/driver/footer text.

### Purchase Report Template

Worksheet: `PUR REPORT`

Reusable print elements:

- Same general layout as challan.
- Purchase-report specific title and labels.
- Eight-line item table.
- Total row.
- Footer notes.

### Stock Report Template

Worksheet: `STOCK PRINT`

Reusable print elements:

- Company banner.
- Report date.
- Item summary rows.
- Total stock column.

### Dashboard Sheet

Worksheet: `REPORT`

Reusable print elements:

- Summary date range.
- Key total labels.
- Formula-driven numeric cards.

---

## Media And Asset Components

The workbook contains embedded media used by report templates and forms.

Likely reusable asset categories:

- Company logo.
- Printed header image.
- Signature or stamp assets.
- Decorative report images.
- Possibly printer-specific layout assets.

Reuse implication:

- The target app should extract these assets into a managed asset folder and not rely on workbook media.

---

## Control Vocabulary Observed In Legacy Forms

Common legacy control types:

- `TextBox`
- `ListBox`
- `ComboBox`
- `CommandButton`
- `OptionButton`
- `Frame`
- `Label`
- `SpinButton`
- `DateTimePicker`
- worksheet-backed print buttons

Common interaction patterns:

- `Change` events mirror input back to worksheet cells.
- `Click` events save, preview, refresh, or navigate.
- `DoubleClick` events open editing workflows.
- `Initialize` events populate list controls.
- `Activate` events refresh data before display.

---

## Target Reusable Flutter Component Library

This is the most practical target library implied by the legacy app.

### Shell Components

- `AppShell`
- `SideMenu`
- `TopToolbar`
- `ScreenHeader`
- `PermissionGuard`
- `UserMenu`

### Form Components

- `FormSection`
- `LabeledField`
- `SearchableDropdown`
- `DateRangePicker`
- `NumberField`
- `TextAreaField`
- `OptionGroup`
- `ActionBar`
- `DirtyFormPrompt`

### Data Components

- `LegacyStyleDataGrid`
- `SelectableListPane`
- `SummaryTile`
- `KeyValuePanel`
- `PaginatedTable`
- `ReadOnlyPreviewPane`

### Transaction Components

- `MovementEntryForm`
- `MovementTypeSelector`
- `VehicleInput`
- `PartySelector`
- `ItemSelector`
- `WeightEntry`
- `PostingSummary`

### Document Components

- `ReceivingSlipTemplate`
- `ChallanTemplate`
- `PurchaseReportTemplate`
- `PrintPreviewPane`
- `ExportActionGroup`

### Report Components

- `ReportFilterBar`
- `ReportToolbar`
- `ReportTable`
- `ReportSummaryRow`
- `SavedFilterMenu`
- `ExportMenu`

---

## Reuse Rules For The Target App

1. Use the legacy screen structure as the component map, not as a UI style limit.
2. Keep document templates separate from data-entry forms.
3. Keep search/preview components reusable across account and item reports.
4. Keep stock summary logic in the backend and only render results in Flutter.
5. Preserve document field order and structure closely for migration parity.
6. Replace worksheet-backed state with API-provided state.

---

## Gaps Observed In The Legacy Library

- No true shared component library exists in the workbook.
- Several screenshot-only modules are not backed by the visible extracted forms.
- Some control names and layouts are inferred from event procedures rather than designer metadata.
- Color and typography information is limited because screenshots are photographed and not direct captures.

End of Component Library documentation.
