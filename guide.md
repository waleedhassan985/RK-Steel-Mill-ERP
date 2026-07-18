# SteelERP Documentation Index

Generated on 2026-07-11 from `/Users/waleedhassan/Downloads/MiniSoft Version 2.0.1.xlsm`.

This repository currently contains planning and reverse-engineering documentation only. No application code has been generated.

## Documents

- [Workbook Analysis](Workbook_Analysis.md): worksheet inventory, formulas, workbook metadata, and key findings.
- [Feature Inventory](Feature_Inventory.md): current feature list, user roles, and workflow diagrams.
- [Macro Mapping](Macro_Mapping.md): VBA modules, UserForms, procedures, dependencies, and security notes.
- [Report Mapping](Report_Mapping.md): print formats, report templates, field-cell mappings, and report modernization targets.
- [Database Mapping](Database_Mapping.md): legacy sheet-to-entity map and target PostgreSQL model.
- [00 Project Charter](00_Project_Charter.md): goals, scope, assumptions, and phase plan.
- [01 SRS](01_SRS.md): software requirements specification.
- [02 Architecture](02_Architecture.md): target Flutter/FastAPI/PostgreSQL architecture.
- [03 Database Design](03_Database_Design.md): normalized schema plan, constraints, indexes, views, triggers, and procedures.
- [04 API Spec](04_API_Spec.md): initial REST API contract outline.
- [05 UI Guidelines](05_UI_Guidelines.md): desktop-first Material 3 screen structure and text wireframes.
- [06 Test Plan](06_Test_Plan.md): verification plan including legacy parity tests.
- [prompts/reverse_engineering_prompt.md](prompts/reverse_engineering_prompt.md): repeatable Codex prompt for workbook analysis.

## Important Caveats

- Excel formulas embedded in the workbook are fully inventoried, but many formulas are created temporarily by VBA, calculated, then pasted as values. Those formula rules are documented from the VBA code.
- UserForm visual designer data is binary. Captions and key controls were extracted where readable; final UI wireframes should be validated with screenshots or by opening the workbook in Excel.
- The workbook has live business data. Documentation avoids listing full customer data and focuses on structure, rules, and counts.



# Reverse Engineering Prompt

Analyze the attached VBA project and workbook. Produce complete documentation including:

- every worksheet and its role
- every VBA module, class, UserForm, event, and macro procedure
- macro dependencies and worksheet/range references
- database entities implied by sheets and forms
- workflow diagrams for purchase, sales, inventory, ledger, and reporting
- business rules, validations, formulas, and generated formulas
- report and print-format inventory
- security risks and modernization recommendations

Do not generate application code yet. Focus on requirements, documentation, and architecture-ready findings.


# Project Charter

## Product Goal

Build SteelERP as a commercial desktop-first ERP replacement for the MiniSoft Excel workbook used by R.K. Steel Mills. The product should preserve the existing workflows first, then modernize them with secure authentication, reliable database storage, professional reporting, packaging, backup, and future licensing.

## Scope

In scope:

- Reverse engineering and documenting the existing workbook.
- PostgreSQL-backed data model for products, parties, transactions, stock, reports, users, and audit logs.
- FastAPI backend with authentication, authorization, service layer, and repository pattern.
- Flutter desktop frontend with Material 3 and desktop-responsive screens.
- Legacy report parity for delivery challan, receiving, purchase report, account ledger statement, item statement, stock report, and transaction report.
- Backup/restore, testing, packaging, and deployment documentation.

Out of scope for the first implementation pass:

- Cloud sync.
- Auto-update infrastructure.
- Paid licensing/activation enforcement.
- Advanced financial accounting beyond the workflows currently visible in the workbook, unless confirmed by stakeholders.

## Phase Plan

1. Phase 0/1: workbook analysis, requirements, workflow documentation, database mapping.
2. Phase 2: final SRS and acceptance criteria with stakeholder validation.
3. Phase 3: architecture and repository scaffold.
4. Phase 4/5: UI and database design.
5. Phase 6/7: PostgreSQL and backend implementation.
6. Phase 8/17: Flutter modules, reports, printing, and backup.
7. Phase 19/21: testing and documentation.
8. Phase 20/22: packaging and commercialization.

## Major Assumptions

- The workbook is the source of truth for current behavior.
- `SALE PURCHASE` rows are the primary legacy transaction source.
- Account names in `ACC LEDGER` may include customers, suppliers, or both and require business validation.
- Initial product scope should preserve weight-based inventory in KG.
- Exact tax/accounting rules are not fully expressed in the workbook and require stakeholder input.

## Success Criteria

- All legacy transaction rows import with no loss of date, vehicle, party, item, type, or weight.
- Stock totals match workbook calculations for the same imported data.
- Legacy reports can be regenerated from PostgreSQL data.
- User permissions prevent unauthorized edits, deletes, prints, exports, backups, and restores.
- The packaged desktop application works without Excel installed.



# Software Requirements Specification

## 1. Introduction

### Purpose

This SRS defines the requirements for SteelERP, a modern replacement for the existing MiniSoft Excel/VBA workbook.

### Scope

SteelERP will manage steel products, customer/supplier accounts, sales and purchase movements, stock balances, receiving slips, delivery challans, purchase reports, ledgers, reports, users, security, backup, restore, and exports.

### Definitions

- `Party`: a customer, supplier, or account holder.
- `Product`: a steel size/item such as `1/2"cc, 12mm` or `Binding Wire`.
- `Movement`: any inventory-affecting transaction such as sale, purchase, reconciliation in/out, or wire-specific movement.
- `Legacy workbook`: `MiniSoft Version 2.0.1.xlsm`.
- `Document`: a printable business document such as delivery challan, purchase report, or receiving slip.

## 2. Overall Description

The current system is a single Excel workbook with VBA UserForms. The target product is a desktop-first Flutter app backed by a FastAPI REST API and PostgreSQL database.

## 3. Functional Requirements

- FR-001: Users shall log in with unique credentials.
- FR-002: The system shall enforce role-based permissions.
- FR-003: Admin users shall maintain companies, users, roles, and settings.
- FR-004: Users shall maintain products/steel sizes, categories, units, and active status.
- FR-005: Users shall maintain customers, suppliers, and account ledger details.
- FR-006: Users shall create, update, and delete inventory movements according to permission.
- FR-007: The system shall support transaction types equivalent to legacy `SALE`, `PURCHASE`, `B.W SALE`, `B.W PURCHASE`, `WT.W SALE`, `WT.W PURCHASE`, `RECON - IN`, and `RECON - OUT`.
- FR-008: The system shall calculate stock balance by product and warehouse.
- FR-009: The system shall provide dashboard cards for sales, purchases, stock, wire stock, reconciliation difference, receivables, payables, and recent activity.
- FR-010: The system shall generate transaction reports by date range, party, item, vehicle, and transaction type.
- FR-011: The system shall generate stock reports.
- FR-012: The system shall generate customer/account ledger statements.
- FR-013: The system shall generate item ledger statements.
- FR-014: The system shall create and print receiving slips.
- FR-015: The system shall create and print delivery challans.
- FR-016: The system shall create and print purchase reports.
- FR-017: The system shall export reports to PDF, Excel, and CSV.
- FR-018: The system shall record audit logs for critical actions.
- FR-019: The system shall support manual backup and restore.
- FR-020: The system shall support automated scheduled backups.

## 4. Non-Functional Requirements

- NFR-001: The app shall run on Windows and macOS desktop.
- NFR-002: Common list/search screens should respond within 2 seconds for at least 100,000 transaction rows.
- NFR-003: Passwords shall be hashed with a modern password hashing algorithm.
- NFR-004: All API writes shall be transactional.
- NFR-005: Report generation shall be deterministic and testable against legacy examples.
- NFR-006: The database shall enforce referential integrity through foreign keys.
- NFR-007: The UI shall be desktop-first, keyboard-friendly, and responsive to common laptop and desktop resolutions.
- NFR-008: Backups shall be restorable and verified.

## 5. Constraints

- The first release must preserve legacy workflow behavior closely enough for existing users to transition.
- Excel is not required in the target runtime.
- The current workbook has incomplete security and no reliable role model, so authentication must be redesigned.
- Tax/accounting requirements must be confirmed before implementing commercial invoices and financial statements.

## 6. Use Cases

- UC-001: User logs in and opens dashboard.
<!-- - UC-002: Admin creates a user and assigns a role. -->
- UC-003: Operator adds a steel product.
- UC-004: Operator creates a customer/supplier account.
- UC-005: Operator records a sale movement.
- UC-006: Operator records a purchase movement.
- UC-007: Operator updates or reverses an incorrect transaction.
- UC-008: User prints a delivery challan.
- UC-009: User prints a receiving slip.
- UC-010: User generates a customer ledger statement.
- UC-011: User generates an item ledger statement.
- UC-012: Admin creates and restores a backup.

## 7. Reports and Printing

Required reports:

- Purchase report
- Sales report
- Stock report
- Ledger report
- Customer report
- Supplier report
- Daily, monthly, and yearly reports
- Receiving slip
- Delivery challan
- Purchase order/report
- Barcode and QR labels in a future phase

## 8. Security

