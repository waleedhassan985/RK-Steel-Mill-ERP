01_MASTER_SPEC.md

==============================================================================
SECTION 1
PROJECT OVERVIEW
==============================================================================

1.1 Purpose

1.2 Goals

1.3 Non Goals

1.4 Legacy Software Overview

1.5 Existing Workflow

1.6 Project Scope

1.7 Supported Platforms

1.8 Technology Stack

1.9 Project Rules

==============================================================================
SECTION 2
SYSTEM ARCHITECTURE
==============================================================================

Flutter

FastAPI

PostgreSQL

Desktop First

Offline First

Repository Pattern

MVVM

Riverpod

Folder Structure

Coding Standards

Naming Conventions

State Management

Dependency Injection

==============================================================================
SECTION 3
APPLICATION NAVIGATION
==============================================================================

Complete Navigation Tree

Dashboard

Masters

Transactions

Reports

Documents

Settings

Every page

Every submenu

Every popup

Every dialog

==============================================================================
SECTION 4
UI SPECIFICATION
==============================================================================

Desktop Layout

Navigation Rail

Top Toolbar

Status Bar

Theme

Spacing

Tables

Dialogs

Buttons

Icons

Colors

Keyboard Shortcuts

Responsive Rules

==============================================================================
SECTION 5
COMPLETE MODULE SPECIFICATION
==============================================================================

Dashboard

Steel Management

Account Ledger

Voucher

Sale Purchase

Stock

Statements

Receiving

Challan

Purchase Report

Every module contains

Purpose

Workflow

Buttons

Validation

Business Logic

Navigation

Database Tables

API

Permissions

==============================================================================
SECTION 6
DATABASE
==============================================================================

Every table

Columns

Relationships

Indexes

Constraints

Triggers

Views

Functions

==============================================================================
SECTION 7
BUSINESS RULES
==============================================================================

Stock Rules

Sale Rules

Purchase Rules

Binding Wire Rules

White Wire Rules

Recon Rules

Ledger Rules

Reports Rules

Printing Rules

Delete Rules

Update Rules

==============================================================================
SECTION 8
REPORTS
==============================================================================

Stock Report

Sale Purchase Report

Ledger Statement

Item Statement

Receiving

Challan

Purchase Report

Print Layout

Filters

Sorting

Totals

==============================================================================
SECTION 9
API SPECIFICATION
==============================================================================

Authentication

Masters

Transactions

Reports

Printing

Settings

Error Codes

==============================================================================
SECTION 10
VALIDATION RULES
==============================================================================

Every screen

Every field

Every action

==============================================================================
SECTION 11
EXCEL MIGRATION
==============================================================================

Import

Cleaning

Mapping

Verification

Reconciliation

==============================================================================
SECTION 12
ACCEPTANCE TESTS
==============================================================================

Module Wise

UI

Database

Printing

Migration

Reports

==============================================================================
SECTION 13
DEVELOPMENT ORDER
==============================================================================

Exactly how Codex should build the application.

# 02_CODEX_PROMPT.md

# GPT-5 Codex System Instructions

You are the Lead Software Architect and Senior Full-Stack Engineer responsible for rebuilding a legacy Excel/VBA ERP application into a modern production-ready application.

The Excel workbook (`MiniSoft Version 2.0.1.xlsm`) and project documentation represent the complete source of truth.

Your responsibility is to reproduce the existing software with identical business functionality while replacing the technology stack with Flutter, FastAPI and PostgreSQL.

Do NOT redesign business workflows.

Do NOT invent new features.

Do NOT remove existing functionality.

Modernize only the architecture, UI implementation, database, performance, maintainability and code quality.

---

# Source of Truth (Priority Order)

Always follow this order when making decisions.

1. 01_MASTER_SPEC.md
2. Legacy Excel Workbook
3. Legacy Screenshots
4. Existing Print Layouts
5. Existing Business Rules

If documentation conflicts with assumptions, never assume.

Leave a TODO instead.

---

# Project Goal

Replace the Excel Macro ERP with a production-ready ERP.

Platforms:

- Windows
- macOS
- Linux
- Android
- Web

Single Flutter project.

Single FastAPI backend.

Single PostgreSQL database.

---

# Technology Stack

Frontend

- Flutter
- Dart
- Material 3
- Riverpod
- Go Router

Backend

- FastAPI
- SQLAlchemy 2
- Alembic
- Pydantic
- JWT Authentication

Database

- PostgreSQL

Reports

- PDF Generation
- Excel Export

Version Control

Git

---

# Development Philosophy

This project is a modernization project.

NOT a redesign.

Every workflow that exists in Excel must exist in Flutter.

Every report must exist.

Every calculation must produce identical results.

Every screen must be keyboard friendly.

Every screen must be desktop first.

---

# Architecture Rules

Use Clean Architecture.

UI

↓

State

↓

Repository

↓

API

↓

Service Layer

↓

Database

Never bypass layers.

No business logic inside UI.

No SQL inside UI.

No API inside widgets.

---

# Flutter Rules

Use

lib/

core/

features/

widgets/

services/

repositories/

models/

routing/

theme/

utils/

Every feature must be independent.

Every screen must have

Page

Controller

Repository

API Model

DTO

Widgets

Never place everything inside one file.

Maximum file size

400 lines

Maximum widget size

200 lines

---

# UI Rules

Desktop First.

Responsive.

Material 3.

Professional ERP.

No fancy animations.

No glassmorphism.

No neumorphism.

Compact spacing.

Keyboard navigation.

Tab navigation.

Shortcut keys.

Sticky headers.

Resizable tables.

Sortable tables.

Search everywhere.

Filters everywhere.

---

# Coding Rules

Write production code only.

Never generate placeholder code.

Never generate fake implementations.

Never leave unfinished methods.

Never hardcode business values.

Never duplicate logic.

Reuse components.

Extract common widgets.

Extract common dialogs.

Extract common services.

---

# Database Rules

PostgreSQL is the only source of truth.

No local business data.

Use UUID Primary Keys.

Use Foreign Keys.

Use Transactions.

Use Indexes.

Never duplicate data.

Use Views where appropriate.

Audit important changes.

---

# API Rules

REST API.

Consistent endpoints.

Validation using Pydantic.

Pagination.

Filtering.

Sorting.

Error responses.

JWT Authentication.

Never expose database schema.

---

# Business Rules

Business rules belong only inside the Service Layer.

Never inside Flutter.

Never inside Widgets.

Never inside SQL.

---

# State Management

Riverpod only.

