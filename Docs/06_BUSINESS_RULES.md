# 06_BUSINESS_RULES.md

# Business Rules Specification

Project: RK Steel Mill ERP

Version: 1.0

This document defines all business rules that govern the ERP system.

Business rules are the single source of truth for application behavior.

No business logic shall exist inside the Flutter UI.

All business rules must be implemented in the FastAPI Service Layer.

---

# General Rules

Business logic belongs only in Services.

Never implement calculations inside:

- Flutter Widgets
- Database Triggers
- SQL Queries
- Reports

All calculations must be deterministic.

---

# Authentication Rules

Only active users can login.

Users must belong to at least one role.

Inactive users cannot access the system.

Expired sessions must be rejected.

JWT tokens expire after configurable duration.

---

# Company Rules

Every transaction belongs to exactly one company.

Every transaction belongs to one financial year.

Financial year cannot change after posting.

---

# Branch Rules

If multi-branch is enabled:

Every transaction belongs to one branch.

Users may only access authorized branches.

---

# Master Data Rules

Masters cannot contain duplicate names.

Examples

Steel Name

Customer

Supplier

Ledger

Category

Unit

Bank

Tax

Duplicate entries are rejected.

---

# Steel Management Rules

Steel code must be unique.

Steel name must be unique.

Inactive steel cannot appear in transactions.

Changing steel information must not affect historical transactions.

---

# Customer Rules

Customer name cannot be blank.

Mobile number format must be validated.

Duplicate customer names should warn the user.

Customers with transactions cannot be permanently deleted.

Use soft delete only.

---

# Supplier Rules

Same rules as customers.

Suppliers with purchase history cannot be removed.

---

# Ledger Rules

Every customer has one ledger.

Every supplier has one ledger.

Ledger balances are calculated.

Never manually edit balances.

Balances come from ledger entries.

---

# Inventory Rules

Inventory is transaction-based.

Never directly edit stock quantities.

Stock is always derived from transactions.

Formula

Current Stock

=

Opening Stock

+

Purchases

+

Adjustments

+

Returns

-

Sales

-

Damage

-

Transfers

---

# Stock Validation

Stock cannot become negative.

Attempting to sell unavailable stock must fail.

System must display:

Available

Reserved

Allocated

Physical

Closing

Stock.

---

# Purchase Rules

Purchase requires

Supplier

Date

Invoice Number

At least one item.

Quantity > 0

Rate >= 0

Tax validated.

After purchase

Increase stock.

Create ledger entry.

Update reports.

---

# Sales Rules

Sale requires

Customer

Invoice

Date

Items

Quantity

Rate

Available stock.

Sale automatically

Reduces stock.

Creates ledger entry.

Updates reports.

Updates dashboard.

---

# Invoice Rules

Invoice numbers are unique.

Cannot reuse deleted invoice numbers.

Generated automatically unless manual numbering is enabled.

---

# Voucher Rules

Every voucher must balance.

Debit Total

=

Credit Total

Posting unbalanced voucher is prohibited.

---

# Payment Rules

Payment reduces payable balance.

Cannot exceed outstanding amount unless overpayment is allowed.

---

# Receipt Rules

Receipt reduces receivable balance.

Cannot exceed customer balance.

---

# Opening Balance Rules

Opening balance can only be entered once per financial year.

After posting, editing requires administrator permission.

---

# Stock Adjustment Rules

Adjustment requires

Reason

User

Date

Approval (optional)

Every adjustment creates stock transaction.

Never overwrite stock.

---

# Delete Rules

Master records

Soft delete.

Transactions

Never delete.

Cancellation only.

Historical integrity must always be preserved.

---

# Edit Rules

Posted transactions

Cannot be edited directly.

Require cancellation and recreation unless administrator override is enabled.

---

# Audit Rules

Log

Insert

Update

Delete

Login

Logout

Permissions

Configuration Changes

Store

Timestamp

User

Old Value

New Value

IP Address

---

# Report Rules

Reports are read-only.

Reports must never modify data.

Reports must match printed values.

Totals must equal transaction totals.

---

# Search Rules

Search must support

Partial matches.

Case-insensitive.

Fast response.

All master screens include instant search.

---

# Print Rules

Print layout must closely match legacy Excel.

Printed values must match reports.

Preview before printing.

Support PDF export.

---

# Excel Import Rules

Validate all imported rows.

Reject invalid data.

Generate import summary.

Generate error report.

No partial import without transaction safety.

---

# Financial Rules

Decimal precision

Currency

2 decimals

Weight

3 decimals

Quantity

3 decimals

Tax

2 decimals

Always round using standard commercial rounding.

---

# Permission Rules

Roles determine

View

Create

Edit

Delete

Print

Export

Import

Approve

Post

Cancel

Permissions are checked at the API layer.

---

# Notification Rules

Show success for completed operations.

Show warning before destructive actions.

Show error with actionable message.

Never expose internal exceptions to users.

---

# Performance Rules

Dashboard < 2 seconds

Search < 2 seconds

Reports < 3 seconds

Posting transactions must be atomic.

---

# Error Handling Rules

Validation errors return user-friendly messages.

Business rule violations prevent database commits.

Unexpected exceptions are logged and return generic messages.

---

# AI Implementation Rules

When implementing business logic:

1. Preserve all legacy Excel behavior.
2. Never simplify calculations without documentation.
3. Keep services small and testable.
4. Every business rule must have unit tests.
5. Document assumptions with TODOs rather than guessing.

---

# Acceptance Criteria

The business layer is complete when:

- All transaction workflows match the legacy application.
- Stock calculations are accurate.
- Ledger balances reconcile.
- Reports match transaction data.
- All business rules are enforced through the service layer.
- Automated tests verify critical calculations.

End of Business Rules Specification.