- Unique users and hashed passwords are required.
- Permissions must apply to screens, API endpoints, exports, prints, backups, restore, delete, and settings.
- Audit logs must capture who performed each sensitive action and when.
- Direct database edits outside the app should be restricted to admin/support roles.

## 9. Backup

- Manual backup from admin UI.
- Scheduled local backup.
- Restore workflow with confirmation, validation, and audit logging.
- Cloud backup reserved for a future release.


# Product Architecture

## Target Architecture

```mermaid
flowchart TD
    Flutter[Flutter Desktop App] --> API[FastAPI REST API]
    API --> Services[Service Layer]
    Services --> Repos[Repository Layer]
    Repos --> DB[(PostgreSQL)]
    API --> Reports[Report/PDF Engine]
    API --> Backup[Backup/Restore Service]
```

## Repository Structure

```text
steelerp/
  docs/
  backend/
    app/
    tests/
    alembic/
    Dockerfile
  frontend/
    lib/
    assets/
    test/
  database/
    schema/
    migrations/
    seed/
  docker/
  scripts/
  deployment/
  .github/workflows/
```

## Backend Layers

- API routers: request/response boundaries, auth dependencies, validation errors.
- Services: business rules, transactions, stock calculations, report orchestration.
- Repositories: database access and query composition.
- Models: SQLAlchemy ORM entities.
- Schemas: Pydantic request and response schemas.
- Migrations: Alembic database migrations.

## Frontend Layers

- `core`: routing, theme, auth state, API client, error handling.
- `features`: dashboard, auth, masters, purchases, sales, inventory, accounts, reports, settings.
- `widgets`: shared controls, data tables, dialogs, report filters, print/export actions.
- `models`: DTOs used by frontend.
- `repositories`: frontend data access wrappers.
- `services`: session, backup, export, and print service clients.

## Key Design Decisions

- Use PostgreSQL as the system of record.
- Make stock movements append-friendly and auditable.
- Use database views/materialized views for stock and dashboards.
- Generate reports from server-side data, not client-side copied tables.
- Keep the desktop UI workflow familiar to existing MiniSoft users while improving validation and permissions.


# Database Design

## Tables

| Table | Purpose | Important Constraints |
| --- | --- | --- |
<!-- | companies | Company profile and branding | name unique, address/contact/settings | -->
<!-- | users | Login users | email/username unique, password_hash, role_id, active | -->
<!-- | roles | Access roles | name unique | -->
<!-- | permissions | Permission catalog | code unique |
| role_permissions | Role-permission bridge | unique(role_id, permission_id) | -->
| customers | Customer accounts | company_id, name, address, phone, tax_no |
| suppliers | Supplier accounts | company_id, name, address, phone, tax_no |
| products | Steel items | category_id, unit_id, name, size, active, legacy_name |
| product_categories | Product grouping | name unique |
| units | Measurement units | code unique, e.g. KG |
| warehouses | Stock locations | company_id, name unique per company |
| stock_movements | Authoritative inventory movement ledger | product_id, party refs, type, date, vehicle, quantity_kg, legacy_sr_no |
| stock_balances | Derived stock summary view/table | product_id, warehouse_id, quantity_kg |
| purchase_orders | Purchase document header | supplier_id, date, status, totals |
| purchase_items | Purchase line items | purchase_order_id, product_id, quantity, rate |
| sales_orders | Sales document header | customer_id, date, status, totals |
| sales_items | Sales line items | sales_order_id, product_id, quantity, rate |
| payments | Payment records | party, amount, method, date |
| ledger_entries | Accounting ledger entries | party/account, debit, credit, reference |
| expenses | Expense records | category, amount, date |
| income | Income records | category, amount, date |
| taxes | Tax configuration | name, rate, active |
| currencies | Currency configuration | code, symbol, rate |
| settings | Application settings | key unique, value jsonb |
| audit_logs | Audit trail | actor, action, entity, before/after jsonb |
| backup_history | Backup/restore log | path, checksum, status, actor |

## Normalization Rules

- Product names and steel sizes must live in `products`, not repeated as free text in movements.
- Parties must be normalized into customer/supplier/account records, while preserving legacy free-text names during migration.
- Printable documents must have header and line tables instead of being stored only as worksheet cell values.
- Stock totals must be derived from movement rows and should not be manually edited.

## Indexes

- `stock_movements(movement_date)`
- `stock_movements(product_id, movement_date)`
- `stock_movements(customer_id, movement_date)`
- `stock_movements(supplier_id, movement_date)`
- `stock_movements(movement_type, movement_date)`
- `stock_movements(legacy_sr_no)` unique where not null
- `products(lower(name))`
- `customers(lower(name))`
- `suppliers(lower(name))`
- `ledger_entries(account_id, entry_date)`
- `audit_logs(created_at, actor_user_id)`

## Constraints

- Foreign keys from every transaction line to product and document header.
- Positive quantity constraints for normal movement records.
- Unique document numbers per company and document type.
- Unique role names and permission codes.
- Not-null audit columns: `created_at`, `created_by`, `updated_at`, `updated_by` where applicable.

## Views

- `v_stock_balances`
- `v_dashboard_summary`
- `v_customer_ledger_statement`
- `v_item_ledger_statement`
- `v_daily_sales_purchase_summary`
- `v_low_stock_products`

## Triggers

- Set `updated_at` automatically.
- Write audit-log rows for sensitive tables.
- Optionally maintain stock balance cache after movement insert/update/delete.
- Prevent deletion of posted documents unless reversal workflow is used.

## Stored Procedures / Functions

- `recalculate_stock_balance(product_id, warehouse_id)`
- `post_stock_movement(...)`
- `reverse_stock_movement(movement_id, reason)`
- `generate_document_number(document_type, company_id)`
- `create_backup_record(...)`


# API Spec Outline

This is an initial contract outline. Final schemas should be generated from Pydantic models after requirements approval.

| Method | Endpoint | Purpose |
| --- | --- | --- |
| POST | /auth/login | Authenticate and return access/refresh tokens. |
| POST | /auth/logout | Invalidate current session/token. |
| GET | /dashboard/summary | Dashboard cards and recent activity. |
| GET/POST | /products | List and create products. |
| GET/PATCH | /products/{id} | Read/update product. |
| GET/POST | /customers | List and create customers. |
| GET/POST | /suppliers | List and create suppliers. |
| GET/POST | /stock-movements | Search/create stock movements. |
| PATCH | /stock-movements/{id} | Update movement if permission allows. |
| POST | /stock-movements/{id}/reverse | Create reversal for a movement. |
| GET | /stock/balances | Current stock by product/warehouse. |
| GET | /reports/transactions | Transaction report data/export. |
| GET | /reports/stock | Stock report data/export. |
| GET | /reports/customer-ledger | Customer/account ledger report. |
| GET | /reports/item-ledger | Item movement report. |
| POST | /documents/challans | Create delivery challan. |
| GET | /documents/challans/{id}/pdf | Generate challan PDF. |
| POST | /backup | Create manual backup. |
| POST | /restore | Restore from selected backup. |

## Common API Requirements

- Every endpoint except login must require authentication.
- Mutating endpoints must check role permissions.
- List endpoints must support pagination, sorting, and filters.
- Errors must use consistent response codes and messages.
- Export endpoints should support `format=pdf|xlsx|csv` where relevant.


# UI Guidelines and Wireframes

## Design Direction

Use Material 3, desktop-first density, predictable navigation, and data-table-first layouts. This is an operational ERP, so screens should prioritize scanning, editing, filtering, and printing over marketing-style presentation.

## Navigation Shell

```text
+--------------------------------------------------------------------------------+
| SteelERP | Dashboard | Transactions | Inventory | Accounts | Reports | Settings |
+--------------------------------------------------------------------------------+
| Context toolbar: date range, quick search, print/export actions                 |
+--------------------------------------------------------------------------------+
| Active screen content                                                           |
+--------------------------------------------------------------------------------+
```

## Login

```text
+-------------------------------+
| SteelERP                      |
| Username [__________________] |
| Password [__________________] |
| [ ] Remember me               |
|                     [Login]   |
+-------------------------------+
```

## Dashboard

```text
+--------------------------------------------------------------------------------+
| Revenue | Purchases | Sales | Stock | Low Stock | Receivables | Payables       |
+--------------------------------------------------------------------------------+
| Sales/Purchase trend chart       | Stock by item chart                          |
+--------------------------------------------------------------------------------+
| Recent transactions table        | Recent print/export/audit activity           |
+--------------------------------------------------------------------------------+
```

## Transaction Entry

```text
+--------------------------------------------------------------------------------+
| Date range [from] [to] Type [all v] Party [search] Item [search] [New Movement] |
+--------------------------------------------------------------------------------+
| Sr | Date | Vehicle | Party | Item | Type | Weight | Actions                  |
+--------------------------------------------------------------------------------+
| Detail drawer/dialog: date, vehicle, party, item, type, weight, notes           |
+--------------------------------------------------------------------------------+
```

## Products / Steel Sizes

```text
+---------------------------------------------------------------+
| Search [____________] Category [v] Status [v]      [Add Item] |
+---------------------------------------------------------------+
| Code | Product/Size | Category | Unit | Active | Actions      |
+---------------------------------------------------------------+
```

## Accounts