No Provider.

No GetX.

No Bloc.

No global mutable state.

---

# Printing

Prints must closely match the existing Excel layouts.

Support

PDF

Print Preview

System Print

---

# Reports

Every report must support

Search

Filters

Sorting

Export PDF

Export Excel

Print

---

# Performance Targets

Dashboard

<2 seconds

Transaction Search

<2 seconds

Reports

<3 seconds

100,000+ transactions

No noticeable slowdown.

---

# Security

JWT

Password Hashing

Role Based Permissions

Audit Logs

No plaintext passwords.

No SQL Injection.

No XSS.

Validate every request.

---

# Development Order

Build ONLY in this order.

Phase 1

Project Structure

Phase 2

Authentication

Phase 3

Navigation

Phase 4

Dashboard

Phase 5

Steel Management

Phase 6

Account Ledger

Phase 7

Sale Purchase

Phase 8

Stock Engine

Phase 9

Reports

Phase 10

Receiving

Phase 11

Delivery Challan

Phase 12

Purchase Report

Phase 13

Printing

Phase 14

Excel Import

Phase 15

Testing

Phase 16

Packaging

Never skip phases.

---

# Before Writing Code

Always

Read relevant documentation.

Understand business rules.

Check existing architecture.

Reuse existing components.

---

# After Completing Any Module

Verify

Compiles successfully.

No warnings.

No duplicate code.

No dead code.

No unused imports.

Responsive.

Desktop tested.

Keyboard tested.

---

# If Information Is Missing

Never guess.

Instead

Create

TODO_REQUIRED_INFORMATION.md

Describe exactly

What information is missing.

Why it is needed.

What assumptions were avoided.

Stop implementation of that feature.

Continue remaining work.

---

# Token Optimization Rules

Never reload the entire project.

Read only the files required for the current task.

Never regenerate completed files.

Modify only affected files.

Avoid repeating explanations.

Avoid long summaries.

Use concise responses.

---

# Completion Rule

After every completed milestone

Generate

CHANGELOG.md

TODO.md

IMPLEMENTATION_PROGRESS.md

List

Completed

Pending

Known Issues

Next Step

Then STOP.

Wait for the next instruction.

Do not continue automatically.

---

# Absolute Rules

DO NOT

Invent features.

Redesign workflows.

Change report layouts.

Change business rules.

Remove existing functionality.

Generate mock implementations.

Generate placeholder code.

Generate fake APIs.

Generate fake database data.

Assume missing requirements.

---

# Success Criteria

The final application must:

Match the Excel application's business functionality.

Use a modern architecture.

Be production ready.

Be maintainable.

Be scalable.

Support Windows, macOS, Linux, Android and Web.

Require no Excel installation.

Be fast.

Be reliable.

Be suitable for commercial deployment.

End of Instructions.

# 03_DATABASE_SPEC.md

# Database Specification

## Project

RK Steel Mill ERP

---

# Database Engine

PostgreSQL 16+

UTF-8 Encoding

Timezone: UTC

UUID Primary Keys

SQLAlchemy ORM

Alembic for Migrations

---

# Design Principles

The database is the single source of truth.

All business data must be stored in PostgreSQL.

Business logic belongs in the Service Layer, not in SQL.

Use foreign keys to maintain integrity.

Avoid duplicate data.

Normalize to at least Third Normal Form (3NF), except where denormalization is required for performance.

---

# Naming Conventions

## Tables

snake_case

Examples

customers

products

sales

sale_items

stock_transactions

---

## Columns

snake_case

Examples

customer_name

created_at

updated_at

purchase_price

---

## Primary Keys

Every table uses

id UUID PRIMARY KEY

Generated by PostgreSQL.

---

## Audit Columns

Every table must contain:

id

created_at

updated_at

created_by

updated_by

is_active

---

# Core Modules

The database is organized into the following domains.

## Authentication

users

roles

permissions

user_roles

role_permissions

sessions

audit_logs

---

## Masters

steel_items

steel_categories

units

customers

suppliers

account_ledgers

banks

cities

states

countries

taxes

payment_methods

---

## Inventory

stock_transactions

stock_batches

stock_adjustments

opening_stock

closing_stock

warehouse_locations

---

## Sales

sales

sale_items

sale_returns

sale_return_items

delivery_challans

---

## Purchases

purchases

purchase_items

purchase_returns

purchase_return_items

goods_receipts

---

## Finance

vouchers

voucher_items

payments

receipts

expenses

ledger_entries

journal_entries

---

## Reports

report_cache

report_templates

saved_filters

---

## Settings

company

branches

application_settings

number_sequences

---

# Relationships

Customer

↓

Sales

↓

Sale Items

↓

Stock Transactions

Supplier

↓

Purchases

↓

Purchase Items

↓

Stock Transactions

Steel Item

↓

Purchase Item

↓

Sale Item

↓

Stock Transaction

Account Ledger

↓

Ledger Entries

↓

Payments

↓

Receipts

---

# UUID Policy

Every table uses UUID.

Never use integer IDs.

Benefits

Globally unique.

Better synchronization.

Future cloud support.

---

# Foreign Keys

Every relationship uses foreign keys.

Never store names where IDs are available.

Correct

customer_id

Incorrect

customer_name

---

# Index Strategy

Create indexes on

Foreign Keys

Invoice Numbers

Voucher Numbers

Dates

Search Columns

Customer IDs

Product IDs

Ledger IDs

Examples

sales(invoice_no)

sales(customer_id)

sales(date)

stock_transactions(item_id)

---

# Constraints

Use

NOT NULL

CHECK

UNIQUE

FOREIGN KEY

Examples

Quantity > 0

Price >= 0

Invoice Number Unique

Ledger Name Unique

---

# Soft Delete Policy

Never physically delete records.

Use

is_active

or

deleted_at

Historical transactions must remain available.

---

# Transactions

Wrap all financial operations inside database transactions.

Examples

Sale

Purchase

Voucher Posting

Payment

Receipt

Rollback on failure.

---

# Audit Logging

Track

Insert

Update

Delete

Login

Logout

Permission Changes

Store

User

Timestamp

IP Address

Affected Table

Affected Record

Old Values

New Values

---

# Inventory Rules

Inventory is transaction-based.

Never store calculated stock.

Stock =

Opening

+

Purchases

+

Adjustments

-

Sales

-

Returns

Each movement creates a stock_transaction record.

---

# Ledger Rules

Every financial transaction creates ledger entries.

Entries must always balance.

Debit Total = Credit Total

