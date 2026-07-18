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