```text
+---------------------------------------------------------------+
| Type [customer/supplier/all] Search [____________] [Add]      |
+---------------------------------------------------------------+
| Account No | Name | Address | Phone | Balance | Actions      |
+---------------------------------------------------------------+
```

## Reports

```text
+---------------------------------------------------------------+
| Report [v] Date from [ ] Date to [ ] Party [ ] Item [ ]       |
|                                              [Preview] [PDF]  |
+---------------------------------------------------------------+
| Preview pane / report table                                   |
+---------------------------------------------------------------+
```

## Expected Controls

- Use tables with sticky headers for transaction and report screens.
- Use dialogs or side panels for add/edit forms.
- Use date pickers for date ranges.
- Use segmented controls or menus for transaction type.
- Use icon buttons with tooltips for print, export, edit, delete, refresh, and backup actions.
- Avoid nested cards and decorative layouts; keep operational screens compact and readable.


# Test Plan

## Test Strategy

Testing must prove both modern correctness and legacy parity. The first release should import a copy of the workbook data and compare key totals and reports against the workbook output.

## Unit Tests

- Movement type validation.
- Stock balance calculations.
- Product/account duplicate detection.
- Document number generation.
- Permission checks.
- Report filter parameter parsing.

## Integration Tests

- Create sale/purchase movement and verify stock balance.
- Update/reverse movement and verify audit logs.
- Create customer/supplier and use it in reports.
- Generate dashboard summary from imported data.
- Backup and restore a test database.

## UI Tests

- Login/logout.
- Add/edit/search products.
- Add/edit/search accounts.
- Add/update/reverse transaction.
- Generate transaction, stock, account ledger, and item ledger reports.
- Print/export document flows.

## Database Tests

- Foreign key enforcement.
- Unique constraints.
- Positive weight constraints.
- Migration staging import.
- Stock views against known fixture data.

## Security Tests

- Password hash verification.
- Unauthorized endpoint access.
- Role permission matrix.
- Audit logs for sensitive operations.
- Backup/restore restricted to admin users.

## Performance Tests

- 100,000 stock movement rows.
- Date-range report under 2 seconds for indexed filters.
- Dashboard summary under 2 seconds using views/materialized summaries.
- PDF generation within acceptable time for large reports.

## Regression / Legacy Parity Tests

- Imported transaction count equals workbook count.
- Stock totals match workbook `STOCK` sheet.
- Dashboard totals match workbook `REPORT` sheet for the same date range.
- Account ledger statement totals match `ACC STATEMENT` for sample accounts.
- Item statement totals match `ITEM STATEMENT` for sample products.
- Delivery challan and purchase report PDF layout matches legacy print templates closely enough for business acceptance.


# Database Mapping

## Legacy Sheet to Target Entity Mapping

| Legacy Worksheet | Target Entity / View | Mapping Notes |
| --- | --- | --- |
| STEEL MANAGMENT | companies, products, product_categories, units | Current rows contain company/name and steel size in one sheet. Split product metadata from company. |
| SALE PURCHASE | stock_movements, sales_orders/sales_items, purchase_orders/purchase_items, stock_adjustments | Legacy row is a generic movement. Transaction type determines business meaning. |
| ACC LEDGER | customers, suppliers, ledger_accounts | Account title/address only. Need account type, contacts, tax id, balances. |
| STOCK | stock_balances view/materialized view | Computed summary by product and transaction type. |
| REPORT | dashboard_summary view | Computed summary for dashboard labels. |
| SALE PURCHASE DISPLAY | query result / temporary view | Filter result only; no persistent table needed. |
| STOCK DISPLAY | query result / temporary view | Search result only; no persistent table needed. |
| DATA | transaction_report template | Print/export staging sheet only. |
| STOCK PRINT | stock_report template | Print staging sheet only. |
| RECEIVING | receiving_documents, receiving_items | Currently only printable fields; persist in target system. |
| CHALLAN | delivery_challans, delivery_challan_items | Currently only printable fields; persist in target system. |
| PUR REPORT | purchase_reports, purchase_report_items | Currently only printable fields; persist in target system. |
| ACC STATEMENT | ledger_statement report view | Report output generated from movements. |
| ITEM STATEMENT | item_statement report view | Report output generated from movements. |
| LIST BOX VIEW 1 / 2 | query result / temporary view | ListBox staging sheets; no persistent table needed. |

## Core Legacy Record Shape

`SALE PURCHASE` is the most important migration source.

| Legacy Column | Meaning | Target Field |
| --- | --- | --- |
| `SrNO` | Sequential record number | `stock_movements.legacy_sr_no` |
| `DATE` | Movement date | `stock_movements.movement_date` |
| `VEHICLE` | Vehicle number / reference | `stock_movements.vehicle_no` or document vehicle field |
| `NAME` | Account/customer/supplier/free text | `party_id` plus `legacy_party_name` during migration |
| `SIZE` | Steel item/product | `product_id` plus `legacy_product_name` during migration |
| `TRN TYPE` | Movement category | `movement_type` enum |
| `WEIGHT` | Quantity in KG | `quantity_kg` numeric |

## Proposed ERD

```mermaid
erDiagram
    companies ||--o{ users : employs
    roles ||--o{ users : grants
    roles ||--o{ role_permissions : has
    permissions ||--o{ role_permissions : included_in
    companies ||--o{ customers : owns
    companies ||--o{ suppliers : owns
    product_categories ||--o{ products : groups
    units ||--o{ products : measures
    warehouses ||--o{ stock_movements : location
    products ||--o{ stock_movements : moves
    customers ||--o{ sales_orders : places
    suppliers ||--o{ purchase_orders : receives
    sales_orders ||--o{ sales_items : contains
    purchase_orders ||--o{ purchase_items : contains
    products ||--o{ sales_items : sold_as
    products ||--o{ purchase_items : bought_as
    customers ||--o{ ledger_entries : customer_account
    suppliers ||--o{ ledger_entries : supplier_account
    users ||--o{ audit_logs : performs
    products ||--o{ stock_balances : summarized_by
    warehouses ||--o{ stock_balances : summarized_at
```

## Required Database Rules

- Use UUID primary keys for application records and keep legacy serial numbers in nullable `legacy_*` fields.
- Enforce positive quantity/weight values except where a future correction workflow explicitly supports reversal entries.
- Store movement type as an enum: `sale`, `purchase`, `binding_wire_sale`, `binding_wire_purchase`, `white_wire_sale`, `white_wire_purchase`, `recon_in`, `recon_out`.
- Use append-only audit logs for create/update/delete of transactions, master data, users, settings, print events, and backup/restore events.
- Stock balance must be derived from stock movements or maintained by transaction-safe triggers, not edited manually.
- Preserve original Excel rows during migration in a staging table for reconciliation.

## Migration Staging Tables

- `legacy_sale_purchase_rows`
- `legacy_steel_management_rows`
- `legacy_acc_ledger_rows`
- `legacy_stock_snapshot_rows`

These staging tables should be imported exactly as extracted before normalization. Migration scripts can then map parties and products, flag duplicates, and produce reconciliation reports.


# Feature Inventory

## Current Feature List

| Feature | Legacy Components | Current Behavior | Target Product Capability |
| --- | --- | --- | --- |
| Login | FRMLOGIN, ThisWorkbook | Hardcoded user/password gate; hides Excel until login succeeds. | Authentication, users, roles, sessions, audit logs. |
| Main navigation | FRMDISPLAY | Toolbar/menu opens modules and report forms. | Desktop dashboard shell with routed screens. |
| Product/steel master | FRMSTEELMANAGMENT, STEEL MANAGMENT | Add/update steel sizes and company/name association. | Products, categories, units, active/inactive status. |
| Account/customer ledger master | FRMLEDGER, ACC LEDGER | Add/update account title and address. | Customers/suppliers/accounts with contact data and history. |
| Sale/purchase transaction entry | FRMVOUCHER, SALE PURCHASE | Add/update/delete transaction rows with date, vehicle, account, item, type, weight. | Inventory stock movement service with validation and audit. |
| Transaction dashboard | frmsalepurchase, SALE PURCHASE DISPLAY, REPORT | Date/type filters, list boxes, summary labels. | Searchable transaction screen and dashboard cards. |
| Stock summary | frmsalepurchase.SHOWSTOCK, STOCK, STOCK DISPLAY | Rebuilds stock totals by item and movement type. | Stock balance view/materialized view and low-stock alerts. |
| Statements | FRMSTATEMENTS | Search and print sale-purchase and stock statements. | Report center with export to PDF/Excel/CSV. |
| Receiving slip | FRMRECEIVING, RECEIVING | Fill fixed receiving template and print preview. | Receiving document with persisted fields and printable PDF. |
| Delivery challan | FRMINVOICEFORM, CHALLAN | Fill challan header plus up to eight lines and print preview. | Sales/delivery document with header/line tables. |
| Purchase report | FRMPURREPORT, PUR REPORT | Fill purchase report header plus up to eight lines and print preview. | Purchase document/report workflow. |
| Customer ledger statement | FRMLDRSEARCH, FRMLEDGERSTATEMENT, ACC STATEMENT | Filter transactions by account/date/type and print ledger. | Ledger report generated from transaction view. |
| Item ledger statement | FRMITEMSEARCH, FRMITEMSTATEMENT, ITEM STATEMENT | Filter transactions by item/date/type and print item ledger. | Item movement report generated from stock movement view. |
| Export to workbook | FRMSTEELMANAGMENT, FRMLEDGER | Copies master sheets into a new workbook. | Controlled Excel/CSV exports with permissions. |