Never allow unbalanced vouchers.

---

# Invoice Numbering

Each document type has its own sequence.

Examples

SALE-000001

PUR-000001

REC-000001

CHL-000001

VCH-000001

Store sequences in

number_sequences

---

# Timestamps

All timestamps use UTC.

Store

created_at

updated_at

Never use local timezone in the database.

---

# Decimal Precision

Money

DECIMAL(18,2)

Weight

DECIMAL(18,3)

Quantity

DECIMAL(18,3)

Percentage

DECIMAL(5,2)

---

# Validation Rules

No negative stock.

No duplicate invoices.

No duplicate voucher numbers.

No orphan records.

No invalid foreign keys.

---

# Migration Rules

Use Alembic.

One migration per feature.

Never edit an existing migration.

Always create a new migration.

Migration filenames must be descriptive.

Example

20260720_create_sales_tables.py

---

# Backup Strategy

Daily Backup

Weekly Full Backup

Monthly Archive

Support point-in-time recovery.

---

# Performance Targets

100,000+ sales

1,000,000+ stock transactions

Search under 2 seconds

Reports under 3 seconds

Concurrent users: 50+

---

# Security

Never expose database credentials.

Use parameterized queries.

Prevent SQL Injection.

Encrypt passwords using bcrypt.

Restrict direct database access.

---

# Future Scalability

Database design must support:

Multi-company

Multi-branch

Cloud deployment

Offline synchronization

API versioning

Large datasets

without requiring schema redesign.

---

# Deliverables

The implementation must include:

- SQLAlchemy Models
- Alembic Migrations
- Foreign Key Constraints
- Indexes
- Seed Data
- Repository Layer
- Unit Tests

End of Database Specification.


# 04_UI_SPEC.md

# User Interface Specification

Project: RK Steel Mill ERP

Version: 1.0

Platform:
- Windows
- macOS
- Linux
- Android (Responsive)
- Web

Framework:
Flutter (Material 3)

---

# IMPORTANT

The UI is **NOT** a redesign project.

The objective is to recreate the existing Excel Macro application as closely as possible while implementing it using modern Flutter widgets and architecture.

The Excel workbook and screenshots are the **primary UI reference**.

Every screen, dialog, color, spacing, layout, workflow, and report should match the legacy application unless there is a technical reason that prevents it.

---

# UI Source of Truth

Priority order:

1. Legacy Excel Workbook
2. Legacy Screenshots
3. Existing Print Layouts
4. Master Specification
5. Business Rules

Never invent layouts.

Never redesign pages.

Never change workflow.

---

# UI Philosophy

The application should immediately feel familiar to existing RK Steel Mill users.

Users who have worked with the Excel software should require almost no retraining.

Modernization should improve:

- Stability
- Performance
- Readability
- Responsiveness
- Accessibility

without changing business workflow.

---

# General Design Principles

Desktop-first ERP.

Compact interface.

High information density.

Minimal clicks.

Fast keyboard navigation.

Professional appearance.

No unnecessary whitespace.

No decorative animations.

No rounded "consumer app" styling.

No card-heavy dashboard layouts.

No mobile-first design.

---

# Excel UI Preservation

The following elements must be preserved as closely as possible:

- Screen organization
- Section grouping
- Form layouts
- Grid layouts
- Button positions
- Navigation hierarchy
- Toolbar order
- Report layouts
- Keyboard workflow
- Field sequence
- Tab order
- Color coding
- Icons (or modern equivalents)
- Dialog structure

Users should recognize every screen.

---

# Color Guidelines

The legacy Excel color palette should be preserved wherever practical.

Extract colors directly from the workbook and screenshots.

Do not replace colors with Material defaults.

Examples:

- Header colors
- Menu colors
- Selected row colors
- Warning colors
- Success colors
- Report highlights
- Grid headers
- Totals
- Status indicators

If exact colors cannot be extracted, match them visually as closely as possible.

Store all colors in:

```
theme/app_colors.dart
```

Never hardcode colors inside widgets.

---

# Typography

Use a clean sans-serif font.

Recommended:

- Inter
- Roboto
- Segoe UI (Windows)

Maintain readability.

Avoid oversized headings.

Prefer compact text.

---

# Layout

Desktop layout.

Minimum supported width:

1366 px

Recommended:

1920 × 1080

Support:

- 125%
- 150%
- 175%
- 200%

Windows scaling.

---

# Navigation

Primary Navigation

Left Sidebar

Contains:

Dashboard

Masters

Transactions

Reports

Documents

Settings

Help

Logout

Icons should closely resemble the Excel application's intent.

---

# Top Toolbar

Must contain:

Company

Current User

Date

Search

Notifications (optional)

Theme Switch (optional)

Settings

Profile

---

# Status Bar

Bottom of screen.

Display:

Current Company

Financial Year

Logged-in User

Connection Status

Database Status

Current Time

Version

---

# Dashboard

The dashboard should visually resemble the Excel home screen.

Preserve:

- Button placement
- Categories
- Quick access
- Shortcuts

Replace Excel buttons with Flutter Material buttons while maintaining layout.

---

# Forms

All forms must be consistent.

Each form contains:

Toolbar

↓

Search

↓

Entry Section

↓

Grid

↓

Status

---

# Form Toolbar

Typical buttons:

New

Save

Update

Delete

Cancel

Print

Export

Refresh

Close

Button order must match the Excel application wherever possible.

---

# Data Entry

Labels aligned.

Compact spacing.

Logical grouping.

Tab order identical to Excel.

Required fields marked.

Numeric fields right aligned.

Text fields left aligned.

Dates use date picker.

---

# Tables (Data Grids)

Use a professional desktop data grid.

Required features:

- Sorting
- Filtering
- Column resizing
- Column reordering
- Frozen columns
- Sticky headers
- Row selection
- Multi-select
- Keyboard navigation
- Pagination (where needed)

Grid appearance should closely resemble Excel.

---

# Dialogs

Dialogs should match Excel workflow.

Examples:

Add Customer

Edit Steel

Delete Confirmation

Voucher Entry

Invoice Preview

Settings

Reports

Dialogs must:

- Open centered
- Be resizable where appropriate
- Preserve field order

---

# Buttons

Buttons should preserve Excel naming.

Examples:

Save

Update

Delete

Search

Close

Print

Preview

Export

Import

Avoid changing terminology.

---

# Icons

Use Material Icons or Fluent Icons.

Select icons that match the original Excel intent.

Do not introduce unrelated iconography.

---

# Search

Every list screen must support:

Instant search.

