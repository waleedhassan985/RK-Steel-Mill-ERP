# TODO List - RK Steel Mill ERP

## Priority: CRITICAL (Blocking)

### Database
- [x] Apply Alembic migration for Phase 5 tables (account_ledgers, financial_documents, stock_transactions, ledger_entries) — applied 2026-07-17
- [x] Apply Alembic migration for Phase 6 tables (`stock_ledger`, plus `steel_items.reorder_level`/`economic_order_qty`/`lead_time_days`) — applied 2026-07-17
- [x] Apply Alembic migration for Phase 7 tables (`account_ledgers.parent_account_id`, `financial_documents.payment_method`) — applied 2026-07-17
- [ ] Validate PostgreSQL indexes and constraints
- [ ] Backup production database before migration

### Phase 6: Inventory Engine (DONE 2026-07-17)
- [ ] Confirm inventory valuation method (FIFO/WAC/Average Cost) — deferred (Phase 6B); needs stakeholder confirmation, see `PHASE_6_PLAN.md` module 5
- [x] Design stock aging reports (`GET /inventory/stock-aging`, Aging Summary widget)
- [x] Implement stock reconciliation logic (Physical Count → variance → auto-posted adjustment)
- [x] Build inventory movement analysis (`GET /inventory/movement-analysis`, `/movement-series`, Stock Analysis page)
- [x] Implement reorder point alerts (`reorder_level` on SteelItem, current-stock status HEALTHY/LOW/CRITICAL)
- [x] Stock Ledger snapshot table + on-demand generation endpoint
- [x] Velocity ranking (fastest/slowest movers)
- [ ] Automatic PO suggestion / purchase requisition creation — deferred (Phase 6B, per plan)

### Phase 7: Accounting (DONE 2026-07-17)
- [x] Confirm chart of accounts structure — `AccountLedger.category` (free-text: customer/supplier/employee/old_account/other) + `parent_account_id` for sub-accounts
- [x] Define posting rules for edge cases — voucher debit=credit enforcement, receipt/payment overpayment cap, opening balance immutability (all previously undocumented gaps, now fixed per `06_BUSINESS_RULES.md`)
- [x] Implement trial balance calculation (`GET /accounting/trial-balance`)
- [x] Build ledger reconciliation tools (`GET /accounting/reconciliation`, system-wide debit=credit check)
- [x] Customer/supplier ledger statements (`GET /accounting/ledger-statement/{account_id}`)
- [x] Cash book / bank book / credit book
- [x] Outstanding receivables/payables (`GET /accounting/receivables`, `/payables`)

---

## Priority: HIGH (Next)

### Phase 5 - Transaction Entry Forms (DONE 2026-07-17)
- [x] Design sales entry form (customer picker, line editor, quantity/rate validation)
- [x] Design purchase entry form
- [x] Design receipt entry form (amount field, date selection)
- [x] Design payment entry form
- [x] Design voucher entry form (debit/credit lines)
- [x] Implement line item editor widget (reusable — `ItemLineEditor`)
- [x] Add date picker integration
- [x] Add customer/supplier/account-ledger search/autocomplete (`PartyPickerField`)

### Phase 5 - Transaction Management (DONE 2026-07-17)
- [x] Implement transaction cancellation workflow (reverses stock + ledger postings, not just a status flag)
- [x] Add transaction edit capability (posted transactions are blocked per business rules; cancel + recreate instead)
- [x] Implement transaction filtering (by date range, party/document-no search, item)
- [x] Add transaction search
- [x] Build transaction detail view
- [ ] Implement approval workflow (deferred — not specified; no stakeholder-confirmed requirement)

### Phase 5 - Stock Adjustment (DONE 2026-07-17)
- [x] Design stock adjustment form (item picker, in/out direction, reason)
- [x] Link stock adjustment to inventory page
- [x] Implement reason field validation
- [x] Add adjustment history tracking (`GET /stock/adjustments`)

### Phase 5 - Known Gaps (not built this session — out of TODO's original checklist)
- [ ] Delivery Challan / Receiving entry forms and print output (fixed legacy templates; deferred alongside Phase 8 printing)
- [ ] Printing / PDF export for any transaction type (tracked under Phase 8 - Reports)

---

## Priority: MEDIUM (Phase 8+)