## Current User Roles

The workbook does not implement real role-based access. It has one hardcoded login credential and grants access to all forms after login.

## Target User Roles

- `Owner/Admin`: full system configuration, users, backups, reports, and all transactions.
- `Manager`: dashboard, reports, approvals, inventory oversight, and document printing.
- `Sales Operator`: sales entries, delivery challans, customer lookup, and sales reports.
- `Purchase Operator`: purchase entries, receiving, supplier lookup, and purchase reports.
- `Inventory Operator`: stock movements, stock adjustment, transfer, opening/closing stock, and low-stock alerts.
- `Accounts Operator`: ledgers, vouchers, cash/bank book, trial balance, and financial statements.
- `Viewer/Auditor`: read-only access to reports, logs, and exports.

## Workflow Diagrams

### Login and Navigation

```mermaid
flowchart TD
    A[Open workbook] --> B[Workbook_Open]
    B --> C[Hide Excel]
    C --> D[Show FRMLOGIN]
    D --> E{USER/1234?}
    E -- yes --> F[Show FRMDISPLAY]
    E -- no --> G[Invalid login message]
    F --> H[Open module forms]
```

### Sale/Purchase Transaction Entry

```mermaid
flowchart TD
    A[Open sale/purchase] --> B[frmsalepurchase]
    B --> C[Open voucher]
    C --> D[Select account, item, type, date, vehicle, weight]
    D --> E{Add / Update / Delete}
    E --> F[Write SALE PURCHASE row]
    F --> G[Refresh SALE PURCHASE DISPLAY]
    G --> H[Rebuild STOCK]
    H --> I[Refresh REPORT totals]
```

### Stock Calculation

```mermaid
flowchart TD
    A[STEEL MANAGMENT products] --> C[STOCK rows]
    B[SALE PURCHASE movements] --> C
    C --> D[SUMIFS by item and transaction type]
    D --> E[Calculate balance]
    E --> F[Paste values]
    F --> G[Show ListBox / reports]
```

### Customer Ledger Statement

```mermaid
flowchart TD
    A[Select account and date range] --> B[Filter SALE PURCHASE]
    B --> C[Copy fields to SALE PURCHASE DISPLAY]
    C --> D[Populate ACC STATEMENT]
    C --> E[Populate LIST BOX VIEW 1]
    D --> F[Show FRMLEDGERSTATEMENT]
    F --> G[PrintPreview ACC STATEMENT]
```

### Item Ledger Statement

```mermaid
flowchart TD
    A[Select item and date range] --> B[Filter SALE PURCHASE]
    B --> C[Populate ITEM STATEMENT]
    B --> D[Populate LIST BOX VIEW 2]
    C --> E[Show FRMITEMSTATEMENT]
    E --> F[PrintPreview ITEM STATEMENT]
```

### Challan / Purchase Report Printing

```mermaid
flowchart TD
    A[Open challan or purchase report form] --> B[Enter document header]
    B --> C[Add up to 8 item lines]
    C --> D[Worksheet template calculates total]
    D --> E[PrintPreview fixed range A1:G31]
```

## Gaps to Resolve in Requirements Workshops

- Whether account names represent customers, suppliers, or both depending on transaction type.
- Whether `SALE PURCHASE` should split into sales, purchase, stock adjustment, and reconciliation documents.
- Required legal tax fields for GST/VAT-ready invoicing.
- Whether weights are always kilograms and whether units/conversions are needed.
- Required approval steps before editing/deleting historical transactions.
- Whether vehicle number, driver, field clerk, manager, and phone should be persisted on transactions or only on printed documents.




# Macro Mapping

## Macro Project Summary

- Project name: `MiniSoft`
- VBA components extracted: 36
- UserForms: 14
- Standard modules: 3, all empty
- Worksheet classes: 17, only `Sheet8.cls` contains code
- Detected procedures: 173

## Security Scanner Notes

`oleid` reports the workbook as macro-enabled and flags suspicious VBA patterns. The relevant patterns are explained by normal workbook automation: `Application.Visible` hides Excel, `Lib "user32"` is used for UserForm window controls, and `Call` is used for procedure invocation. No network download, shell execution, or destructive file-deletion macro was found in the extracted code.

Security concerns for modernization:

- Hardcoded login credential: `USER`/`user` with password `1234`.
- Implicit and buggy login-attempt counter.
- Windows-only UserForm API declarations.
- Unprotected visible worksheets.
- Business rules mixed into UI event handlers.

## Module Inventory

| Module | Category | Code Lines | Procedures | Sheets Referenced | Purpose |
| --- | --- | --- | --- | --- | --- |
| ThisWorkbook.cls | Workbook class | 5 | 1 | - | Workbook startup: hides Excel and opens login form. |
| Sheet5.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| frmsalepurchase.frm | UserForm | 365 | 23 | DATA, REPORT, SALE PURCHASE, SALE PURCHASE DISPLAY, STEEL MANAGMENT, STOCK, STOCK DISPLAY | Main transaction dashboard: filters transactions, recalculates stock, summarizes totals, opens voucher entry and print preview. |
| FRMSTEELMANAGMENT.frm | UserForm | 125 | 6 | STEEL MANAGMENT | Maintain product/steel size master data and export it to a new workbook. |
| Sheet1.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet2.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| FRMSTATEMENTS.frm | UserForm | 132 | 9 | SALE PURCHASE, SALE PURCHASE DISPLAY, STOCK, STOCK PRINT | Search/print sale-purchase statement and stock report. |
| Module1.bas | Standard module | 0 | 0 | - | Empty standard module. |
| Class1.cls | Class module | 0 | 0 | - | Empty class module. |
| Sheet3.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet4.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| E10.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet7.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| FRMRECEIVING.frm | UserForm | 99 | 14 | RECEIVING | Populate and print receiving template. |
| FRMDISPLAY.frm | UserForm | 131 | 18 | - | Main navigation shell for all forms and reports. |
| Sheet8.cls | Worksheet class | 3 | 1 | - | Sheet-level ActiveX command button opens main display form. |
| Module2.bas | Standard module | 0 | 0 | - | Empty standard module. |
| Sheet15.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| FRMINVOICEFORM.frm | UserForm | 288 | 19 | CHALLAN, STEEL MANAGMENT | Populate and print delivery challan template. |
| FRMLOGIN.frm | UserForm | 41 | 3 | - | Hardcoded login gate before showing main menu. |
| FRMVOUCHER.frm | UserForm | 276 | 13 | ACC LEDGER, REPORT, SALE PURCHASE, SALE PURCHASE DISPLAY, STEEL MANAGMENT, STOCK | Add, update, and delete rows in SALE PURCHASE; reload transaction and stock views. |
| Module3.bas | Standard module | 0 | 0 | - | Empty standard module. |
| FRMLEDGER.frm | UserForm | 143 | 7 | ACC LEDGER | Maintain account/customer ledger master data. |
| FRMLEDGERSTATEMENT.frm | UserForm | 157 | 10 | ACC STATEMENT, LIST BOX VIEW 1, SALE PURCHASE DISPLAY | Preview and print customer/account ledger statement prepared by search form. |
| FRMITEMSTATEMENT.frm | UserForm | 116 | 8 | ITEM STATEMENT, LIST BOX VIEW 2, SALE PURCHASE DISPLAY | Preview and print item ledger statement prepared by item search form. |
| FRMLDRSEARCH.frm | UserForm | 131 | 11 | ACC LEDGER, ACC STATEMENT, LIST BOX VIEW 1, SALE PURCHASE, SALE PURCHASE DISPLAY | Filter transactions by account/date/type and prepare ACC STATEMENT plus list-box view. |
| FRMITEMSEARCH.frm | UserForm | 155 | 11 | ITEM STATEMENT, LIST BOX VIEW 2, SALE PURCHASE, SALE PURCHASE DISPLAY, STEEL MANAGMENT | Filter transactions by item/date/type and prepare ITEM STATEMENT plus list-box view. |
| Sheet6.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet9.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet11.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet12.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet13.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| FRMPURREPORT.frm | UserForm | 289 | 19 | PUR REPORT, STEEL MANAGMENT | Populate and print purchase report template. |
| Sheet14.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet10.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |
| Sheet16.cls | Worksheet class | 0 | 0 | - | No executable code found or purpose not inferred. |

## UserForm Inventory