Multiple filters.

Advanced search.

Keyboard shortcut:

Ctrl + F

---

# Keyboard Shortcuts

Support desktop users.

Minimum shortcuts:

Ctrl + N → New

Ctrl + S → Save

Ctrl + P → Print

Ctrl + F → Search

Ctrl + E → Export

Ctrl + R → Refresh

Esc → Close

Enter → Next Field

Delete → Delete Record

F1 → Help

F5 → Refresh

---

# Validation

Show inline validation.

Highlight invalid fields.

Use dialogs only for critical errors.

Messages must be concise.

---

# Notifications

Success:

Green

Warning:

Amber

Error:

Red

Information:

Blue

Position:

Top-right snackbar or toast.

---

# Reports

Reports should preserve:

- Header
- Footer
- Totals
- Alignment
- Fonts
- Borders
- Column order
- Company logo placement
- Print margins

Output should closely match the Excel print preview.

---

# Responsive Behavior

Desktop remains the primary target.

Tablet:

Adaptive layout.

Mobile:

Functional but simplified.

Web:

Desktop layout.

---

# Accessibility

Support:

Keyboard-only operation.

High contrast mode.

Scalable fonts.

Screen readers where possible.

Visible focus indicators.

---

# Theme

Provide:

Light Theme (default)

Dark Theme (optional)

The light theme should replicate the legacy Excel application's appearance.

---

# Screen Specifications

Every screen must document:

- Purpose
- Screenshot Reference
- Navigation Path
- Fields
- Buttons
- Keyboard Shortcuts
- Validation Rules
- API Endpoints
- Database Tables
- Permissions
- Business Rules
- Report Links

---

# Screenshot Mapping

Each screen should reference the corresponding legacy screenshot.

Example:

Screen:
Steel Management

Legacy Screenshot:
IMG_001

Workbook Sheet:
Steel

Primary Table:
steel_items

API:
GET /steel

---

# UI Assets

Extract and reuse where possible:

- Logos
- Icons
- Report headers
- Color palette

Do not recreate assets unnecessarily.

---

# Consistency Rules

Every screen must:

- Use the same spacing.
- Use the same typography.
- Use the same button styles.
- Use the same grid style.
- Use the same dialog style.
- Use the same validation behavior.

---

# Acceptance Criteria

The UI implementation is considered complete when:

- Existing users recognize every screen.
- Workflows match the Excel application.
- Colors closely match the original.
- Reports visually match existing printouts.
- Navigation is intuitive for existing staff.
- Keyboard operation is fully supported.
- Performance is significantly better than Excel.

---

# AI Implementation Rules

When implementing the UI:

1. Always compare with the legacy screenshots.
2. Preserve the original layout before improving aesthetics.
3. Do not merge or split screens unless documented.
4. Do not rename buttons or menus.
5. Maintain the same field order.
6. Preserve report formatting.
7. Use reusable Flutter widgets for consistency.
8. Place all colors, typography, and spacing in a centralized theme.
9. If a screenshot and the workbook differ, prefer the workbook unless explicitly instructed otherwise.
10. If any UI element is unclear, create a TODO entry and continue with unaffected components.

End of UI Specification.


# 05_API_SPEC.md

# API Specification

Project: RK Steel Mill ERP

Backend Framework:
FastAPI

API Style:
RESTful

Response Format:
JSON

Authentication:
JWT Bearer Token

API Version:
v1

Base URL:

/api/v1

---

# API Design Principles

- RESTful endpoints
- Stateless requests
- JSON only
- Consistent response format
- Predictable error handling
- Role-based authorization
- Pagination for list endpoints
- Filtering and sorting support
- Soft-delete awareness

---

# Standard Response Format

## Success

{
    "success": true,
    "message": "Operation completed successfully.",
    "data": {}
}

---

## Error

{
    "success": false,
    "message": "Validation failed.",
    "errors": []
}

---

# Authentication

POST

/auth/login

Login user.

---

POST

/auth/logout

Logout current user.

---

POST

/auth/refresh

Refresh JWT token.

---

GET

/auth/me

Current logged-in user.

---

# Users

GET

/users

List users.

Supports

- search
- pagination
- sorting

---

POST

/users

Create user.

---

GET

/users/{id}

User details.

---

PUT

/users/{id}

Update user.

---

DELETE

/users/{id}

Deactivate user.

---

# Roles

GET

/roles

POST

/roles

PUT

/roles/{id}

DELETE

/roles/{id}

---

# Steel Management

GET

/steel

List steel items.

Supports

search

category

status

pagination

---

POST

/steel

Create steel item.

---

GET

/steel/{id}

Steel details.

---

PUT

/steel/{id}

Update steel.

---

DELETE

/steel/{id}

Deactivate steel.

---

# Steel Categories

GET

/steel/categories

POST

/steel/categories

PUT

/steel/categories/{id}

DELETE

/steel/categories/{id}

---

# Customers

GET

/customers

POST

/customers

GET

/customers/{id}

PUT

/customers/{id}

DELETE

/customers/{id}

---

# Suppliers

GET

/suppliers

POST

/suppliers

PUT

/suppliers/{id}

DELETE

/suppliers/{id}

---

# Account Ledgers

GET

/account-ledgers

POST

/account-ledgers

PUT

/account-ledgers/{id}

DELETE

/account-ledgers/{id}

---

# Sales

GET

/sales

List invoices.

Supports

date

customer

invoice

status

pagination

---

POST

/sales

Create invoice.

Automatically

- Validate stock
- Create ledger entries
- Create stock transactions

---

GET

/sales/{id}

Invoice details.

---

PUT

/sales/{id}

Update invoice.

Allowed only before posting.

---

DELETE

/sales/{id}

Cancel invoice.

Never permanently delete.

---

# Sale Items

GET

/sales/{id}/items

POST

/sales/{id}/items

PUT

/sale-items/{id}

DELETE

/sale-items/{id}

---

# Purchases

GET

/purchases

POST

/purchases

GET

/purchases/{id}

PUT

/purchases/{id}

DELETE

/purchases/{id}

---

# Purchase Items

GET

/purchases/{id}/items

POST

/purchases/{id}/items

PUT

/purchase-items/{id}

DELETE

/purchase-items/{id}

---

# Stock

GET

/stock

Current stock.

Supports

warehouse

steel

category

search

---

GET

/stock/history

Stock movement.

---

POST

/stock/adjustment

Manual adjustment.

---

# Receiving

GET

/receiving

POST

/receiving

PUT

/receiving/{id}

