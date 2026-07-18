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