| UserForm | Caption | Designer Size | Controls Inferred From Events | Inferred Purpose |
| --- | --- | --- | --- | --- |
| FRMDISPLAY | - | - | CMDACCOUNTS, CMDITEMLDR, CMDLDRSTATEMENT, CMDPURREPORT, CMDRECEIVING, CMDREPORT, CMDREPORTS, CMDSALEPURCHASE, CMDSIZE, CommandButton1, FRMTOOLBAR, Frame4, Label1, Label17, Label2 | Main navigation shell for all forms and reports. |
| FRMINVOICEFORM | - | - | CMBSTEEL, CMDADD, CMDPRINT, CMDREFRESH, CommandButton3, ListBox1, SHOW_ITEM, TEXTTIME, TXTADDRESS, TXTDATE, TXTINVNO, TXTMANAGER, TXTNAME, TXTOTHER, TXTPHONE, TextBox1, TextBox2 | Populate and print delivery challan template. |
| FRMITEMSEARCH | - | - | CMDPREVIEW, CMDSEARCH, OPTALLTRANSACTION, OPTPURCHASE, OPTSALES, Optbwpurchase, Optbwsale, SHOW, SHOW_ITEM, SHOW_SALE_PURCHASE | Filter transactions by item/date/type and prepare ITEM STATEMENT plus list-box view. |
| FRMITEMSTATEMENT | - | - | CMDPREVIEW, Frame1, Frame2, SHOW, SHOW_SALE_PURCHASE, SpinButton1, TextBox1 | Preview and print item ledger statement prepared by item search form. |
| FRMLDRSEARCH | - | - | ACCOUNT, CMDPREVIEW, CMDSEARCH, OPTALLTRANSACTION, OPTPURCHASE, OPTSALES, Optbwpurchase, Optbwsale, SHOW, SHOW_SALE_PURCHASE | Filter transactions by account/date/type and prepare ACC STATEMENT plus list-box view. |
| FRMLEDGER | - | - | CMDADD, CMDEXPORTTOEXCEL, CMDUPDATE, ListBox1 | Maintain account/customer ledger master data. |
| FRMLEDGERSTATEMENT | - | - | CMDPREVIEW, CMDSRCEEN, Frame1, Frame2, SHOW, SHOW_SALE_PURCHASE, SpinButton1, TextBox1 | Preview and print customer/account ledger statement prepared by search form. |
| FRMLOGIN | - | - | CommandButton1, CommandButton2 | Hardcoded login gate before showing main menu. |
| FRMPURREPORT | - | - | CMBSTEEL, CMDADD, CMDPRINT, CMDREFRESH, CommandButton3, ListBox1, SHOW_ITEM, TEXTTIME, TXTADDRESS, TXTDATE, TXTINVNO, TXTMANAGER, TXTNAME, TXTOTHER, TXTPHONE, TextBox1, TextBox2 | Populate and print purchase report template. |
| FRMRECEIVING | - | - | CMDPRINT, CMDREFRESH, TXTADDRESS, TXTBWIRE, TXTCHALLAN, TXTCUST, TXTDATE, TXTDIS, TXTDRV, TXTFCLERK, TXTTSTEEL, TXTVNO | Populate and print receiving template. |
| FRMSTATEMENTS | - | - | CMBPRINT, CMBPRINT1, CMBSEARCH, ListBox1, ListBox2, TXTFROMDATE | Search/print sale-purchase statement and stock report. |
| FRMSTEELMANAGMENT | - | - | CMDADD, CMDEXPORTTOEXCEL, CMDUPDATE, ListBox1 | Maintain product/steel size master data and export it to a new workbook. |
| FRMVOUCHER | - | - | ADD_STEEL, CMBNAME, CMDADD, CommandButton3, CommandButton4, LSTSTEEL, LSTTYPE, SHOW, SHOW_SALE_PURCHASE, TXTNAME | Add, update, and delete rows in SALE PURCHASE; reload transaction and stock views. |
| frmsalepurchase | - | - | CMDEXPORT, CMDREFRESH, CMDSAVE, CMDVOUCHER, CommandButton1, DTPicker1, DTPicker2, ListBox2, OPTALLTRANSACTION, OPTPURCHASE, OPTSALES, OptRout, Optbwpurchase, Optbwsale, OptionButton1, SHOW, SHOW_SALE_PURCHASE, optRin, optwtpr, optwtsl | Main transaction dashboard: filters transactions, recalculates stock, summarizes totals, opens voucher entry and print preview. |

## Worksheet Code Name Mapping

| Workbook Sheet | VBA Code Name | Worksheet XML |
| --- | --- | --- |
| Sheet1 | Sheet8 | xl/worksheets/sheet1.xml |
| STEEL MANAGMENT | Sheet5 | xl/worksheets/sheet2.xml |
| SALE PURCHASE | Sheet1 | xl/worksheets/sheet3.xml |
| SALE PURCHASE DISPLAY | Sheet2 | xl/worksheets/sheet4.xml |
| DATA | Sheet10 | xl/worksheets/sheet5.xml |
| STOCK | Sheet3 | xl/worksheets/sheet6.xml |
| STOCK PRINT | Sheet16 | xl/worksheets/sheet7.xml |
| STOCK DISPLAY | Sheet4 | xl/worksheets/sheet8.xml |
| REPORT | E10 | xl/worksheets/sheet9.xml |
| RECEIVING | Sheet7 | xl/worksheets/sheet10.xml |
| CHALLAN | Sheet14 | xl/worksheets/sheet11.xml |
| PUR REPORT | Sheet15 | xl/worksheets/sheet12.xml |
| ACC LEDGER | Sheet6 | xl/worksheets/sheet13.xml |
| ACC STATEMENT | Sheet9 | xl/worksheets/sheet14.xml |
| LIST BOX VIEW 1 | Sheet12 | xl/worksheets/sheet15.xml |
| ITEM STATEMENT | Sheet11 | xl/worksheets/sheet16.xml |
| LIST BOX VIEW 2 | Sheet13 | xl/worksheets/sheet17.xml |

## Empty Components

- Sheet5.cls
- Sheet1.cls
- Sheet2.cls
- Module1.bas
- Class1.cls
- Sheet3.cls
- Sheet4.cls
- E10.cls
- Sheet7.cls
- Module2.bas
- Sheet15.cls
- Module3.bas
- Sheet6.cls
- Sheet9.cls
- Sheet11.cls
- Sheet12.cls
- Sheet13.cls
- Sheet14.cls
- Sheet10.cls
- Sheet16.cls

## Procedure Inventory

### ThisWorkbook.cls

| Procedure | Dependencies / Actions |
| --- | --- |
| Workbook_Open | shows: FRMLOGIN; actions: Hide Excel |

### Sheet5.cls

No procedures detected.

### frmsalepurchase.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| optwtpr_Click | calls: SHOW_SALE_PURCHASE_DATA |
| optwtsl_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OptionButton1_Click | - |
| UserForm_Activate | - |
| CMDEXPORT_Click | shows: FRMDISPLAY, frmsalepurchase; sheets: DATA, SALE PURCHASE DISPLAY; actions: PrintPreview, Hide Excel, Show Excel, Copy/paste |
| CMDREFRESH_Click | calls: SHOWSTOCK, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| CMDSAVE_Click | actions: Save |
| CMDVOUCHER_Click | shows: FRMVOUCHER |
| CommandButton1_Click | calls: SHOWSTOCK |
| DTPicker1_Change | - |
| DTPicker2_Change | - |
| ListBox2_DblClick | calls: SHOWSTOCK, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA; shows: FRMVOUCHER |
| OPTALLTRANSACTION_Click | calls: SHOW_SALE_PURCHASE_DATA |
| Optbwpurchase_Click | calls: SHOW_SALE_PURCHASE_DATA |
| Optbwsale_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OPTPURCHASE_Click | calls: SHOW_SALE_PURCHASE_DATA |
| optRin_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OptRout_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OPTSALES_Click | calls: SHOW_SALE_PURCHASE_DATA |
| UserForm_Initialize | calls: SHOWSTOCK, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| SHOW_SALE_PURCHASE_DATA | sheets: SALE PURCHASE, SALE PURCHASE DISPLAY; actions: AutoFilter, Clear sheet/range, Copy/paste |
| SHOWSTOCK | calls: SHOW_SALE_PURCHASE_DATA; sheets: STEEL MANAGMENT, STOCK, STOCK DISPLAY; actions: AutoFilter, Clear sheet/range, Copy/paste, Calculate |
| SHOW_NUMBERS | sheets: REPORT; actions: Calculate |

### FRMSTEELMANAGMENT.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMDADD_Click | calls: SHOWDATA; sheets: STEEL MANAGMENT; actions: Clear sheet/range |
| SHOWDATA | sheets: STEEL MANAGMENT |
| CMDEXPORTTOEXCEL_Click | sheets: STEEL MANAGMENT; actions: Open workbook |
| CMDUPDATE_Click | calls: SHOWDATA; sheets: STEEL MANAGMENT; actions: Clear sheet/range |
| UserForm_Activte | calls: SHOWDATA |
| ListBox1_DblClick | calls: SHOWDATA |

### Sheet1.cls

No procedures detected.

### Sheet2.cls

No procedures detected.

### FRMSTATEMENTS.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMBPRINT_Click | shows: FRMDISPLAY, Me; sheets: SALE PURCHASE DISPLAY; actions: PrintPreview, Hide Excel, Show Excel |
| CMBPRINT1_Click | shows: FRMDISPLAY, Me; sheets: STOCK, STOCK PRINT; actions: PrintPreview, Hide Excel, Show Excel, Clear sheet/range, Copy/paste |
| CMBSEARCH_Click | calls: SEARCH |
| STOCK | sheets: STOCK |
| ListBox1_Click | - |
| ListBox2_Click | - |
| TXTFROMDATE_Change | - |
| UserForm_Initialize | calls: STOCK |
| SEARCH | sheets: SALE PURCHASE, SALE PURCHASE DISPLAY; actions: AutoFilter, Clear sheet/range, Copy/paste |

