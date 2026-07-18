# 08_MIGRATION.md

# Excel to ERP Migration Specification

Project: RK Steel Mill ERP

Version: 1.0

Source System:
MiniSoft Version 2.0.1.xlsm

Target System:
RK Steel Mill ERP

Target Database:
PostgreSQL

Migration Engine:
FastAPI

---

# Purpose

This document defines the migration process from the legacy Excel Macro application to the new ERP.

The migration must preserve:

- Business data
- Historical transactions
- Ledger balances
- Stock balances
- Reports
- User familiarity

The migration process must be repeatable, validated, and auditable.

---

# Migration Principles

- Never modify the original Excel file.
- Import data into PostgreSQL only after validation.
- Preserve historical records.
- Maintain referential integrity.
- Log every migration operation.
- Support rollback on failure.
- Ensure idempotent imports where possible.

---

# Migration Sources

Primary sources:

- Legacy Excel Workbook (`MiniSoft Version 2.0.1.xlsm`)
- VBA Macros
- Excel Worksheets
- Named Ranges
- Hidden Sheets
- Lookup Tables
- Existing Reports

Secondary sources:

- UI Screenshots
- Business Documentation
- User Feedback

---

# Migration Phases

Phase 1: System Analysis

- Read workbook structure
- Detect worksheets
- Detect named ranges
- Detect VBA modules
- Detect formulas
- Detect relationships

---

Phase 2: Master Data Import

Import:

- Steel Items
- Steel Categories
- Customers
- Suppliers
- Account Ledgers
- Units
- Banks
- Company Settings

Validate uniqueness before insertion.

---

Phase 3: Opening Balances

Import:

- Customer Opening Balances
- Supplier Opening Balances
- Ledger Opening Balances
- Opening Stock

Verify totals before posting.

---

Phase 4: Transaction Import

Import:

- Purchases
- Purchase Items
- Sales
- Sale Items
- Vouchers
- Payments
- Receipts
- Stock Adjustments
- Goods Receiving
- Delivery Challans

Maintain original transaction dates.

---

Phase 5: Stock Reconciliation

Calculate:

Opening Stock

+

Purchases

+

Adjustments

-

Sales

-

Returns

=

Closing Stock

Compare against Excel values.

Any mismatch must be reported.

---

Phase 6: Financial Reconciliation

Verify:

- Customer balances
- Supplier balances
- Ledger balances
- Cash balance
- Bank balances
- Trial balance (if available)

---

Phase 7: Validation

Ensure:

- No duplicate records
- No orphan records
- No negative stock (unless allowed)
- Balanced vouchers
- Matching ledger totals

---

Phase 8: User Acceptance

Allow users to compare:

- Reports
- Stock
- Ledgers
- Statements
- Transactions

Before production go-live.

---

# Data Mapping

Each Excel entity must map to a PostgreSQL table.

Examples:

Excel Sheet            → PostgreSQL Table

Steel                 → steel_items

Customers             → customers

Suppliers             → suppliers

Ledger                → account_ledgers

Purchase              → purchases

Purchase Detail       → purchase_items

Sale                  → sales

Sale Detail           → sale_items

Voucher               → vouchers

Receiving             → goods_receipts

Challan               → delivery_challans

---

# Import Rules

Trim whitespace.

Normalize text.

Convert dates to ISO format.

Validate decimal precision.

Reject malformed rows.

Reject duplicate primary keys.

Generate import logs.

---

# Excel Formula Handling

Formula cells must be evaluated before import.

Store calculated values only.

Do not import formulas.

---

# Hidden Sheets

Inspect hidden sheets.

Import relevant business data.

Ignore temporary or cache sheets.

---

# VBA Logic

Do not migrate VBA code.

Instead:

- Analyze VBA behavior.
- Reimplement logic in FastAPI service layer.
- Verify outputs match the Excel application.

---

# File Attachments

Support importing:

- Excel files
- CSV
- PDF references (if any)

---

# Duplicate Detection

Detect duplicates using:

- Invoice Number
- Voucher Number
- Customer Name
- Supplier Name
- Steel Code

Allow user review before merge.

---

# Error Handling

Every failed row must include:

- Source sheet
- Row number
- Column name
- Error description
- Suggested correction

Continue processing valid rows where safe.

---

# Migration Log

Record:

- Date
- User
- Source file
- Imported records
- Skipped records
- Failed records
- Duration
- Status

Store in `migration_logs` table.

---

# Rollback Strategy

If critical validation fails:

- Roll back the current transaction.
- Preserve previous database state.
- Display a detailed error summary.

---

# Performance Targets

Master Data Import:

< 30 seconds

Transaction Import (100,000 rows):

< 10 minutes

Reconciliation:

< 5 minutes

---

# Security

Only administrators may perform migrations.

Log every import attempt.

Do not overwrite production data without confirmation.

---

# Testing

Create automated tests for:

- Master data import
- Transaction import
- Stock reconciliation
- Ledger reconciliation
- Duplicate detection
- Rollback behavior

---

# Acceptance Criteria

Migration is complete when:

- All master data is imported.
- All transactions are imported.
- Stock balances match Excel.
- Ledger balances match Excel.
- Reports match Excel.
- No critical validation errors remain.
- Users approve the migrated data.

---

# AI Implementation Rules

1. Never modify the source workbook.
2. Preserve original transaction history.
3. Use database transactions for every import batch.
4. Stop and report critical inconsistencies.
5. Reconcile stock and ledger balances before go-live.
6. Generate a complete migration report.
7. Keep migration scripts idempotent where possible.
8. Document any manual intervention required.

End of Migration Specification.