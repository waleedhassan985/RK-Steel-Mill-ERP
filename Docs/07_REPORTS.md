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