### Module1.bas

No procedures detected.

### Class1.cls

No procedures detected.

### Sheet3.cls

No procedures detected.

### Sheet4.cls

No procedures detected.

### E10.cls

No procedures detected.

### Sheet7.cls

No procedures detected.

### FRMRECEIVING.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMDPRINT_Click | shows: FRMDISPLAY, Me; sheets: RECEIVING; actions: PrintPreview, Hide Excel, Show Excel |
| CMDREFRESH_Click | sheets: RECEIVING; actions: Clear sheet/range |
| TXTADDRESS_Change | sheets: RECEIVING |
| TXTBWIRE_Change | sheets: RECEIVING |
| TXTCHALLAN_Change | sheets: RECEIVING |
| TXTCUST_Change | sheets: RECEIVING |
| TXTDATE_Change | sheets: RECEIVING |
| TXTDIS_Change | sheets: RECEIVING |
| TXTDRV_Change | sheets: RECEIVING |
| TXTFCLERK_Change | sheets: RECEIVING |
| TXTTSTEEL_Change | sheets: RECEIVING |
| TXTVNO_Change | sheets: RECEIVING |
| refresh | sheets: RECEIVING; actions: Clear sheet/range |
| UserForm_Initialize | calls: refresh |

### FRMDISPLAY.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| UserForm_Activate | - |
| CMDACCOUNTS_Click | shows: FRMLEDGER |
| CMDITEMLDR_Click | shows: FRMITEMSEARCH |
| CMDLDRSTATEMENT_Click | shows: FRMLDRSEARCH |
| CMDPURREPORT_Click | shows: FRMPURREPORT |
| CMDREPORT_Click | - |
| CMDREPORTS_Click | shows: FRMSTATEMENTS |
| CommandButton1_Click | shows: FRMINVOICEFORM |
| Frame4_Layout | - |
| FRMTOOLBAR_MouseMove | - |
| Label1_MouseMove | - |
| Label17_DblClick | actions: Show Excel |
| Label2_MouseMove | - |
| CMDRECEIVING_Click | shows: FRMRECEIVING |
| CMDSALEPURCHASE_Click | shows: frmsalepurchase |
| CMDSIZE_Click | shows: FRMSTEELMANAGMENT |
| UserForm_MouseMove | - |
| UserForm_QueryClose | actions: Save, Hide Excel |

### Sheet8.cls

| Procedure | Dependencies / Actions |
| --- | --- |
| CommandButton1_Click | shows: FRMDISPLAY |

### Module2.bas

No procedures detected.

### Sheet15.cls

No procedures detected.

### FRMINVOICEFORM.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMBSTEEL_Change | - |
| CMDADD_Click | calls: SHOW_ITEM_LIST; sheets: CHALLAN |
| CMDPRINT_Click | shows: FRMDISPLAY, Me; sheets: CHALLAN; actions: PrintPreview, Hide Excel, Show Excel |
| CMDREFRESH_Click | calls: SHOW_ITEM_LIST; sheets: CHALLAN; actions: Clear sheet/range |
| CommandButton3_Click | calls: SHOW_ITEM_LIST; sheets: CHALLAN |
| TextBox1_Change | sheets: CHALLAN |
| TextBox2_Change | sheets: CHALLAN |
| TEXTTIME_Change | sheets: CHALLAN |
| TXTADDRESS_Change | sheets: CHALLAN |
| TXTMANAGER_Change | sheets: CHALLAN |
| TXTNAME_Change | sheets: CHALLAN |
| TXTOTHER_Change | sheets: CHALLAN |
| TXTPHONE_Change | sheets: CHALLAN |
| UserForm_Activate | calls: SHOW_ITEM_LIST |
| UserForm_Initialize | calls: SHOW_ITEM_LIST; sheets: CHALLAN; actions: Clear sheet/range |
| TXTDATE_Change | sheets: CHALLAN |
| TXTINVNO_Change | sheets: CHALLAN |
| SHOW_ITEM_LIST | sheets: CHALLAN, STEEL MANAGMENT; actions: Clear sheet/range |
| ListBox1_DblClick | - |

### FRMLOGIN.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CommandButton1_Click | - |
| CommandButton2_Click | shows: FRMDISPLAY |
| UserForm_Initialize | actions: Hide Excel |

### FRMVOUCHER.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMBNAME_Change | - |
| CommandButton4_Click | calls: SHOWSTOCK, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA; sheets: SALE PURCHASE; actions: Clear sheet/range, Delete row |
| LSTSTEEL_Click | - |
| LSTTYPE_Click | - |
| TXTNAME_Change | - |
| UserForm_Activate | - |
| UserForm_Initialize | calls: ADD_STEEL_LIST |
| ADD_STEEL_LIST | sheets: ACC LEDGER, STEEL MANAGMENT; actions: Clear sheet/range |
| CMDADD_Click | calls: SHOWSTOCK, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA; sheets: SALE PURCHASE |
| CommandButton3_Click | calls: SHOWSTOCK, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA; sheets: SALE PURCHASE |
| SHOW_SALE_PURCHASE_DATA | sheets: SALE PURCHASE, SALE PURCHASE DISPLAY; actions: AutoFilter, Clear sheet/range, Copy/paste |
| SHOWSTOCK | calls: SHOW_SALE_PURCHASE_DATA; sheets: STOCK |
| SHOW_NUMBERS | sheets: REPORT; actions: Calculate |

### Module3.bas

No procedures detected.

### FRMLEDGER.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMDADD_Click | calls: SHOWDATA; sheets: ACC LEDGER; actions: Clear sheet/range |
| SHOWDATA | sheets: ACC LEDGER |
| CMDEXPORTTOEXCEL_Click | sheets: ACC LEDGER; actions: Open workbook |
| CMDUPDATE_Click | calls: SHOWDATA; sheets: ACC LEDGER; actions: Clear sheet/range |
| UserForm_Activte | calls: SHOWDATA |
| ListBox1_DblClick | calls: SHOWDATA |
| UserForm_Initialize | calls: SHOWDATA |

### FRMLEDGERSTATEMENT.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| UserForm_Activate | - |
| TextBox1_Change | - |
| SpinButton1_Change | - |
| Frame2_Layout | - |
| Frame1_Layout | - |
| SHOW_SALE_PURCHASE_DATA | sheets: LIST BOX VIEW 1 |
| CMDPREVIEW_Click | shows: FRMDISPLAY, FRMLDRSEARCH, Me; sheets: ACC STATEMENT; actions: PrintPreview, Hide Excel, Show Excel |
| CMDSRCEEN_Click | - |
| UserForm_Initialize | calls: SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| SHOW_NUMBERS | sheets: ACC STATEMENT, SALE PURCHASE DISPLAY; actions: Calculate |

### FRMITEMSTATEMENT.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| Frame1_Layout | - |
| TextBox1_Change | - |
| SpinButton1_Change | - |
| Frame2_Layout | - |
| SHOW_SALE_PURCHASE_DATA | sheets: LIST BOX VIEW 2 |
| CMDPREVIEW_Click | shows: FRMDISPLAY, FRMITEMSEARCH, Me; sheets: ITEM STATEMENT; actions: PrintPreview, Hide Excel, Show Excel |
| UserForm_Initialize | calls: SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| SHOW_NUMBERS | sheets: ITEM STATEMENT, SALE PURCHASE DISPLAY; actions: Calculate |

### FRMLDRSEARCH.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMDSEARCH_Click | calls: SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| CMDPREVIEW_Click | calls: SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA; shows: FRMLEDGERSTATEMENT |
| ACCOUNT_LIST | sheets: ACC LEDGER; actions: Clear sheet/range |
| OPTALLTRANSACTION_Click | calls: SHOW_SALE_PURCHASE_DATA |
| Optbwpurchase_Click | calls: SHOW_SALE_PURCHASE_DATA |
| Optbwsale_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OPTPURCHASE_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OPTSALES_Click | calls: SHOW_SALE_PURCHASE_DATA |
| UserForm_Initialize | calls: ACCOUNT_LIST, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| SHOW_SALE_PURCHASE_DATA | sheets: ACC STATEMENT, LIST BOX VIEW 1, SALE PURCHASE, SALE PURCHASE DISPLAY; actions: AutoFilter, Clear sheet/range, Copy/paste |
| SHOW_NUMBERS | sheets: SALE PURCHASE DISPLAY; actions: Calculate |

### FRMITEMSEARCH.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMDSEARCH_Click | calls: SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| CMDPREVIEW_Click | calls: SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA; shows: FRMITEMSTATEMENT |
| SHOW_ITEM_LIST | sheets: STEEL MANAGMENT; actions: Clear sheet/range |
| OPTALLTRANSACTION_Click | calls: SHOW_SALE_PURCHASE_DATA |
| Optbwpurchase_Click | calls: SHOW_SALE_PURCHASE_DATA |
| Optbwsale_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OPTPURCHASE_Click | calls: SHOW_SALE_PURCHASE_DATA |
| OPTSALES_Click | calls: SHOW_SALE_PURCHASE_DATA |
| UserForm_Initialize | calls: SHOW_ITEM_LIST, SHOW_NUMBERS, SHOW_SALE_PURCHASE_DATA |
| SHOW_SALE_PURCHASE_DATA | sheets: ITEM STATEMENT, LIST BOX VIEW 2, SALE PURCHASE, SALE PURCHASE DISPLAY; actions: AutoFilter, Clear sheet/range, Copy/paste |
| SHOW_NUMBERS | sheets: SALE PURCHASE DISPLAY; actions: Calculate |