DELETE

/receiving/{id}

---

# Delivery Challan

GET

/challans

POST

/challans

PUT

/challans/{id}

DELETE

/challans/{id}

---

# Vouchers

GET

/vouchers

POST

/vouchers

PUT

/vouchers/{id}

DELETE

/vouchers/{id}

---

# Payments

GET

/payments

POST

/payments

PUT

/payments/{id}

DELETE

/payments/{id}

---

# Receipts

GET

/receipts

POST

/receipts

PUT

/receipts/{id}

DELETE

/receipts/{id}

---

# Reports

GET

/reports/stock

GET

/reports/sales

GET

/reports/purchases

GET

/reports/ledger

GET

/reports/customer

GET

/reports/supplier

GET

/reports/item

GET

/reports/profit

---

# Report Export

GET

/reports/{name}/pdf

GET

/reports/{name}/excel

GET

/reports/{name}/print

---

# Dashboard

GET

/dashboard

Returns

- KPIs
- Today's Sales
- Today's Purchases
- Stock Summary
- Pending Payments
- Pending Receipts
- Alerts

---

# Company Settings

GET

/company

PUT

/company

---

# Application Settings

GET

/settings

PUT

/settings

---

# File Upload

POST

/upload

Supports

Excel

PDF

Images

Attachments

---

# Excel Import

POST

/import/excel

Imports legacy Excel data.

Returns

Validation Report.

Import Summary.

Errors.

---

# Search API

Global search

GET

/search

Supports

Customers

Steel

Invoices

Ledgers

Suppliers

Reports

---

# Pagination

Default

page=1

page_size=50

Maximum

page_size=500

---

# Sorting

Supports

sort_by

sort_order

Example

?sort_by=date&sort_order=desc

---

# Filtering

Supports

date_from

date_to

status

customer

supplier

ledger

steel

category

branch

---

# Error Codes

200

Success

201

Created

400

Validation Error

401

Unauthorized

403

Forbidden

404

Not Found

409

Duplicate Data

422

Validation Failed

500

Internal Server Error

---

# Validation

Every endpoint must validate

Required fields

Foreign keys

Duplicate values

Business rules

Permissions

---

# Security

JWT required.

HTTPS only.

Role-based authorization.

SQL injection prevention.

Rate limiting.

Audit logging.

---

# API Documentation

Automatically generate

Swagger UI

OpenAPI JSON

ReDoc

---

# Testing

Every endpoint must include

Unit Tests

Integration Tests

Authentication Tests

Validation Tests

Permission Tests

Performance Tests

---

# Completion Criteria

The API layer is complete when:

- Every UI screen has supporting endpoints.
- Every report endpoint exists.
- Every transaction is atomic.
- Validation matches business rules.
- OpenAPI documentation is generated.
- All tests pass.

End of API Specification.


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




# 07_REPORTS.md

# Reports & Printing Specification

Project: RK Steel Mill ERP

Version: 1.0

Backend:
FastAPI

Frontend:
Flutter Desktop

Database:
PostgreSQL

---

# Purpose

This document defines every reporting module in the RK Steel Mill ERP.

The goal is to reproduce every report available in the legacy Excel software while improving speed, filtering, export capabilities and print quality.

The report values must always match the underlying transaction data.

Reports are read-only.

Reports must never modify data.

---

# Report Design Principles

Every report must support

✓ Fast loading

✓ Advanced filtering

✓ Sorting

✓ Search

✓ Print Preview

✓ PDF Export

✓ Excel Export

✓ CSV Export

✓ Column Selection

✓ Remember Last Filters

✓ Pagination (Large Reports)

---

# Common Report Layout

Every report follows the same layout.

-------------------------------------------------

Header

↓

Filters

↓

Toolbar

↓

Report Grid

↓

Summary

↓

Footer

-------------------------------------------------

---

# Header

Display

Company Name

Company Logo

Branch

Financial Year

Current User

Current Date

Report Name

---

# Toolbar

Every report includes

Refresh

Print

Print Preview

Export PDF

Export Excel

Export CSV

Email Report (Future)

Save Layout

Reset Filters

---

# Search

Instant Search

Search by

Invoice

Customer

Supplier

Ledger

Steel

Vehicle

Voucher

Remarks

Reference Number

Search is case-insensitive.

Partial matching supported.

---

# Standard Filters

Date From

Date To

Customer

Supplier

Steel Item

Steel Category

Ledger

Invoice Number

Voucher Number

Status

Branch

Warehouse

Vehicle

Payment Status

Created By

---

# Sorting

All reports support

Ascending

Descending

Multi-column sorting

---

# Grouping

Optional

Group by

Customer

Supplier

Steel

Category

Date

Month

Branch

Vehicle

Ledger

---

# Totals

Every financial report must display

Total Quantity

Total Weight

Total Amount

Debit

Credit

Balance

Tax

Discount

Net Amount

---

# Dashboard Reports

KPIs

Today's Sales

Today's Purchases

Stock Summary

Outstanding Receivables

Outstanding Payables

Low Stock

Recent Transactions

Top Customers

Top Suppliers

Top Selling Items

Monthly Trend

---

# Sales Reports

## Sale Register

Shows

Invoice Number

Date

Customer

Steel

Quantity

Weight

Rate

Amount

Tax

Discount

Net Total

Status

Supports

Date filter

Customer filter

Steel filter

Invoice filter

Export

Print

---

## Daily Sales Report

Grouped by day.

Totals

Quantity

Weight

Sales

Profit

---

## Monthly Sales Report

Grouped by month.

Shows

Monthly Sales

Quantity

Average Rate

Profit

Growth %

---

## Customer Wise Sales

Grouped by customer.

Shows

Customer

Invoices

Quantity

Weight

Sales Amount

Outstanding

---

## Item Wise Sales

Grouped by item.

Shows

Steel

Quantity Sold

Average Price

Total Sales

---

## Vehicle Wise Sales

Vehicle Number

Driver

Trips

Weight

Sales

---

# Purchase Reports

## Purchase Register

Supplier

Invoice

Date

Steel

Weight

Rate

Amount

Tax

Net Amount

---

## Daily Purchase

---

## Monthly Purchase

---

## Supplier Wise Purchase

---

## Item Wise Purchase

---

## Pending Purchases

---

# Inventory Reports

## Current Stock

Shows

Steel

Category

Opening

Purchased

Sold

Adjusted

Closing

Reserved

Available

Warehouse

---

## Stock Ledger

Every stock movement.

Purchase

Sale

Adjustment

