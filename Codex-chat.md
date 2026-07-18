# Review docs before coding

> You are the lead software architect and senior full-stack engineer for this project.
>
> Read ALL documentation inside the docs folder before writing any code.
>
> Read them in this exact order:
>
> 01_MASTER_SPEC.md
>
> 02_CODEX_PROMPT.md
>
> 03_DATABASE_SPEC.md
>
> 04_UI_SPEC.md
>
> 05_API_SPEC.md
>
> 06_BUSINESS_RULES.md
>
> 07_REPORTS.md
>
> 08_MIGRATION.md
>
> 09_IMPLEMENTATION_PLAN.md
>
> Do not skip any document.
>
> Do not write any code until every document has been analyzed.
>
> After reading everything, produce ONLY the following:
>
> 1. Project understanding
> 2. Missing requirements
> 3. Risks
> 4. Folder structure
> 5. Development milestones
> 6. Database modules
> 7. Flutter modules
> 8. Backend modules
> 9. Estimated timeline
>
> Do NOT generate any code.
>
> Wait for my approval.

<details><summary>42 previous messages</summary>

> I’ll read the documentation in the order you specified and hold off on any code. I’ll keep the final output to only the nine sections you requested.
>
> <details><summary>Explored a list</summary>
>
> - Listed files in `Docs`
>
> </details>
>
> The Docs folder contains the nine files you listed. I’m starting with `01_MASTER_SPEC.md` now and will move through them one by one.
>
> <details><summary>Ran a command</summary>
>
> - Ran `wc -l Docs/01_MASTER_SPEC.md Docs/02_CODEX_PROMPT.md Docs/03_DATABASE_SPEC.md Docs/04_UI_SPEC.md Docs/05_API_SPEC.md Docs/06_BUSINESS_RULES.md Docs/07_REPORTS.md Docs/08_MIGRATION.md Docs/09_IMPLEMENTATION_PLAN.md`
>
> </details>
>
> `01_MASTER_SPEC.md` has 301 lines, so I’ll read it in two chunks to make sure nothing gets truncated.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/01_MASTER_SPEC.md`
>
> </details>
>
> The master spec is structured as a high-level map of the full system: architecture, navigation, UI, modules, database, APIs, reports, migration, and delivery standards. Continuing through the remaining sections now.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/01_MASTER_SPEC.md`
>
> </details>
>
> `01_MASTER_SPEC.md` is complete. I’m moving to `02_CODEX_PROMPT.md`, which looks like the implementation charter for how the system should be built.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/02_CODEX_PROMPT.md`
>
> </details>
>
> `02_CODEX_PROMPT.md` sets strong boundaries: modernize the tech, preserve the Excel/VBA workflows and calculations, and keep business logic out of UI. I’m continuing through its backend, migration, testing, and delivery rules.
>
> <details><summary>Explored 2 files</summary>
>
> - Read `./Docs/02_CODEX_PROMPT.md`
> - Read `./Docs/02_CODEX_PROMPT.md`
>
> </details>
>
> `02_CODEX_PROMPT.md` is complete. Next is `03_DATABASE_SPEC.md`; I’m looking for concrete table boundaries, key rules, and any schema gaps that need approval later.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/03_DATABASE_SPEC.md`
>
> </details>
>
> The database spec starts with PostgreSQL 16+, UUID IDs, audit columns everywhere, and clear domain modules for auth, masters, inventory, sales, purchases, finance, reports, documents, settings, and migration. Continuing through the table-level definitions.
>
> <details><summary>Explored 2 files</summary>
>
> - Read `./Docs/03_DATABASE_SPEC.md`
> - Read `./Docs/03_DATABASE_SPEC.md`
>
> </details>
>
> `03_DATABASE_SPEC.md` is complete. It gives principles and module lists, but many concrete column definitions still appear intentionally unspecified, which I’ll capture under missing requirements. Next is `04_UI_SPEC.md`.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/04_UI_SPEC.md`
>
> </details>
>
> The UI spec emphasizes fidelity over reinvention: desktop-first, compact ERP layouts, Excel-derived colors, exact tab order where possible, and reusable Flutter theme/components. I’m reading the component and screen rules now.
>
> <details><summary>Explored 2 files</summary>
>
> - Read `./Docs/04_UI_SPEC.md`
> - Read `./Docs/04_UI_SPEC.md`
>
> </details>
>
> `04_UI_SPEC.md` is complete. I’m on `05_API_SPEC.md`; this should clarify endpoint families, response conventions, pagination, auth, and error handling.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/05_API_SPEC.md`
>
> </details>
>
> The API spec defines a uniform `/api/v1` REST surface with JWT, soft-delete-aware CRUD, pagination/search/sort for lists, and consistent success/error wrappers. Continuing through all module endpoints.
>
> <details><summary>Explored 2 files</summary>
>
> - Read `./Docs/05_API_SPEC.md`
> - Read `./Docs/05_API_SPEC.md`
>
> </details>
>
> Most endpoints are listed at resource-family level rather than full schemas. The strongest behavioral endpoint noted so far is sale creation, which must validate stock and create ledger plus stock movements atomically.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/05_API_SPEC.md`
>
> </details>
>
> `05_API_SPEC.md` is complete. Now I’m reading `06_BUSINESS_RULES.md`; this is the part that determines what must live in the backend service layer and what cannot be guessed.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/06_BUSINESS_RULES.md`
>
> </details>
>
> The business rules confirm several important invariants: calculated ledger balances, transaction-derived stock, no negative stock, soft deletes, company/financial-year ownership, and service-layer-only logic. Continuing through sales, vouchers, reports, printing, edits, and imports.
>
> <details><summary>Explored 2 files</summary>
>
> - Read `./Docs/06_BUSINESS_RULES.md`
> - Read `./Docs/06_BUSINESS_RULES.md`
>
> </details>
>
> `06_BUSINESS_RULES.md` is complete. Next is `07_REPORTS.md`, where I’m checking report families, filters, exports, print fidelity, and reconciliation expectations.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/07_REPORTS.md`
>
> </details>
>
> Reports are specified as first-class modules, not afterthoughts: shared header/filter/toolbar/grid/summary/footer, export to PDF/Excel/CSV, print preview, column selection, remembered filters, and read-only behavior. Continuing through each report type.
>
> <details><summary>Explored 4 files</summary>
>
> - Read `./Docs/07_REPORTS.md`
> - Read `./Docs/07_REPORTS.md`
> - Read `./Docs/07_REPORTS.md`
> - Read `./Docs/07_REPORTS.md`
>
> </details>
>
> `07_REPORTS.md` is complete. I’m reading `08_MIGRATION.md` now; this should shape how legacy Excel data is extracted, validated, reconciled, and loaded safely.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/08_MIGRATION.md`
>
> </details>
>
> The migration spec requires repeatable, validated, auditable Excel imports, with reconciliation before go-live. It also names the workbook as a primary source alongside VBA modules, formulas, hidden sheets, and reports. Continuing through mapping, validation, and rollback rules.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/08_MIGRATION.md`
>
> </details>
>
> `08_MIGRATION.md` is complete. Last document is `09_IMPLEMENTATION_PLAN.md`; I’ll use it to align milestones and module ordering with the rest of the specs.
>
> <details><summary>Explored a file</summary>
>
> - Read `./Docs/09_IMPLEMENTATION_PLAN.md`
>
> </details>
>
> The implementation plan orders the build from foundation through auth, shell, master data, transactions, inventory, accounting, reports, migration, testing, and packaging. It also says each phase must build, test, be reviewed, committed, and documented before moving on.
>
> <details><summary>Explored 2 files</summary>
>
> - Read `./Docs/09_IMPLEMENTATION_PLAN.md`
> - Read `./Docs/09_IMPLEMENTATION_PLAN.md`
>
> </details>
</details>

**1. Project Understanding**

RK Steel Mill ERP is a full replacement of the legacy Excel/VBA system, not a redesign. The new system must preserve existing workflows, calculations, reports, print layouts, terminology, navigation, and user familiarity while modernizing the stack.

Target stack:

- Flutter, Material 3, Riverpod, Go Router
- FastAPI, SQLAlchemy 2, Pydantic, Alembic
- PostgreSQL 16+
- JWT authentication, role-based permissions, audit logs
- PDF, Excel, CSV export and print preview

Core principles:

- PostgreSQL is the source of truth.
- Business rules live only in the FastAPI service layer.
- Flutter must remain UI/state/API-consumption only.
- Inventory and ledger balances are calculated from transactions.
- Reports must match transaction data and legacy Excel outputs.
- Migration from `MiniSoft Version 2.0.1.xlsm` must be validated, auditable, repeatable, and reconciled.

**2. Missing Requirements**

- Legacy workbook, screenshots, VBA logic, and print layouts must be analyzed before implementation.
- Exact database columns per table are not fully defined.
- Exact request/response schemas for APIs are missing.
- Full permissions matrix is not specified.
- Exact UI layouts, colors, tab order, and screenshots per screen are missing.
- Report column order, formatting, grouping, and legacy print margins are incomplete for many reports.
- Accounting details need clarification: chart of accounts, voucher types, posting rules, cash/bank behavior.
- Inventory valuation method needs approval: FIFO, weighted average, or average cost.
- Tax, discount, pricing, rate, weight, unit conversion, and rounding edge cases need exact rules.
- Offline-first requirement is mentioned, but sync strategy is not defined.
- Multi-company and multi-branch behavior is planned, but configuration rules are incomplete.
- Migration sheet-to-table mapping needs exact workbook analysis.
- Backup, restore, retention, and deployment environment details need approval.
- Phase ordering differs between `02_CODEX_PROMPT.md` and `09_IMPLEMENTATION_PLAN.md`; this should be reconciled before development.

**3. Risks**

- Legacy VBA behavior may contain hidden business rules not captured in docs.
- Report and print fidelity may be difficult without screenshots and print samples.
- Migration may expose inconsistent Excel data, duplicate records, or unreconciled balances.
- Financial and stock calculations have high impact if edge cases are missed.
- Performance risk with 100,000+ transactions and 1,000,000+ stock movements.
- UI expectations are strict because existing users should require minimal retraining.
- Offline-first, web, desktop, Android, and multi-branch goals may expand scope significantly.
- Under-specified API and database schemas could cause rework.
- Accounting, inventory valuation, and approval workflows need precise business confirmation.
- Packaging across Windows, macOS, Linux, Android, and Web adds late-stage complexity.

**4. Folder Structure**

- `Docs/`
- `frontend/`
  - `lib/core/`
  - `lib/features/`
  - `lib/widgets/`
  - `lib/services/`
  - `lib/repositories/`
  - `lib/models/`
  - `lib/routing/`
  - `lib/theme/`
  - `lib/utils/`
- `backend/`
  - `app/api/`
  - `app/core/`
  - `app/models/`
  - `app/schemas/`
  - `app/services/`
  - `app/repositories/`
  - `app/db/`
  - `app/reports/`
  - `app/migration/`
  - `tests/`
- `database/`
  - `alembic/`
  - `seeds/`
  - `backups/`
- `scripts/`
- `docker/`
- `exports/`
- `uploads/`

**5. Development Milestones**

1. Project foundation
2. Authentication and authorization
3. Application shell and navigation
4. Dashboard
5. Master data modules
6. Sales, purchases, vouchers, receipts, payments
7. Stock engine and inventory validation
8. Accounting and ledger posting
9. Reports and exports
10. Receiving and delivery challans
11. Printing and print preview
12. Excel migration
13. Testing, reconciliation, and UAT
14. Packaging and deployment

**6. Database Modules**

- Authentication: users, roles, permissions, sessions, audit logs
- Masters: steel items, categories, units, customers, suppliers, ledgers, banks, taxes, payment methods, locations
- Inventory: stock transactions, batches, adjustments, opening stock, warehouses
- Sales: sales, sale items, sale returns, delivery challans
- Purchases: purchases, purchase items, purchase returns, goods receipts
- Finance: vouchers, voucher items, payments, receipts, expenses, ledger entries, journal entries
- Reports: report cache, templates, saved filters
- Settings: company, branches, application settings, number sequences
- Migration: migration logs, import summaries, import errors
- Audit/Documents: uploads, attachments, user activity, import/export history

**7. Flutter Modules**

- Core app shell
- Authentication
- Dashboard
- Navigation/sidebar/top toolbar/status bar
- Master data screens
- Sales and purchase screens
- Receipts, payments, and vouchers
- Stock and inventory screens
- Accounting and ledger screens
- Receiving and challan screens
- Reports viewer
- Print preview and export UI
- Excel import/migration UI
- Settings and company configuration
- Shared data grids, forms, dialogs, validation, theme, shortcuts

**8. Backend Modules**

- Auth and JWT service
- User, role, permission service
- Master data services
- Sales service
- Purchase service
- Stock transaction service
- Inventory calculation service
- Ledger and accounting service
- Voucher, payment, receipt service
- Receiving and challan service
- Report query/export service
- Printing/PDF/Excel/CSV service
- Migration/import/reconciliation service
- Audit logging service
- Settings and number sequence service
- File upload/attachment service
- API validation, pagination, filtering, sorting, and error handling

**9. Estimated Timeline**

Estimated timeline: 32 to 46 weeks, assuming one focused senior full-stack implementation stream with regular business validation.

- Foundation: 1-2 weeks
- Authentication: 1-2 weeks
- Application shell/dashboard: 2-3 weeks
- Master data: 3-5 weeks
- Transactions: 5-8 weeks
- Inventory engine: 3-5 weeks
- Accounting: 4-6 weeks
- Reports and exports: 5-8 weeks
- Migration: 3-6 weeks
- Testing/UAT/reconciliation: 4-6 weeks
- Packaging/deployment: 1-2 weeks

> Excellent.
>
> Before writing any code, analyze the complete legacy application.
>
> The project contains:
>
> - MiniSoft Version 2.0.1.xlsm
> - All legacy screenshots
> - guide.md
> - All documentation inside the docs folder
>
> Your task is NOT to write code.
>
> Your task is to reverse engineer the legacy application.
>
> Produce the following documents inside Docs/:
>
> 10_SCREEN_MAPPING.md
> 11_DATABASE_MAPPING.md
> 12_VBA_LOGIC.md
> 13_COMPONENT_LIBRARY.md
> 14_TEST_CASES.md
> 15_MISSING_REQUIREMENTS.md
>
> Requirements:
>
> 1. Analyze every worksheet.
> 2. Analyze every VBA module.
> 3. Analyze every UserForm.
> 4. Analyze every report.
> 5. Analyze every menu.
> 6. Analyze every screen from the screenshots.
> 7. Infer all workflows.
> 8. Identify all business rules.
> 9. Identify every database entity.
> 10. Map every screen to its database tables.
> 11. Map every report to its data source.
> 12. List anything that cannot be determined.
>
> Do NOT write application code.
>
> When complete, stop and wait for approval.

<details><summary>43 previous messages</summary>

> I’ll reverse engineer the legacy side and only create documentation files in `Docs/`. I’m going to inventory the workbook, screenshots, guide, and existing docs first, then inspect the workbook structure and any extractable VBA/UserForms before drafting the six mapping documents.
>
> <details><summary>Explored 2 lists</summary>
>
> - Listed files in `.`
> - Listed files
>
> </details>
>
> I found the workbook as `MiniSoft Version 2.0.1 (1).xlsm`, 22 screenshots, `guide.md`, and the existing nine docs. Next I’m checking the workbook internals and the guide so the output docs are grounded in the actual legacy artifacts, not just the prior specs.
>
> <details><summary>Explored a file, ran 2 commands</summary>
>
> <details><summary>Explored a file</summary>
>
> - Read `./guide.md`
>
> </details>
>
> - Ran `unzip -l 'MiniSoft Version 2.0.1 (1).xlsm'`
>
> - Ran `file 'MiniSoft Version 2.0.1 (1).xlsm' Screenshots/*.jpeg`
>
> </details>
>
> `guide.md` is richer than an index: it contains earlier reverse-engineering notes and requirements. The workbook archive contains 17 worksheet XML files plus `vbaProject.bin`, printer settings, drawings, media, and ActiveX, so I’ll extract structure directly rather than treating it as a normal spreadsheet only.
>
> <details><summary>Explored a file, ran 2 commands</summary>
>
> <details><summary>Explored a file</summary>
>
> - Read `./guide.md`
>
> </details>
>
> - Ran `python3 - <<'PY'
> import importlib.util
> mods=['openpyxl','oletools','olefile','PIL','pytesseract']
> for m in mods:
>     print(m, bool(importlib.util.find_spec(m)))
> PY`
>
> - Ran `which libreoffice soffice python3 exiftool identify tesseract strings olevba`
>
> <details><summary>Explored a file</summary>
>
> - Read `./guide.md`
>
> </details>
>
> </details>
>
> Good news: the guide already includes a prior macro and sheet mapping, including workbook sheet names, code names, UserForms, and inferred workflows. I still need to verify against the actual workbook, especially worksheet dimensions, tables/formulas, drawings, and screenshot-visible screens.
>
> <details><summary>Explored a file, ran a command</summary>
>
> <details><summary>Explored a file</summary>
>
> - Read `./guide.md`
>
> </details>
>
> - Ran `python3 - <<'PY'
> from openpyxl import load_workbook
> path='MiniSoft Version 2.0.1 (1).xlsm'
> wb=load_workbook(path, read_only=False, keep_vba=True, data_only=False)
> print('sheets:', len(wb.sheetnames))
> for ws in wb.worksheets:
>     print(ws.title, ws.sheet_state, ws.max_row, ws.max_column)
> print('defined names:')
> for dn in wb.defined_names.values():
>     print(dn.name, dn.attr_text)
> PY`
>
> </details>
>
> The actual workbook confirms 17 visible worksheets. The large sheets are `SALE PURCHASE`, `SALE PURCHASE DISPLAY`, `DATA`, `ACC STATEMENT`, and `ITEM STATEMENT`, while document templates like `RECEIVING`, `CHALLAN`, and `PUR REPORT` are fixed-size print forms.
>
> <details><summary>Explored a file, ran a command</summary>
>
> <details><summary>Explored a file</summary>
>
> - Read `./guide.md`
>
> </details>
>
> - Ran `python3 - <<'PY'
> from openpyxl import load_workbook
> path='MiniSoft Version 2.0.1 (1).xlsm'
> for data_only in [False, True]:
>     print('\nDATA_ONLY', data_only)
>     wb=load_workbook(path, read_only=True, data_only=data_only)
>     for ws in wb.worksheets:
>         print(f'## {ws.title} rows={ws.max_row} cols={ws.max_column}')
>         maxr=min(ws.max_row,15)
>         maxc=min(ws.max_column,12)
>         for row in ws.iter_rows(min_row=1,max_row=maxr,min_col=1,max_col=maxc,values_only=True):
>             vals=[str(v) if v is not None else '' for v in row]
>             if any(vals): print(vals)
>         print('--')
> PY`
>
> <details><summary>Explored a file</summary>
>
> - Read `./guide.md`
>
> </details>
>
> </details>
>
> The existing guide has enough macro metadata to avoid guessing, but I’m still doing a sanity pass on the embedded `vbaProject.bin` and workbook XML. Since `oletools`/LibreOffice aren’t installed here, I’ll use the prior extracted macro inventory in `guide.md` as the source for code-level details and mark raw VBA source re-extraction as a verification gap.
>
> <details><summary>Ran 3 commands</summary>
>
> - Ran `unzip -p 'MiniSoft Version 2.0.1 (1).xlsm' xl/workbook.xml`
> - Ran `unzip -p 'MiniSoft Version 2.0.1 (1).xlsm' xl/vbaProject.bin | strings | head -200`
> - Ran `unzip -p 'MiniSoft Version 2.0.1 (1).xlsm' xl/_rels/workbook.xml.rels`
>
> </details>
>
> I’m moving to screenshot analysis now. I’ll make labeled contact sheets from the 22 images so I can visually map each screen/form without losing track of filenames.
>
> <details><summary>Ran a command</summary>
>
> - Ran `python3 - <<'PY'
> from PIL import Image, ImageDraw, ImageFont, ImageOps
> from pathlib import Path
> imgs=sorted(Path('Screenshots').glob('*.jpeg'))
> outdir=Path('/tmp/rk_screens')
> outdir.mkdir(exist_ok=True)
> font=ImageFont.load_default()
> thumb_w, thumb_h = 900, 675
> label_h=48
> cols=2; rows=2
> for page_start in range(0,len(imgs),cols*rows):
>     subset=imgs[page_start:page_start+cols*rows]
>     sheet=Image.new('RGB',(cols*thumb_w, rows*(thumb_h+label_h)), 'white')
>     d=ImageDraw.Draw(sheet)
>     for idx,path in enumerate(subset):
>         im=Image.open(path).convert('RGB')
>         im.thumbnail((thumb_w,thumb_h), Image.Resampling.LANCZOS)
>         canvas=Image.new('RGB',(thumb_w,thumb_h),'#f5f5f5')
>         x=(thumb_w-im.width)//2; y=(thumb_h-im.height)//2
>         canvas.paste(im,(x,y))
>         r=idx//cols; c=idx%cols
>         sheet.paste(canvas,(c*thumb_w, r*(thumb_h+label_h)))
>         label=f'{page_start+idx+1:02d}: {path.name}'
>         d.rectangle([c*thumb_w, r*(thumb_h+label_h)+thumb_h, (c+1)*thumb_w, r*(thumb_h+label_h)+thumb_h+label_h], fill='white')
>         d.text((c*thumb_w+8, r*(thumb_h+label_h)+thumb_h+10), label, fill='black', font=font)
>     out=outdir/f'contact_{page_start//(cols*rows)+1}.jpg'
>     sheet.save(out, quality=92)
>     print(out)
> PY`
>
> </details>
>
> The contact sheets are ready. I’m going to inspect them visually, then zoom individual screenshots where form text or button labels need confirmation.
>
> Viewed an image
>
> The first screenshots show the legacy main dark MDI-style background and report-slip workflows: delivery challan entry, account ledger search, item account ledger search, and cash book search. I’m continuing through the remaining contact sheets for transactions, masters, and report previews.
>
> Viewed an image
>
> This batch adds customer account ledger entry/search, stock ledger maintenance, report menu options, and a receipt voucher screen. Some screenshots show modules not fully present in the extracted workbook docs, especially cash/credit/payment/receipt style accounting screens, so I’ll flag those as screenshot-evidenced but workbook-source unclear.
>
> Viewed an image
>
> This set confirms journal voucher, report-slip menu, another receipt/payment-like voucher, and credit book. I’ll preserve these in the screen mapping even where the current workbook extraction only exposes a subset through named forms.
>
> Viewed an image
>
> The accounts menu exposes current, old, employees, and selling/DP account categories. The invoices menu exposes sale, purchase, stock items, and services, with screenshots for sales invoice and invoice expense/service titles. These are broader than the workbook’s simpler `ACC LEDGER` and movement table, so they need careful missing-requirements treatment.
>
> Viewed an image
>
> The menu hierarchy is now clear from the screenshots: top-level `Invoices`, `Transaction`, `Reports`, `Accounts`, and `Report Slip`; each has legacy dropdown commands. I’m on the final contact sheet next.
>
> Viewed an image
>
> I have the screen-level picture now. I’m collecting quantitative workbook evidence next: row counts, formulas, merged ranges, print areas, transaction type totals, account/item lists, and whether stock summaries reconcile with the movement table.
>
> <details><summary>Ran a command</summary>
>
> - Ran `python3 - <<'PY'
> from openpyxl import load_workbook
> from collections import Counter, defaultdict
> from decimal import Decimal, InvalidOperation
> from datetime import datetime
> path='MiniSoft Version 2.0.1 (1).xlsm'
> wb=load_workbook(path, data_only=False, keep_vba=True)
> print('WORKSHEET SUMMARY')
> for ws in wb.worksheets:
>     nonempty=0; formulas=[]
>     for row in ws.iter_rows():
>         for c in row:
>             if c.value is not None:
>                 nonempty+=1
>                 if isinstance(c.value,str) and c.value.startswith('='):
>                     formulas.append((c.coordinate,c.value))
>     print(f'{ws.title}|state={ws.sheet_state}|max={ws.max_row}x{ws.max_column}|nonempty={nonempty}|formulas={len(formulas)}|merged={len(ws.merged_cells.ranges)}|print_area={ws.print_area}|auto_filter={ws.auto_filter.ref}')
>     if formulas:
>         for coord,form in formulas[:12]: print(f'  formula {coord}: {form}')
>         if len(formulas)>12: print(f'  ... {len(formulas)-12} more')
> print('\nHEADERS')
> for ws in wb.worksheets:
>     vals=[]
>     for row in ws.iter_rows(min_row=1,max_row=min(ws.max_row,8),values_only=True):
>         if any(v is not None for v in row):
>             vals.append([str(v) if v is not None else '' for v in row[:min(ws.max_column,12)]])
>     print(f'## {ws.title}')
>     for v in vals[:4]: print(v)
>
> wbd=load_workbook(path, data_only=True, read_only=True)
> sp=wbd['SALE PURCHASE']
> headers=[c.value for c in next(sp.iter_rows(min_row=1,max_row=1))]
> idx={h:i for i,h in enumerate(headers)}
> ct=Counter(); item=Counter(); names=Counter(); veh=Counter(); total=Decimal('0'); dates=[]; bad=[]
> by_item_type=defaultdict(Decimal)
> for r in sp.iter_rows(min_row=2,values_only=True):
>     if not any(v is not None for v in r): continue
>     typ=r[idx['TRN TYPE']]
>     size=r[idx['SIZE']]
>     name=r[idx['NAME']]
>     vehicle=r[idx['VEHICLE']]
>     wt=r[idx['WEIGHT']]
>     date=r[idx['DATE']]
>     try: dwt=Decimal(str(wt or 0)); total+=dwt
>     except InvalidOperation: bad.append(r); dwt=Decimal('0')
>     ct[str(typ)]+=1; item[str(size)]+=1; names[str(name)]+=1
>     if vehicle: veh[str(vehicle)]+=1
>     if date: dates.append(date)
>     by_item_type[(str(size),str(typ))]+=dwt
> print('\nTRANSACTION SUMMARY')
> print('rows', sum(ct.values()))
> print('types', dict(ct))
> print('items', dict(item))
> print('distinct names', len(names),'top',names.most_common(10))
> print('distinct vehicles', len(veh),'top',veh.most_common(10))
> print('date min max', min(dates), max(dates))
> print('total weight', total)
> print('bad weights', len(bad))
> print('\nSTOCK RECON')
> stock=wbd['STOCK']
> stock_headers=[c.value for c in next(stock.iter_rows(min_row=1,max_row=1))]
> for r in stock.iter_rows(min_row=2,values_only=True):
>     if not any(v is not None for v in r): continue
>     size=str(r[1])
>     vals=dict(zip(stock_headers,r))
>     pur=by_item_type[(size,'PURCHASE')]
>     sale=by_item_type[(size,'SALE')]
>     bwp=by_item_type[(size,'B.W PURCHASE')]
>     bws=by_item_type[(size,'B.W SALE')]
>     wtp=by_item_type[(size,'WT.W PURCHASE')]
>     wts=by_item_type[(size,'Wt.W SALE')]+by_item_type[(size,'WT.W SALE')]
>     rin=by_item_type[(size,'RECON - IN')]
>     rout=by_item_type[(size,'RECON - OUT')]
>     calc=pur+bwp+wtp+rin-sale-bws-wts-rout
>     print(size, 'sheet_total=', vals.get('TOTAL STOCK'), 'calc=', calc)
> print('\nACCOUNTS')
> acc=wbd['ACC LEDGER']
> for row in acc.iter_rows(min_row=1,values_only=True):
>     if any(v is not None for v in row): print(row)
> PY`
>
> </details>
>
> The stock calculation reconciles exactly against `SALE PURCHASE` using the legacy formula pattern. That gives us a reliable core rule: the movement ledger is authoritative, and stock is derived by transaction type, item, and weight.
>
> <details><summary>Ran 2 commands</summary>
>
> - Ran `python3 - <<'PY'
> from zipfile import ZipFile
> from xml.etree import ElementTree as ET
> path='MiniSoft Version 2.0.1 (1).xlsm'
> with ZipFile(path) as z:
>     for name in sorted(n for n in z.namelist() if n.startswith('xl/drawings/') and n.endswith('.xml')):
>         txt=z.read(name)
>         try:
>             root=ET.fromstring(txt)
>         except Exception as e:
>             print(name,e); continue
>         texts=[]
>         for elem in root.iter():
>             if elem.tag.endswith('}t') and elem.text:
>                 texts.append(elem.text)
>         if texts:
>             print('##',name)
>             print(texts[:50])
> PY`
> - Ran `for f in xl/worksheets/_rels/*.rels xl/drawings/_rels/*.rels; do echo '###' $f; unzip -p 'MiniSoft Version 2.0.1 (1).xlsm' $f; echo; done`
>
> </details>
>
> I also found drawing text embedded in report templates, including daily stock report labels and receiving/challan vehicle/driver/field clerk annotations. That will go into the report and component mappings.
>
> <details><summary>Ran a command</summary>
>
> - Ran `python3 - <<'PY'
> from zipfile import ZipFile
> path='MiniSoft Version 2.0.1 (1).xlsm'
> with ZipFile(path) as z:
>     for name in sorted(n for n in z.namelist() if (n.startswith('xl/worksheets/_rels/') or n.startswith('xl/drawings/_rels/')) and n.endswith('.rels')):
>         print('###', name)
>         print(z.read(name).decode('utf-8'))
> PY`
>
> </details>
>
> The XML confirms the fixed print templates are real worksheet templates, not just screenshots: `RECEIVING`, `CHALLAN`, and `PUR REPORT` have defined print areas, drawings, images, and printer settings.
>
> <details><summary>Ran a command</summary>
>
> - Ran `python3 - <<'PY'
> from zipfile import ZipFile
> from PIL import Image
> from io import BytesIO
> path='MiniSoft Version 2.0.1 (1).xlsm'
> with ZipFile(path) as z:
>     for name in sorted(n for n in z.namelist() if n.startswith('xl/media/')):
>         data=z.read(name)
>         try:
>             im=Image.open(BytesIO(data))
>             print(name, im.format, im.size, im.mode)
>         except Exception as e:
>             print(name, 'not PIL-readable', len(data), e)
> PY`
>
> </details>
>
> I also verified workbook-embedded media assets: one EMF/WMF and seven raster images used by templates. These should become reusable report/logo/signature assets in the Flutter/PDF component library.
>
> <details><summary>Ran a command</summary>
>
> - Ran `python3 - <<'PY'
> from zipfile import ZipFile
> from xml.etree import ElementTree as ET
> path='MiniSoft Version 2.0.1 (1).xlsm'
> for name in ['docProps/core.xml','docProps/app.xml']:
>     with ZipFile(path) as z:
>         print('###',name)
>         print(z.read(name).decode('utf-8'))
> PY`
>
> </details>
>
> I’ve finished the evidence-gathering pass: docs, guide, workbook XML, workbook data, formulas, report templates, embedded media, and all screenshots. I’m going to draft the six requested markdown files now, staying strictly in documentation and marking anything unclear rather than inventing behavior.
>
> <details><summary>Explored a list</summary>
>
> - Listed files in `Docs`
>
> </details>
>
> I’m creating the documentation files now. First is the screen mapping, which ties screenshots, VBA forms, worksheets, reports, and target modules together with confidence levels.
>
> <details><summary>Created a file</summary>
>
> - Wrote `./Docs/10_SCREEN_MAPPING.md` (+192 -0)
>
> </details>
>
> `10_SCREEN_MAPPING.md` is in place. I’m adding the database mapping next, with worksheet-to-entity, column-to-field, report-source, and migration-staging details.
>
> <details><summary>Created a file</summary>
>
> - Wrote `./Docs/11_DATABASE_MAPPING.md` (+362 -0)
>
> </details>
>
> System error
>
> You've hit your usage limit. Upgrade to Plus to continue using Codex (https://chatgpt.com/explore/plus), or try again at Aug 16th, 2026 11:39 AM.
</details>