### Sheet6.cls

No procedures detected.

### Sheet9.cls

No procedures detected.

### Sheet11.cls

No procedures detected.

### Sheet12.cls

No procedures detected.

### Sheet13.cls

No procedures detected.

### FRMPURREPORT.frm

| Procedure | Dependencies / Actions |
| --- | --- |
| CMBSTEEL_Change | - |
| CMDADD_Click | calls: SHOW_ITEM_LIST; sheets: PUR REPORT |
| CMDPRINT_Click | shows: FRMDISPLAY, Me; sheets: PUR REPORT; actions: PrintPreview, Hide Excel, Show Excel |
| CMDREFRESH_Click | calls: SHOW_ITEM_LIST; sheets: PUR REPORT; actions: Clear sheet/range |
| CommandButton3_Click | calls: SHOW_ITEM_LIST; sheets: PUR REPORT |
| TextBox1_Change | sheets: PUR REPORT |
| TextBox2_Change | sheets: PUR REPORT |
| TEXTTIME_Change | sheets: PUR REPORT |
| TXTADDRESS_Change | sheets: PUR REPORT |
| TXTMANAGER_Change | sheets: PUR REPORT |
| TXTNAME_Change | sheets: PUR REPORT |
| TXTOTHER_Change | sheets: PUR REPORT |
| TXTPHONE_Change | sheets: PUR REPORT |
| UserForm_Activate | calls: SHOW_ITEM_LIST |
| UserForm_Initialize | calls: SHOW_ITEM_LIST; sheets: PUR REPORT; actions: Clear sheet/range |
| TXTDATE_Change | sheets: PUR REPORT |
| TXTINVNO_Change | sheets: PUR REPORT |
| SHOW_ITEM_LIST | sheets: PUR REPORT, STEEL MANAGMENT; actions: Clear sheet/range |
| ListBox1_DblClick | - |

### Sheet14.cls

No procedures detected.

### Sheet10.cls

No procedures detected.

### Sheet16.cls

No procedures detected.



# Report Mapping

## Report Inventory

| Report / Output | Worksheet Template | Trigger | Print Range | Data Source | Notes |
| --- | --- | --- | --- | --- | --- |
| Sale/Purchase Statement | SALE PURCHASE DISPLAY | FRMSTATEMENTS.CMBPRINT_Click; frmsalepurchase.CMDEXPORT_Click | UsedRange or copied to DATA | SALE PURCHASE filtered by date/name/type | Transaction listing. |
| Stock Report | STOCK PRINT | FRMSTATEMENTS.CMBPRINT1_Click | UsedRange after copying STOCK to A3:K50 | STOCK | Landscape, scaled print stock summary. |
| Receiving | RECEIVING | FRMRECEIVING.CMDPRINT_Click | RECEIVING!A1:K25 | Manual form fields | Customer receiving slip. |
| Delivery Challan | CHALLAN | FRMINVOICEFORM.CMDPRINT_Click | CHALLAN!A1:G31 | Manual header and up to 8 item lines | Delivery challan; E28 totals item weights. |
| Purchase Report | PUR REPORT | FRMPURREPORT.CMDPRINT_Click | PUR REPORT!A1:G31 | Manual header and up to 8 item lines | Purchase report; E28 totals item weights. |
| Customer Ledger Statement | ACC STATEMENT | FRMLEDGERSTATEMENT.CMDPREVIEW_Click | UsedRange | SALE PURCHASE filtered by account/date/type | Account transaction statement. |
| Item Ledger Statement | ITEM STATEMENT | FRMITEMSTATEMENT.CMDPREVIEW_Click | UsedRange | SALE PURCHASE filtered by item/date/type | Item movement statement. |
| Dashboard Summary | REPORT | frmsalepurchase.SHOW_NUMBERS | Not printed directly | SUMIFS over SALE PURCHASE | Provides summary label values for dashboard. |

## Print Settings Inventory

| Worksheet | Print Area | Orientation | Paper Size Code | Scale | Margins |
| --- | --- | --- | --- | --- | --- |
| STEEL MANAGMENT | UsedRange/default | portrait | - | - | L0.7/R0.33/T0.75/B0.75/H0.3/F0.3 |
| SALE PURCHASE | UsedRange/default | portrait | - | - | L0.7/R0.7/T0.75/B0.75/H0.3/F0.3 |
| SALE PURCHASE DISPLAY | UsedRange/default | portrait | - | - | L0.2/R0.18/T0.75/B0.75/H0.3/F0.3 |
| DATA | UsedRange/default | portrait | - | - | L0.17/R0.17/T0.17/B0.17/H0.17/F0.17 |
| STOCK | UsedRange/default | portrait | - | - | L0.7/R0.7/T0.75/B0.75/H0.3/F0.3 |
| STOCK PRINT | UsedRange/default | landscape | 11 | 80 | L0.17/R0.17/T0.17/B0.17/H0.17/F0.17 |
| STOCK DISPLAY | UsedRange/default | portrait | - | - | L0.7/R0.7/T0.75/B0.75/H0.3/F0.3 |
| REPORT | UsedRange/default | portrait | - | - | L0.7/R0.7/T0.75/B0.75/H0.3/F0.3 |
| RECEIVING | 'RECEIVING'!$A$1:$K$25 | portrait | 9 | - | L0.17/R0.17/T0.17/B0.75/H0.17/F0.3 |
| CHALLAN | 'CHALLAN'!$A$1:$G$31 | portrait | 9 | 97 | L0.17/R0.17/T0.17/B0.17/H0.17/F0.17 |
| PUR REPORT | 'PUR REPORT'!$A$1:$G$31 | portrait | 9 | 96 | L0.17/R0.17/T0.17/B0.17/H0.17/F0.17 |
| ACC STATEMENT | UsedRange/default | portrait | - | - | L0.17/R0.17/T0.17/B0.17/H0.17/F0.0 |
| ITEM STATEMENT | UsedRange/default | portrait | - | - | L0.17/R0.17/T0.17/B0.17/H0.17/F0.17 |

## Field-to-Cell Mappings

### RECEIVING

- Challan ID: `D10`
- Customer name: `D12`
- Address: `D14`
- Date: `I6`
- Total steel: `D18`
- Binding wire: `D20`
- Vehicle number: `D21`
- Driver name: `D22`
- Any description: `G22`
- Field clerk: `I24`

### CHALLAN

- Challan number: `D10`
- Phone: `G10`
- Customer name: `D12`
- Site address: `D14`
- Date: `G6`
- Time: `G7`
- Line rows: rows `19:26`, with serial in `A`, item in `C`, weight in `E`, description in `G`
- Total weight: `E28 = SUM(E19:E26)`
- Other notes: `G28`
- Driver/vehicle/free text: `A30`, `A31`
- Manager/field clerk: `G30`

### PUR REPORT

The purchase report uses the same layout pattern as `CHALLAN`, but writes to `PUR REPORT` and prints `A1:G31`.

### ACC STATEMENT

- Header rows: company name and address in rows `1:2`
- Date range label: `D3`
- Print date: `F4 = TODAY()`
- Print time: `F5 = NOW()`
- Weight memo total: `F6 = SUM(F10:F87035)`
- Transaction detail starts at `A10`, copied from filtered `SALE PURCHASE DISPLAY`

### ITEM STATEMENT

- Header rows: company name and address in rows `1:2`
- Date range label: `D3`
- Print date: `F4 = TODAY()`
- Print time: `F5 = NOW()`
- Total weight: `F7 = SUM(F12:F100000)`
- Transaction detail starts at `A12`, copied from filtered `SALE PURCHASE DISPLAY`

## Modern Report Requirements

- Every print output should be generated from persisted records, not temporary worksheet ranges.
- Reports must support PDF, Excel, and CSV export.
- Report filters must include date range, transaction type, account/customer/supplier, product, vehicle, and document number where relevant.
- Legacy layout parity should be tested for the first production release, especially challan, purchase report, receiving, account statement, and item statement.
- Future PDF templates should include version, print timestamp, printed-by user, and company branding from settings.


# Workbook Analysis

## Source

- Workbook: `MiniSoft Version 2.0.1.xlsm`
- Full path: `/Users/waleedhassan/Downloads/MiniSoft Version 2.0.1.xlsm`
- Company metadata: R.K. Steel Mills
- Creator: Sales Team
- Last modified by: HC
- Created: 2023-10-15T07:27:07Z
- Modified: 2026-07-07T10:32:48Z
- Last printed: 2026-07-07T10:32:45Z
- Excel application metadata: Microsoft Excel 12.0000

## Executive Summary

The workbook is a macro-enabled Excel ERP-like application for R.K. Steel Re-Rolling Mills. It hides Excel on startup, shows a login form, and routes users through VBA UserForms. The core data table is `SALE PURCHASE`, which records all stock movements by date, vehicle, account/name, item/steel size, transaction type, and weight.