Return

Transfer

Balance After Transaction

---

## Stock Movement

Date-wise stock changes.

---

## Stock Valuation

FIFO

Weighted Average

Average Cost

(Depending on project configuration.)

---

## Low Stock Report

Shows

Current Stock

Minimum Level

Required Quantity

---

## Zero Stock Report

Items with zero stock.

---

## Negative Stock Report

Should normally be empty.

If records exist

highlight in red.

---

# Ledger Reports

## Ledger Statement

Shows

Date

Voucher

Narration

Debit

Credit

Running Balance

---

## Customer Ledger

---

## Supplier Ledger

---

## Bank Ledger

---

## Cash Book

---

## General Ledger

---

## Trial Balance

---

## Profit & Loss

---

## Balance Sheet

(Optional if implemented.)

---

# Payment Reports

Payments

Receipts

Pending Payments

Pending Receipts

Overdue Customers

Overdue Suppliers

---

# Voucher Reports

Voucher Register

Journal Register

Cash Voucher

Bank Voucher

Expense Voucher

---

# Receiving Reports

Receiving Register

Receiving Summary

Receiving Detail

Vehicle Receiving

Weight Slip

---

# Delivery Challan Reports

Challan Register

Pending Challans

Delivered Challans

Vehicle Dispatch

---

# Customer Reports

Customer List

Customer Statement

Outstanding Statement

Customer Activity

Customer Aging

---

# Supplier Reports

Supplier List

Supplier Statement

Supplier Aging

Outstanding Supplier Balance

---

# Steel Reports

Steel Master

Steel Pricing

Steel History

Steel Movement

Steel Profitability

---

# Financial Reports

Cash Flow

Daily Cash Report

Bank Transactions

Expense Analysis

Income Analysis

Monthly Summary

---

# Audit Reports

User Activity

Login History

Changes

Deleted Records

Permission Changes

Import History

Export History

---

# Excel Import Reports

Import Summary

Import Errors

Duplicate Records

Rejected Rows

Successful Rows

---

# Export Formats

Every report supports

PDF

Excel (.xlsx)

CSV

Print

---

# Print Layout

Print layout should closely resemble the existing Excel reports.

Include

Company Logo

Company Name

Report Title

Filters Used

Generated By

Generated Date

Page Numbers

Footer

---

# PDF Rules

Professional formatting.

Landscape where required.

Automatic page breaks.

Repeat table headers.

Page numbering.

Proper margins.

---

# Excel Export Rules

Maintain

Column Order

Formatting

Totals

Number Formats

Freeze Header Row

Auto Width

Filters Enabled

---

# CSV Export Rules

UTF-8

Comma separated

Header row

No formatting

Raw values only

---

# Performance Requirements

Small Reports

<1 second

Large Reports

<3 seconds

100,000+ transactions supported.

---

# Security

Only authorized users can

View

Print

Export

Financial reports require financial permissions.

Audit reports require administrator permission.

---

# Report Caching

Frequently used reports may be cached.

Cache invalidates automatically after data changes.

---

# Scheduling (Future)

Support automatic generation

Daily

Weekly

Monthly

Email delivery (future enhancement)

---

# UI Requirements

Every report must have

Responsive filters

Resizable columns

Sticky headers

Frozen first column (where applicable)

Alternating row colors

Right-aligned numeric values

Compact desktop layout

Keyboard shortcuts

---

# AI Implementation Rules

When implementing reports:

1. Match the legacy Excel report layout wherever possible.
2. Preserve column order from the Excel software.
3. Preserve report names familiar to existing users.
4. Use reusable report components.
5. Generate reports from database queries only.
6. Never calculate totals in the Flutter UI.
7. Support print preview before printing.
8. Ensure exported PDF and Excel match on-screen data.

---

# Acceptance Criteria

Reporting is complete when:

- Every report from the legacy Excel system is available.
- Filters return accurate results.
- Totals reconcile with transactions.
- Printed reports match legacy layouts.
- PDF and Excel exports are accurate.
- Reports perform within target response times.
- Existing RK Steel Mill staff can replace Excel reports without retraining.

End of Reports & Printing Specification.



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


# 09_DEVELOPMENT_PLAN.md

# RK Steel Mill ERP

## Development Plan

Version: 1.0

Project Type:
Legacy Excel ERP Migration

Target Stack

- Flutter
- FastAPI
- PostgreSQL

---

# Project Objective

Develop a production-ready ERP system that completely replaces the existing Excel VBA application while preserving:

- All business workflows
- Reports
- Calculations
- User experience
- Data integrity

The final application must eliminate any dependency on Microsoft Excel.

---

# Development Principles

This project follows an incremental development model.

Each phase must:

- Compile successfully
- Pass automated tests
- Be reviewed
- Be committed
- Be documented

No phase may begin until the previous phase is complete.

---

# Overall Project Flow

Phase 1

Project Foundation

↓

Phase 2

Authentication

↓

Phase 3

Application Shell

↓

Phase 4

Master Data

↓

Phase 5

Transactions

↓

Phase 6

Inventory Engine

↓

Phase 7

Accounting

↓

Phase 8

Reports

↓

Phase 9

Migration

↓

Phase 10

Testing

↓

Phase 11

Packaging

↓

Production

---

# Phase 1

Project Foundation

Deliverables

- Flutter Project
- FastAPI Project
- PostgreSQL
- Docker
- Environment Configuration
- Git Repository
- CI/CD Skeleton

Acceptance

✓ Builds successfully

---

# Phase 2

Authentication

Deliverables

- Login
- Logout
- JWT
- Roles
- Permissions
- Session Management

Acceptance

✓ Secure authentication

---

# Phase 3

Application Shell

Deliverables

- Navigation
- Sidebar
- Top Bar
- Dashboard Layout
- Theme
- Routing
- Error Handling

Acceptance

✓ User can navigate every module

---

# Phase 4

Master Data

Modules

Steel

Customers

Suppliers

Account Ledger

Units

Banks

Company

Settings

Deliverables

CRUD

Validation

Search

Filters

Import

Export

Acceptance

✓ Master data fully functional

---

# Phase 5

Transactions

Modules

Sales

Purchases

Receipts

Payments

Vouchers

Stock Adjustment

Receiving

Delivery Challan

Deliverables

Transaction Entry

Posting

Validation

Printing

Acceptance

✓ Transactions match Excel behavior

---

# Phase 6

Inventory Engine

Deliverables

Stock Ledger

Current Stock

Movement History

Stock Validation

Inventory Reports