### Phase 8 - Reports (DONE 2026-07-17)
- [x] Design sale report (date range, customer, item filters) — `GET /reports/sales`, also grouped by day/month/party/item/vehicle
- [x] Design purchase report — `GET /reports/purchases`, same grouping options
- [x] Design stock report (current, aging, movement) — `GET /reports/stock` (all/low/zero/negative); aging/movement already existed from Phase 6
- [x] Design ledger statement (customer/supplier/account) — already built in Phase 7, reused
- [x] Implement PDF export (used `pdf` + `printing`, not `flutter_printing` which isn't a real package name — `printing` is the actual pub.dev package)
- [x] Implement Excel export (`excel` package + `file_saver` for cross-platform save)
- [x] Add print preview — comes free from `Printing.layoutPdf()`
- [ ] Implement column selection/reordering — deferred, minor UX polish
- [ ] Add filter persistence (localStorage) — deferred, minor UX polish

### Phase 8 - Printing (DEFERRED — needs stakeholder-approved legacy layouts)
- [ ] Design delivery challan print format
- [ ] Design purchase report print format
- [ ] Design receiving slip print format
- [ ] Implement print margins and pagination
- [ ] Test print fidelity on Windows/macOS

These three need pixel-accurate recreation of the legacy fixed templates.
`Docs/10_SCREEN_MAPPING.md` explicitly says its screenshot evidence "does not
authorize implementation without approval" — building guessed layouts here
would likely mean redoing them once the real templates are confirmed. The
Challan/Receiving/Purchase-Report transaction entry UI is also still
deferred from Phase 5 for the same reason.

### Phase 9 - Migration (DONE 2026-07-18 — committed to live DB, independently verified)
- [x] Analyze MiniSoft Excel workbook structure — verified directly: 6,655 rows, 28 duplicate SrNOs, 8/8 items match, 23 accounts vs 1,871 party names
- [x] Map Excel sheets to database tables — `STEEL MANAGMENT`→`steel_items`, `ACC LEDGER`→`account_ledgers`, `SALE PURCHASE`→`stock_transactions`
- [x] Design Excel import job processor — `MigrationService`, dry-run by default, idempotent re-runs
- [x] Implement data validation rules — rejects bad date/item/weight/type; zero-weight rows kept (real history)
- [x] Build reconciliation checklist — computed closing stock vs. workbook `STOCK` sheet, all 8 items match exactly
- [ ] Create rollback procedures — currently "restore from backup," not an automated undo (see IMPLEMENTATION_PROGRESS.md)
- [x] Document migration steps — see IMPLEMENTATION_PROGRESS.md Phase 9 section

**Not done:** ledger/financial postings for the 6,655 historical rows (would require
guessing customer/supplier for 1,871 distinct party names against only 23 known
accounts — `guide.md` explicitly flags this as needing business validation, not
a technical gap). Stock movement history only for now.

### Phase 10 - Testing (DONE 2026-07-18, automated portion — UAT still needs stakeholders)
- [x] Write unit tests for all services (target: 80% coverage) — measured with `pytest-cov`: 94% (58 backend tests, up from 36)
- [x] Write integration tests for API endpoints — closed real gaps incl. the migration endpoint itself, which had never been tested via HTTP
- [x] Write Flutter widget tests — replaced 3 files that were `expect(true, true)` stubs with real tests; added coverage for 3 previously-untested pages (Reports/Migration/Stock Analysis); 18 real tests total, 0 stubs
- [x] Performance test with 100K transactions — stock_on_hand 7ms, stock_history 619ms, transaction search 76ms (SQLite; see IMPLEMENTATION_PROGRESS.md for the Postgres caveat)
- [x] Load test with 50+ concurrent users — smoke-tested; **found and fixed a real document-number race condition** (concurrent requests could generate the same document_no and 500 with a UNIQUE constraint error), not just a passing test
- [ ] User acceptance testing with stakeholders — genuinely needs your staff comparing against the legacy workbook; see the checklist in IMPLEMENTATION_PROGRESS.md Phase 10

### Phase 11 - Packaging
- [ ] Create Windows installer (MSI/Inno Setup)
- [ ] Create macOS package (DMG)
- [ ] Create Linux package (deb/rpm)
- [ ] Build Android APK
- [ ] Deploy web version
- [ ] Write user manual
- [ ] Create backup/restore guide

---

## Priority: LOW (Nice to Have)

### Performance Optimization
- [ ] Profile backend query performance
- [ ] Add database query caching (Redis)
- [ ] Implement pagination for large result sets
- [ ] Optimize stock calculation queries
- [ ] Add API response caching

### UI/UX Enhancements
- [ ] Add dark mode support
- [ ] Improve mobile responsiveness
- [ ] Add keyboard shortcuts
- [ ] Implement search history
- [ ] Add bulk operations (multi-select)

### Compliance & Security
- [ ] Add audit log viewers
- [ ] Implement data encryption (at rest)
- [ ] Add TLS/SSL enforcement
- [ ] Implement rate limiting
- [ ] Add CSRF protection

---

## Phase 5 Completion Checklist

✅ Backend Implementation
- ✅ Models created and migrated
- ✅ Services implemented
- ✅ APIs created
- ✅ Integration tests passing
- ✅ Stock posting working
- ✅ Ledger posting working

✅ Frontend Implementation
- ✅ Feature modules created
- ✅ Pages designed and functional (entry forms, filters, detail view, cancel — no longer stubs)
- ✅ Repositories implemented (auth token now attached to every request — was previously missing)
- ✅ Controllers wired
- ✅ Shell navigation integrated (hub no longer dead-ends on missing routes)
- ✅ `flutter analyze` clean (0 errors)

✅ Documentation
- ✅ IMPLEMENTATION_PROGRESS.md updated
- ✅ TODO.md updated (this file)
- ⏳ CHANGELOG.md not created yet

⏳ Deployment
- [ ] Database migration applied
- [ ] Manual testing on staging
- [ ] Code review completed
- [ ] Merged to develop branch

---

## Blocked By

- **Phase 6:** complete 2026-07-17, migration applied to Postgres ✅
- **Phase 7:** complete 2026-07-17, migration applied to Postgres ✅
- **Phase 8:** complete 2026-07-17 (reports + PDF/Excel export + print preview; legacy print templates deferred, see above)
- **Phase 9:** complete 2026-07-18, committed to live Postgres (6,655 stock movements, 8 steel items, 23 account ledgers), reconciliation verified independently via direct SQL
- **Phase 10:** automated testing complete 2026-07-18 (94% backend coverage, real widget tests, performance + concurrency verified, one real concurrency bug found and fixed) — UAT is the one remaining item and needs your stakeholders
- **Phase 11 starts after:** Phase 10 complete (automated portion) — ready to start

---

## Team Notes

- All Phase 5 code follows the architectural patterns from Phases 1-4
- Tests validate core business logic (stock posting, ledger posting)
- No breaking changes to existing APIs
- Database schema is backward-compatible
- Ready for PostgreSQL migration

---

**Last Updated:** 2026-07-17
**Status:** Phase 5 Complete - Awaiting Review & Approval