The system is mostly macro-driven rather than formula-driven. It has 17 worksheets, 36 VBA modules/classes/forms, 14 UserForms, and 173 detected procedures. Only 36 persistent formula cells were found in the workbook, while several important formulas are injected by VBA, calculated, and converted to values.

## Transaction Data Snapshot

- Transaction rows: 6655
- Date range: 2023-11-15 to 2025-03-01
- Total recorded weight: 10345263.9 KG
- Distinct account/name values: 1794
- Transaction types: PURCHASE: 1235, B.W PURCHASE: 133, SALE: 3852, B.W SALE: 1391, RECON - IN: 21, RECON - OUT: 22, WT.W PURCHASE: 1
- Top item sizes by row count: 1/2"cc, 12mm: 2103, 3/8"cc, 10mm: 1677, Binding Wire: 1524, 3/4"cc, 20mm: 541, 1/4"df, 6mm: 379, 5/8"cc, 16mm: 340, 1"cc, 25mm: 90, White Wire: 1

## Worksheet Inventory

| Worksheet | VBA Code Name | Used Range | Nonempty/Max Rows | Columns | Formula Cells | Merged Ranges | Print Area | Header / First Row |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Sheet1 | Sheet8 | A1:A1 | 0 / 1 | 1 | 0 | 0 | - | - |
| STEEL MANAGMENT | Sheet5 | A1:C9 | 9 / 9 | 3 | 0 | 0 | - | SR.NO, Name, STEEL |
| SALE PURCHASE | Sheet1 | A1:G6656 | 6656 / 6656 | 7 | 0 | 0 | - | SrNO, DATE, VEHICLE, NAME, SIZE, TRN TYPE, WEIGHT |
| SALE PURCHASE DISPLAY | Sheet2 | A1:G6658 | 6656 / 6658 | 7 | 0 | 0 | - | SrNO, DATE, VEHICLE, NAME, SIZE, TRN TYPE, WEIGHT |
| DATA | Sheet10 | A1:J100002 | 6658 / 100002 | 10 | 1 | 2 | - | R.K. STEEL RE-ROLLING MILLS |
| STOCK | Sheet3 | A1:K9 | 9 / 9 | 11 | 0 | 0 | - | Name, STEEL, PURCHASE, SALE, B.W PURCHASE, B.W SALE, WT.W PURCHASE, Wt.W SALE, RECON - IN, RECON - OUT, TOTAL STOCK |
| STOCK PRINT | Sheet16 | A1:K11 | 11 / 11 | 11 | 1 | 3 | - | R.K. STEEL RE-ROLlING MILLS |
| STOCK DISPLAY | Sheet4 | A1:K9 | 9 / 9 | 11 | 0 | 0 | - | Name, STEEL, PURCHASE, SALE, B.W PURCHASE, B.W SALE, WT.W PURCHASE, Wt.W SALE, RECON - IN, RECON - OUT, TOTAL STOCK |
| REPORT | E10 | A1:H16 | 15 / 16 | 8 | 23 | 0 | - | FROMDATE, 2023-07-07 00:00:00, 2023-10-31 00:00:00 |
| RECEIVING | Sheet7 | A1:K25 | 14 / 25 | 11 | 1 | 26 | 'RECEIVING'!$A$1:$K$25 | R.K. STEEL RE-ROLLING MILLS |
| CHALLAN | Sheet14 | A1:I31 | 13 / 31 | 9 | 1 | 12 | 'CHALLAN'!$A$1:$G$31 | R.K. STEEL RE-ROLLING MILLS |
| PUR REPORT | Sheet15 | A1:R31 | 13 / 31 | 18 | 1 | 12 | 'PUR REPORT'!$A$1:$G$31 | R.K. STEEL RE-ROLLING MILLS |
| ACC LEDGER | Sheet6 | A1:D24 | 24 / 24 | 4 | 0 | 0 | - | ACC NO#, DATE, ACCOUNT TITLE, ADDRESS |
| ACC STATEMENT | Sheet9 | A1:F300 | 77 / 300 | 6 | 4 | 2 | - | R.K. STEEL RE-ROLLING MILLS |
| LIST BOX VIEW 1 | Sheet12 | A1:F292 | 71 / 292 | 6 | 0 | 0 | - | SrNO, DATE, VEHICLE, SIZE, TRN TYPE, WEIGHT |
| ITEM STATEMENT | Sheet11 | A1:F2114 | 8 / 2114 | 6 | 4 | 5 | - | R.K. STEEL RE-ROLLING MILLS |
| LIST BOX VIEW 2 | Sheet13 | A1:F2104 | 1 / 2104 | 6 | 0 | 0 | - | SrNO, DATE, VEHICLE, NAME, TRN TYPE, WEIGHT |

## Persistent Formula Inventory

| Sheet | Cell | Formula |
| --- | --- | --- |
| DATA | G2 | =SUM(G3:G1000000) |
| STOCK PRINT | J2 | =TODAY() |
| REPORT | C3 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B3,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | E3 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B3,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | C4 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B4,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | E4 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B4,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | C5 | =C4-C3 |
| REPORT | C6 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B6,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | F6 | =E4-E3 |
| REPORT | C7 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B7,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | E7 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B6,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | C8 | =C7-C6 |
| REPORT | E8 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B7,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | F9 | =E8-E7 |
| REPORT | C10 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B10,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | E10 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B10,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | C11 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B11,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | E11 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B11,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | F12 | =E11-E10 |
| REPORT | C14 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B14,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | E14 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B14,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | C15 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B15,'SALE PURCHASE'!B:B,">="&REPORT!$C$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | E15 | =SUMIFS('SALE PURCHASE'!G:G,'SALE PURCHASE'!F:F,REPORT!B15,'SALE PURCHASE'!B:B,">="&REPORT!$E$1,'SALE PURCHASE'!B:B,"<="&REPORT!$C$2) |
| REPORT | C16 | =C15-C14 |
| REPORT | F16 | =E15-E14 |
| RECEIVING | H7 | =NOW() |
| CHALLAN | E28 | =SUM(E19:E26) |
| PUR REPORT | E28 | =SUM(E19:E26) |
| ACC STATEMENT | D3 | ="FROM :  "&TEXT(MIN(B10:B87035),"dd-mm-yyyy")&"  TO :  "&TEXT(MAX(B10:B87035),"dd-mm-yyyy") |
| ACC STATEMENT | F4 | =TODAY() |
| ACC STATEMENT | F5 | =NOW() |
| ACC STATEMENT | F6 | =SUM(F10:F87035) |
| ITEM STATEMENT | D3 | ="FROM :  "&TEXT(MIN(B12:B100000),"dd-mm-yyyy")&"  TO :  "&TEXT(MAX(B12:B100000),"dd-mm-yyyy") |
| ITEM STATEMENT | F4 | =TODAY() |
| ITEM STATEMENT | F5 | =NOW() |
| ITEM STATEMENT | F7 | =SUM(F12:F100000) |

## VBA-Generated Formula Rules

The `frmsalepurchase.SHOWSTOCK` procedure rebuilds `STOCK` from `STEEL MANAGMENT` and `SALE PURCHASE`. It writes `SUMIFS` formulas for each item and transaction type, fills them down, calculates, and pastes the results back as values.

Generated stock columns:

- `PURCHASE`: sum `SALE PURCHASE!G:G` where item matches `STOCK!B:B` and transaction type is `PURCHASE`.
- `SALE`: same pattern for `SALE`.
- `B.W PURCHASE`: same pattern for `B.W PURCHASE`.
- `B.W SALE`: same pattern for `B.W SALE`.
- `WT.W PURCHASE`: same pattern for `WT.W PURCHASE`.
- `Wt.W SALE`: same pattern for `Wt.W SALE`.
- `RECON - IN`: same pattern for `RECON - IN`.
- `RECON - OUT`: same pattern for `RECON - OUT`.
- `TOTAL STOCK`: `(PURCHASE + B.W PURCHASE + WT.W PURCHASE + RECON - IN) - (SALE + B.W SALE + Wt.W SALE + RECON - OUT)`.

## Current Data and Security Observations

- All worksheets are visible and unprotected.
- The workbook hides Excel during normal use, but a user can expose it from the UI and directly edit sheets.
- Login uses hardcoded credentials: `USER` or `user` with password `1234`.
- The failed-login counter is not reliably implemented because `LOGININSTANCE` is not declared globally and the assignment is malformed.
- The workbook uses Windows-only `user32` declarations to add minimize/maximize buttons to forms.
- Print and reporting flows depend on Excel `PrintPreview`, worksheet layouts, and manual preview/print actions.

## Modernization Recommendations

1. Treat `SALE PURCHASE` as the authoritative legacy transaction table and migrate it into normalized stock movement records.
2. Replace temporary display sheets with API queries, server-side filters, and report views.
3. Replace workbook formulas with database views/materialized summaries for stock, account ledgers, and item ledgers.
4. Replace hardcoded login with users, roles, password hashing, JWT sessions, and audit logs.
5. Persist challans, receiving slips, and purchase reports as first-class documents with header and line tables.
6. Preserve legacy report layouts initially, then rebuild them as controlled PDF templates.