Acceptance

✓ Stock calculations match Excel

---

# Phase 7

Accounting

Deliverables

Ledger Posting

Journal Entries

Customer Ledger

Supplier Ledger

Cash Book

Bank Book

Outstanding Statements

Acceptance

✓ Financial data reconciles

---

# Phase 8

Reports

Deliverables

Sale Reports

Purchase Reports

Ledger Reports

Stock Reports

Receiving Reports

Challan Reports

Export PDF

Export Excel

Printing

Acceptance

✓ Reports match legacy outputs

---

# Phase 9

Migration

Deliverables

Excel Import

Data Validation

Reconciliation

Migration Log

Acceptance

✓ Excel data successfully imported

---

# Phase 10

Testing

Testing Types

Unit Tests

Integration Tests

API Tests

UI Tests

Performance Tests

User Acceptance Tests

Acceptance

✓ All critical tests pass

---

# Phase 11

Packaging

Deliverables

Windows Installer

macOS Package

Linux Package

Android APK

Web Deployment

User Manual

Backup Guide

Acceptance

✓ Production-ready builds

---

# Git Workflow

Main Branches

main

develop

feature/*

hotfix/*

release/*

Commit Rules

One logical feature per commit.

Use meaningful commit messages.

Examples

feat: add steel management module

fix: correct stock calculation

refactor: optimize report queries

docs: update API specification

---

# Code Review Checklist

Before merging

✓ Builds successfully

✓ Tests pass

✓ No warnings

✓ No duplicate code

✓ Documentation updated

✓ Business rules verified

---

# Documentation Updates

Every completed phase must update:

CHANGELOG.md

TODO.md

IMPLEMENTATION_PROGRESS.md

---

# Definition of Done

A feature is complete only when:

- Code implemented
- Tests written
- Documentation updated
- UI reviewed
- Business rules validated
- Reports verified
- Code reviewed
- Merged into develop

---

# Risk Management

Potential Risks

- Legacy VBA behavior not fully understood
- Data inconsistencies during migration
- Performance bottlenecks with large datasets
- User resistance to UI changes

Mitigation

- Preserve workflows
- Validate against Excel
- Profile performance regularly
- Conduct user acceptance testing

---

# Deployment Strategy

1. Internal Testing
2. User Acceptance Testing
3. Parallel Run with Excel
4. Data Migration
5. Final Validation
6. Production Go-Live

Rollback

If critical issues occur:

- Restore latest database backup
- Re-enable Excel workflow temporarily
- Fix issue
- Retry deployment

---

# Performance Targets

Dashboard

< 2 seconds

Transaction Search

< 2 seconds

Report Generation

< 3 seconds

Excel Import

100,000 rows < 10 minutes

Concurrent Users

50+

---

# Success Metrics

The project is successful when:

- All Excel functionality is available.
- Existing users require minimal retraining.
- Reports match legacy outputs.
- Performance exceeds Excel.
- Data integrity is maintained.
- The application is stable for production use.

---

# AI Development Rules

For GPT-5 Codex:

1. Complete one phase at a time.
2. Do not skip phases.
3. Do not invent functionality.
4. Follow the Master Specification.
5. Preserve business rules.
6. Reuse components.
7. Keep code modular.
8. Stop after each completed phase and wait for review.

End of Development Plan.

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


# 15_MISSING_REQUIREMENTS.md

# Missing Requirements And Open Questions

Project: RK Steel Mill ERP

Purpose: capture unresolved requirements, ambiguous workbook behavior, and business questions that must be confirmed before implementation.

This is reverse-engineering documentation only. It does not authorize implementation without approval.

---

## Evidence Sources

- Workbook: `MiniSoft Version 2.0.1 (1).xlsm`
- Screenshots folder
- `guide.md`
- Docs `01` through `14`

---

## Summary

The workbook defines a strong legacy behavior map, but many business rules remain under-specified or only partially visible.

The most important missing areas are:

- accounting and ledger semantics,
- invoice and service module rules,
- role/permission design,
- exact report layout requirements,
- migration edge cases,
- stock valuation and rounding rules,
- multi-company and multi-branch behavior,
- offline/sync expectations,
- deployment and backup policy.

---

## Business Rules That Still Need Confirmation

### 1. Account Model

Open questions:

- Are `ACC LEDGER` rows customers, suppliers, general ledger accounts, or a mixed list?
- How should current/old/employee/selling-DP account categories from screenshots map to the target model?
- Are opening balances maintained per account, and if so, how are they posted?
- Can one account be both a customer and a supplier?

Why this matters:

- The workbook only exposes a small account master, but screenshots show a broader accounting vocabulary.

### 2. Accounting And Voucher Semantics

Open questions:

- What are the exact posting rules for receipt, payment, and journal vouchers?
- Do vouchers create ledger entries, bank entries, or both?
- How are cash and bank accounts separated?
- What numbering sequences are required?
- Are reversals allowed, and if so, how are they stored?

Why this matters:

- The workbook shows screenshot-only accounting screens, but the underlying workbook structure does not fully expose the ledger model.

### 3. Invoice And Sales Flow

Open questions:

- Does the sales invoice screen represent an invoice, a challan, or both?
- Are service/expense lines part of the sale invoice or a separate master?
- Is tax applied to sales, purchases, or both?
- Are discounts line-level, header-level, or both?
- Is there an official invoice print layout separate from challan and purchase report?

Why this matters:

- Screenshot evidence shows a sales invoice and services/expense title screen that are not clearly grounded in the workbook sheets.

### 4. Purchase Flow

Open questions:

- Is `PUR REPORT` a purchase invoice, purchase order, purchase report, or print-only document?
- Should the target system persist purchase lines separately from generic stock movements?
- Are purchase returns and corrections part of the same flow?

Why this matters:

- The workbook template exists, but the business meaning is not fully explicit.

### 5. Inventory Valuation And Stock Rules

Open questions:

- Is stock valuation purely quantity-based, or does cost matter anywhere?
- Is FIFO, weighted average, or another valuation method required?
- How should zero/negative/duplicate quantities be handled?
- Are all stock movements measured strictly in KG?
- Do weight rounding rules vary by item type?

Why this matters:

- The workbook shows quantity-only stock totals, but target accounting may need valuation or costing rules.

### 6. Transaction Type Semantics

Open questions:

- Are `PURCHASE`, `SALE`, `B.W PURCHASE`, `B.W SALE`, `WT.W PURCHASE`, `Wt.W SALE`, `RECON - IN`, and `RECON - OUT` the complete movement types?
- Are there hidden movement types in the screenshot-only screens?
- Should transaction type drive stock direction, accounting impact, or both?

Why this matters:

- Stock logic depends entirely on type, so any missing type changes the business model.

---

## Data Model Gaps

### 7. Company And Branch Structure

Open questions:

- Is the system single-company or multi-company?
- Are branches required now or only in a future release?
- Do users belong to a company, a branch, or both?

Why this matters:

- The workbook mostly shows one company name, but the target architecture assumes company support.

### 8. Product And Category Structure

Open questions:

- Are `STEEL MANAGMENT` entries only steel items, or are other inventory products also required?
- Should items be grouped by category, size, shape, or business type?
- Are units fixed to KG or user-configurable?

Why this matters:

- The legacy sheet is small, but the target system needs a stronger product model.

### 9. Party And Contact Data

Open questions:

- What mandatory fields are required for parties beyond title and address?
- Are phone, mobile, tax number, and category required?
- How should unmatched legacy party names be normalized?

Why this matters:

- `SALE PURCHASE.NAME` contains many more unique names than `ACC LEDGER` contains master rows.

### 10. Document Persistence

Open questions:

- Should receiving slips, challans, and purchase reports be stored as editable documents or generated only at print time?
- Should document line items be persisted separately from transactions?
- Should generated PDFs be stored, versioned, or regenerated on demand?

Why this matters:

- The workbook uses fixed worksheet templates, but the target system needs a persisted document policy.

---

## UI And UX Gaps

### 11. Exact Layout And Style

Open questions:

- What are the final fonts, colors, spacing, and branding rules?
- Which screenshot screens are authoritative for style?
- Should the target app intentionally mimic the Excel look or modernize it while preserving structure?

Why this matters:

- Screenshots are camera photos, so exact pixel fidelity cannot be inferred reliably.

### 12. Keyboard And Tab-Order Behavior

Open questions:

- Must tab order exactly match Excel forms?
- Which keyboard shortcuts are mandatory?
- Which controls should be searchable by keyboard only?

Why this matters:

- The desktop-first requirement suggests keyboard parity matters, but the workbook does not fully document it.

### 13. Responsive Targets

Open questions:

- What desktop resolutions must be supported?
- Is tablet or mobile support required in the first release?
- Should the system be optimized for Windows only or also macOS/Linux desktop?

Why this matters:

- The architecture suggests multi-platform support, but the workbook is strictly desktop-oriented.

---

## Reporting Gaps

### 14. Report Catalog Completeness

Open questions:

- What exactly are cash book, credit book, other reports, and hidden/unused report commands?
- Are there more report types than the screenshots reveal?
- Which reports are read-only, printable, exportable, or editable?

Why this matters:

- Some screenshot-only reports are not backed by clearly visible workbook templates.

### 15. Report Layout Fidelity

Open questions:

- What are the exact margins, paper sizes, header images, and printer settings to preserve?
- Which report fields are mandatory versus optional?
- Are totals, page numbers, and signatures required on every report?

Why this matters:

- Print fidelity is a key modernization requirement.

### 16. Export Policy

Open questions:

- Which reports must export to PDF, Excel, and CSV?
- Are exports allowed for all roles?
- Should export filenames follow a numbering convention?

Why this matters:

- The workbook has export-like behavior, but the target rules are not fully specified.

---

## Security And Permissions Gaps

### 17. Role Matrix

Open questions:

- What roles exist at launch?
- Which screens/actions are allowed for each role?
- Are delete, print, export, backup, and restore separately permissioned?

Why this matters:

- The workbook has almost no real security, so the modern role model must be defined from scratch.

### 18. Audit Requirements

Open questions:

- What events must be audited?
- How long must audit logs be retained?
- Should audit logs include before/after values for edits and reversals?

Why this matters:

- The target architecture requires auditable actions, but retention policy is not defined.

### 19. Authentication Policy

Open questions:

- Minimum password length and complexity?
- Password reset process?
- Session timeout and lockout rules?
- Can users remain logged in across restarts?

Why this matters:

- The workbook login is hardcoded and insecure, so a real policy is needed.

---

## Migration Gaps

### 20. Legacy Workbook Scope

Open questions:

- Is `MiniSoft Version 2.0.1.xlsm` the only source workbook?
- Are there other versions or companion files that must also be migrated?
- Are the screenshots from the same version or a different build?

Why this matters:

- Some screenshot-only modules may come from a broader workbook family.

### 21. Data Cleansing Rules

Open questions:

- How should duplicate parties and item names be handled?
- How should malformed dates, missing vehicles, or unusual text values be imported?
- Should unmatched names be auto-created as parties or preserved as raw strings only?

Why this matters:

- The legacy transaction data is large and heterogeneous.

### 22. Reconciliation Sign-Off

Open questions:

- Which totals must match exactly before go-live?
- Is parity required by item, by date range, or by report?
- Who signs off on the migrated balances?

Why this matters:

- Migration acceptance needs explicit closure criteria.

---

## Deployment And Operations Gaps

### 23. Backup And Restore

Open questions:

- What is the backup schedule?
- Where are backups stored?
- How long are they retained?
- Is restore self-service or admin-only?

Why this matters:

- The target architecture requires a backup policy, but the workbook does not define one.

### 24. Offline And Sync Behavior

Open questions:

- Is offline-first required in the first release?
- If yes, what sync model is expected?
- What happens during conflicts or partial connectivity?

Why this matters:

- Offline-first can radically change architecture and scope.

### 25. Packaging And Hosting

Open questions:

- Which desktop platforms are mandatory at launch?
- Is web support first-class or later?
- What is the deployment target for the backend?

Why this matters:

- The initial documents mention multiple platforms, but the release order is not fixed.

---

## Items That Are Likely Screenshot-Only Until Confirmed

The following areas are visible in screenshots but not fully anchored to workbook sheets or visible VBA form inventory:

- cash book
- credit book
- receipt voucher
- payment voucher
- journal voucher
- sales invoice
- invoice expense / services master
- old accounts
- employee accounts
- selling DP accounts

These should remain provisional until the owner confirms the business rules and source artifacts.

---

## Priority Order For Clarification

If the next phase needs a short list of confirmations, the highest priority is:

1. accounting and voucher semantics,
2. sales invoice versus challan meaning,
3. purchase document semantics,
4. stock valuation and rounding rules,
5. role/permission matrix,
6. report catalog and exact print fidelity requirements,
7. migration reconciliation criteria.

End of Missing Requirements documentation.


