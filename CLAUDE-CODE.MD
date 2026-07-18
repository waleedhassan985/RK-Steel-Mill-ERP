
Bash Check current UTC time and re-run the flaky test
IN
date -u; cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_inventory_engine.py::test_stock_aging_classifies_no_movement_and_fresh 2>&1 | tail -3

OUT
Sat Jul 18 06:14:42 UTC 2026
=========================== short test summary info ============================
FAILED tests/test_inventory_engine.py::test_stock_aging_classifies_no_movement_and_fresh
1 failed, 22 warnings in 0.15s
Bash Find hardcoded dates in the flaky test file
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && grep -n "_adjust_stock\|document_date" tests/test_inventory_engine.py | head -20

OUT
21:def _adjust_stock(client, headers, *, steel_item_id: str, quantity_kg: float, direction: str = 'in') -> None:
25:            'document_date': '2026-07-17T00:00:00Z',
40:    _adjust_stock(client, headers, steel_item_id=healthy_item, quantity_kg=200)
41:    _adjust_stock(client, headers, steel_item_id=low_item, quantity_kg=30)
59:    _adjust_stock(client, headers, steel_item_id=moved_item, quantity_kg=10)
75:    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=100, direction='in')
76:    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=40, direction='out')
91:    _adjust_stock(client, headers, steel_item_id=variance_item, quantity_kg=100)
92:    _adjust_stock(client, headers, steel_item_id=exact_item, quantity_kg=50)
120:    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=25)
134:    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=75)
This is a pre-existing time-bomb bug from my earlier Phase 6 test — I hardcoded 2026-07-17 as "today" at the time, and now that a day has genuinely passed (it's now 2026-07-18), the FRESH/day-0 assertion breaks. Not related to Phase 9, but I'll fix it since I don't want to hand back a failing suite:

Read test_inventory_engine.py (lines 2-34)
Edit test_inventory_engine.py
Added 2 lines
Edit test_inventory_engine.py
Modified
Bash Run full backend suite after fixing the date time-bomb
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q 2>&1 | tail -5

OUT
-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
=========================== short test summary info ============================
FAILED tests/test_inventory_engine.py::test_ledger_snapshot_generation_and_listing
1 failed, 35 passed, 592 warnings in 1.97s
Bash Check the newly failing ledger snapshot test
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_inventory_engine.py::test_ledger_snapshot_generation_and_listing 2>&1 | head -40

OUT
F                                                                        [100%]
=================================== FAILURES ===================================
_________________ test_ledger_snapshot_generation_and_listing __________________

client = <starlette.testclient.TestClient object at 0x10c96fce0>
seeded_user = <app.models.auth.User object at 0x10c22de50>

    def test_ledger_snapshot_generation_and_listing(client, seeded_user) -> None:
        headers = _auth_headers(client)
        item_id = _create_steel_item(client, headers, code='LEDGER-1')
        _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=75)
    
        generate = client.post('/api/v1/inventory/ledger-snapshot', params={'ledger_date': '2026-07-17'}, headers=headers)
        assert generate.status_code == 201
        snapshot = next(row for row in generate.json()['data'] if row['steel_item_id'] == item_id)
>       assert float(snapshot['closing_balance']) == 75.0
E       AssertionError: assert 0.0 == 75.0
E        +  where 0.0 = float('0.0')

tests/test_inventory_engine.py:141: AssertionError
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning:
Read test_inventory_engine.py (lines 131-150)
Edit test_inventory_engine.py
Added 1 line
Read test_inventory_engine.py (lines 134-153)
Right, line 149 still has the hardcoded date — needs fixing too:

Edit test_inventory_engine.py
Modified
Let me check if other test files have the same latent hardcoded-date bug pattern (day-relative assertions):

Bash Check for other hardcoded-date time-bomb risks across test files
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && grep -rln "2026-07-17" tests/ && echo "---checking for day-relative assertions---" && grep -n "days_since\|aging_category\|FRESH\|ledger_date" tests/*.py

OUT
tests/test_inventory_engine.py
tests/test_transactions_phase567.py
tests/test_accounting_reports.py
---checking for day-relative assertions---
tests/test_inventory_engine.py:67:    assert by_id[moved_item]['aging_category'] == 'FRESH'
tests/test_inventory_engine.py:68:    assert by_id[moved_item]['days_since_movement'] == 0
tests/test_inventory_engine.py:69:    assert by_id[untouched_item]['aging_category'] == 'NO_MOVEMENT'
tests/test_inventory_engine.py:139:    generate = client.post('/api/v1/inventory/ledger-snapshot', params={'ledger_date': today}, headers=headers)
tests/test_inventory_engine.py:149:    regenerate = client.post('/api/v1/inventory/ledger-snapshot', params={'ledger_date': today}, headers=headers)
Good — only test_inventory_engine.py had day-relative assertions, and I've fixed both spots. Let's confirm:

Bash Run full backend suite after fixing time-bomb tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q 2>&1 | tail -5

OUT
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
36 passed, 595 warnings in 1.94s
Now the critical verification — dry-run against the real workbook, checked against Docs/11's documented reconciliation values (740, 4750, 4275, 2730, 715, 0, 10655.5, 1270):

Bash Run dry-run migration against the real legacy workbook
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 scripts/migrate_legacy_workbook.py "../MiniSoft Version 2.0.1 (1).xlsm" 2>&1 | tail -60

OUT
                ^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/orm/session.py", line 1191, in _connection_for_bind
    conn = bind.connect()
           ^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/base.py", line 3295, in connect
    return self._connection_cls(self)
           ^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/base.py", line 146, in __init__
    Connection._handle_dbapi_exception_noconnection(
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/base.py", line 2450, in _handle_dbapi_exception_noconnection
    raise sqlalchemy_exception.with_traceback(exc_info[2]) from e
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/base.py", line 144, in __init__
    self._dbapi_connection = engine.raw_connection()
                             ^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/base.py", line 3319, in raw_connection
    return self.pool.connect()
           ^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/base.py", line 448, in connect
    return _ConnectionFairy._checkout(self)
           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/base.py", line 1272, in _checkout
    fairy = _ConnectionRecord.checkout(pool)
            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/base.py", line 712, in checkout
    rec = pool._do_get()
          ^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/impl.py", line 178, in _do_get
    with util.safe_reraise():
         ^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/util/langhelpers.py", line 122, in __exit__
    raise exc_value.with_traceback(exc_tb)
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/impl.py", line 176, in _do_get
    return self._create_connection()
           ^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/base.py", line 389, in _create_connection
    return _ConnectionRecord(self)
           ^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/base.py", line 674, in __init__
    self.__connect()
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/base.py", line 900, in __connect
    with util.safe_reraise():
         ^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/util/langhelpers.py", line 122, in __exit__
    raise exc_value.with_traceback(exc_tb)
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/pool/base.py", line 896, in __connect
    self.dbapi_connection = connection = pool._invoke_creator(self)
                                         ^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/create.py", line 667, in connect
    return dialect.connect(*cargs_tup, **cparams)
           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/default.py", line 630, in connect
    return self.loaded_dbapi.connect(*cargs, **cparams)  # type: ignore[no-any-return]  # NOQA: E501
           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/psycopg/connection.py", line 130, in connect
    raise new_ex.with_traceback(None)
sqlalchemy.exc.OperationalError: (psycopg.OperationalError) connection failed: connection to server at "127.0.0.1", port 5432 failed: could not receive data from server: Connection refused
Multiple connection attempts failed. All failures were:
- host: 'localhost', port: 5432, hostaddr: '::1': connection failed: connection to server at "::1", port 5432 failed: could not receive data from server: Connection refused
- host: 'localhost', port: 5432, hostaddr: '127.0.0.1': connection failed: connection to server at "127.0.0.1", port 5432 failed: could not receive data from server: Connection refused
(Background on this error at: https://sqlalche.me/e/20/e3q8)
Postgres isn't running right now. Let me check and start it:

Bash Check status of the postgres container
IN
docker ps -a 2>&1 | grep steel-postgres

OUT
(Bash completed with no output)
Bash Check full docker container list and daemon status
IN
docker ps -a 2>&1 | head -10; echo "---info---"; docker info 2>&1 | head -5

OUT
Cannot connect to the Docker daemon at unix:///Users/waleedhassan/.docker/run/docker.sock. Is the docker daemon running?
---info---
Client:
 Version:    29.3.1
 Context:    desktop-linux
 Debug Mode: false
 Plugins:
Rather than starting Docker Desktop (a system-level action I shouldn't take unprompted), I'll verify against a temporary throwaway SQLite DB — the dry-run reconciliation logic is entirely workbook-driven and doesn't depend on what's already in the target database:

Bash Run migration dry-run against real workbook with a throwaway SQLite DB
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
import sys, json
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

sys.path.insert(0, '.')
from app.db.session import Base
import app.db.base  # noqa: registers all models

engine = create_engine('sqlite+pysqlite:///:memory:', connect_args={'check_same_thread': False})
Base.metadata.create_all(bind=engine)
Session = sessionmaker(bind=engine)
db = Session()

from app.services.migration_service import migration_service
report = migration_service.import_legacy_workbook(db, '../MiniSoft Version 2.0.1 (1).xlsm', commit=False)

print('mode:', report.mode)
print('movement_rows_read:', report.movement_rows_read)
print('movement_rows_imported (would import):', report.movement_rows_imported)
print('movement_rows_skipped_existing:', report.movement_rows_skipped_existing)
print('movement_rows_failed:', report.movement_rows_failed)
print('steel_items_read/created:', report.steel_items_read, report.steel_items_created)
print('account_ledgers_read/created:', report.account_ledgers_read, report.account_ledgers_created)
print('transaction_type_counts:', json.dumps(report.transaction_type_counts, indent=2))
print('reconciliation_ok:', report.reconciliation_ok)
for row in report.stock_reconciliation:
    status = 'OK' if row.matches else 'MISMATCH'
    print(f'  [{status}] {row.item_name}: expected={row.expected_closing} computed={row.computed_closing}')
if report.errors:
    print('errors sample:', [e.model_dump() for e in report.errors[:10]])
"

OUT
mode: dry_run
movement_rows_read: 6654
movement_rows_imported (would import): 6654
movement_rows_skipped_existing: 0
movement_rows_failed: 1
steel_items_read/created: 8 8
account_ledgers_read/created: 23 23
transaction_type_counts: {
  "PURCHASE": 1235,
  "B.W PURCHASE": 133,
  "SALE": 3851,
  "B.W SALE": 1391,
  "RECON - IN": 21,
  "RECON - OUT": 22,
  "WT.W PURCHASE": 1
}
reconciliation_ok: False
  [OK] 1/4"df, 6mm: expected=740 computed=740
  [OK] 3/8"cc, 10mm: expected=4750 computed=4750
  [OK] 1/2"cc, 12mm: expected=4275 computed=4275.0
  [OK] 5/8"cc, 16mm: expected=2730 computed=2730.0
  [OK] 3/4"cc, 20mm: expected=715 computed=715
  [OK] 1"cc, 25mm: expected=0 computed=0
  [MISMATCH] Binding Wire: expected=10655.5 computed=10655.499999999998
  [OK] White Wire: expected=1270 computed=1270
errors sample: [{'row_no': 3450, 'sr_no': 3449, 'message': 'Invalid WEIGHT: 0.'}]
One real mismatch to investigate, and floating-point noise to clean up. Let me look at both:

Bash Inspect the specific row that failed validation with weight=0
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel" && python3 -c "
import openpyxl
wb = openpyxl.load_workbook('MiniSoft Version 2.0.1 (1).xlsm', data_only=True, read_only=True)
sp = wb['SALE PURCHASE']
for i, r in enumerate(sp.iter_rows(min_row=2, values_only=True), start=2):
    if i == 3450:
        print('row 3450:', r)
        break
"

OUT
row 3450: (3449, datetime.datetime(2024, 7, 25, 0, 0), None, None, '1/2"cc, 12mm', 'SALE', 0)
Bash Diagnose the floating point precision mismatch for Binding Wire
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel" && python3 -c "
import openpyxl
from decimal import Decimal
wb = openpyxl.load_workbook('MiniSoft Version 2.0.1 (1).xlsm', data_only=True, read_only=True)
sp = wb['SALE PURCHASE']
total = Decimal('0')
for r in sp.iter_rows(min_row=2, values_only=True):
    if not r or r[4] != 'Binding Wire':
        continue
    w = Decimal(str(r[6]))
    if r[5] == 'B.W PURCHASE':
        total += w
    elif r[5] == 'B.W SALE':
        total -= w
print('raw total:', total)
print('rounded to 3dp:', round(total, 3))
"

OUT
raw total: 10655.499999999998
rounded to 3dp: 10655.500
Both are minor, real fixes — not data problems. Applying them:

Read migration_service.py (lines 66-85)
Edit migration_service.py
Added 4 lines
Now the weight validation fix (accept zero, reject only negative/non-numeric):

Bash Find the weight validation line
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && grep -n "Invalid WEIGHT" app/services/migration_service.py

OUT
249:                errors.append(ImportRowError(row_no=row_no, sr_no=sr_no, message=f'Invalid WEIGHT: {weight!r}.'))
Read migration_service.py (lines 245-254)
Edit migration_service.py
Added 4 lines
Bash Re-run migration tests after fixes
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_migration.py 2>&1 | tail -10

OUT
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
6 passed, 4 warnings in 0.11s
Still 6/6. Now re-running the real dry-run to confirm full reconciliation:

Bash Re-verify dry-run against real workbook after fixes
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
import sys, json
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

sys.path.insert(0, '.')
from app.db.session import Base
import app.db.base  # noqa

engine = create_engine('sqlite+pysqlite:///:memory:', connect_args={'check_same_thread': False})
Base.metadata.create_all(bind=engine)
Session = sessionmaker(bind=engine)
db = Session()

from app.services.migration_service import migration_service
report = migration_service.import_legacy_workbook(db, '../MiniSoft Version 2.0.1 (1).xlsm', commit=False)

print('movement_rows_read:', report.movement_rows_read)
print('movement_rows_imported (would import):', report.movement_rows_imported)
print('movement_rows_failed:', report.movement_rows_failed)
print('reconciliation_ok:', report.reconciliation_ok)
for row in report.stock_reconciliation:
    status = 'OK' if row.matches else 'MISMATCH'
    print(f'  [{status}] {row.item_name}: expected={row.expected_closing} computed={row.computed_closing}')
print('errors:', [e.model_dump() for e in report.errors])
"

OUT
movement_rows_read: 6655
movement_rows_imported (would import): 6655
movement_rows_failed: 0
reconciliation_ok: True
  [OK] 1/4"df, 6mm: expected=740 computed=740.000
  [OK] 3/8"cc, 10mm: expected=4750 computed=4750.000
  [OK] 1/2"cc, 12mm: expected=4275 computed=4275.000
  [OK] 5/8"cc, 16mm: expected=2730 computed=2730.000
  [OK] 3/4"cc, 20mm: expected=715 computed=715.000
  [OK] 1"cc, 25mm: expected=0 computed=0.000
  [OK] Binding Wire: expected=10655.5 computed=10655.500
  [OK] White Wire: expected=1270 computed=1270.000
errors: []
Perfect reconciliation — all 6,655 rows read, all importable, zero failures, all 8 items match Docs/11's documented closing stock exactly. Full backend suite check:

Bash Final full backend test suite run
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q 2>&1 | tail -5

OUT
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
36 passed, 595 warnings in 1.89s
Update Todos

Backend: model/migration/service/API/CLI + tests + real-workbook verification

Frontend: Migration page (dry-run report, gated commit)

Wire Migration into shell navigation

flutter analyze + flutter test full pass

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 9

STOP: ask user before committing real import to live DB
Bash Create migration feature directories
IN
mkdir -p "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/lib/features/migration/data" "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/lib/features/migration/presentation"

OUT
(Bash completed with no output)
Write migration_remote_repository.dart
32 lines
import 'package:dio/dio.dart';

abstract class MigrationRemoteRepository {
  Future<Map<String, dynamic>> importLegacyWorkbook({required String filePath, required bool commit});
}

class MigrationRemoteRepositoryImpl implements MigrationRemoteRepository {
  final Dio dio;
  final String baseUrl;

  MigrationRemoteRepositoryImpl({required this.dio, required this.baseUrl});

  @override
  Future<Map<String, dynamic>> importLegacyWorkbook({required String filePath, required bool commit}) async {
    try {
      final response = await dio.post(
        '$baseUrl/api/v1/migration/legacy-import',
        data: {'file_path': filePath, 'commit': commit},
      );
      return response.data['data'] as Map<String, dynamic>;
    } catch (e) {
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data['detail'] is String) {
          throw Exception(data['detail']);
        }
      }
      throw Exception('Migration request failed: $e');
    }
  }
}
Write migration_controller.dart
14 lines
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../data/migration_remote_repository.dart';
import '../../transactions/presentation/transaction_controller.dart' show dioProvider;

final migrationRepositoryProvider = Provider<MigrationRemoteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final appConfig = ref.watch(appConfigProvider);
  return MigrationRemoteRepositoryImpl(
    dio: dio,
    baseUrl: appConfig.apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), ''),
  );
});
Write migration_page.dart
245 lines
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/section_card.dart';
import 'migration_controller.dart';

/// Phase 9: legacy MiniSoft workbook import. Always dry-runs first; commit
/// is only enabled once a dry-run reconciles cleanly, and requires an
/// explicit confirmation since it writes historical rows into the live
/// database (08_MIGRATION.md: "Do not overwrite production data without
/// confirmation").
class MigrationPage extends ConsumerStatefulWidget {
  const MigrationPage({super.key});

  @override
  ConsumerState<MigrationPage> createState() => _MigrationPageState();
}

class _MigrationPageState extends ConsumerState<MigrationPage> {
  final _pathController = TextEditingController(text: '../MiniSoft Version 2.0.1 (1).xlsm');
  Map<String, dynamic>? _report;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  bool get _canCommit {
    final report = _report;
    if (report == null) return false;
    return report['reconciliation_ok'] == true && (report['movement_rows_failed'] as int? ?? 1) == 0;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SectionCard(
        title: 'Legacy Data Migration',
        subtitle: 'Import the MiniSoft Excel workbook\'s stock movement history and master data. '
            'Always dry-run first — it makes zero database writes and only reports what would happen.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _pathController,
              decoration: const InputDecoration(
                labelText: 'Workbook path (server-side, relative to the backend process)',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _loading ? null : () => _run(commit: false),
                  icon: const Icon(Icons.play_arrow_outlined),
                  label: const Text('Run Dry Run'),
                ),
                OutlinedButton.icon(
                  onPressed: (_loading || !_canCommit) ? null : _confirmAndCommit,
                  icon: const Icon(Icons.warning_amber_outlined),
                  label: const Text('Commit Import'),
                ),
              ],
            ),
            if (!_canCommit && _report != null) ...[
              const SizedBox(height: 8),
              Text(
                'Commit is disabled: the dry-run has reconciliation mismatches or failed rows. Fix and re-run before committing.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
              ),
            if (_report != null) _ReportView(report: _report!),
          ],
        ),
      ),
    );
  }

  Future<void> _run({required bool commit}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final report = await ref.read(migrationRepositoryProvider).importLegacyWorkbook(
            filePath: _pathController.text.trim(),
            commit: commit,
          );
      setState(() => _report = report);
    } catch (error) {
      setState(() => _error = '$error');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _confirmAndCommit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Commit Legacy Import?'),
        content: Text(
          'This will write ${_report?['movement_rows_imported'] ?? 0} stock movement rows, '
          '${_report?['steel_items_created'] ?? 0} new steel items, and '
          '${_report?['account_ledgers_created'] ?? 0} new account ledgers into the live database. '
          'This affects real, shared data and is not easily reversible. Continue?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Commit'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _run(commit: true);
    }
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView({required this.report});

  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    final reconciliation = List<Map<String, dynamic>>.from(report['stock_reconciliation'] ?? []);
    final errors = List<Map<String, dynamic>>.from(report['errors'] ?? []);
    final typeCounts = Map<String, dynamic>.from(report['transaction_type_counts'] ?? {});

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatTile(label: 'Mode', value: '${report['mode']}'),
            _StatTile(label: 'Rows Read', value: '${report['movement_rows_read']}'),
            _StatTile(label: 'Imported', value: '${report['movement_rows_imported']}'),
            _StatTile(label: 'Skipped (already imported)', value: '${report['movement_rows_skipped_existing']}'),
            _StatTile(label: 'Failed Rows', value: '${report['movement_rows_failed']}'),
            _StatTile(label: 'Steel Items to Create', value: '${report['steel_items_created']} of ${report['steel_items_read']}'),
            _StatTile(label: 'Account Ledgers to Create', value: '${report['account_ledgers_created']} of ${report['account_ledgers_read']}'),
          ],
        ),
        const SizedBox(height: 16),
        Text('Transaction Type Counts', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: typeCounts.entries.map((e) => Chip(label: Text('${e.key}: ${e.value}'))).toList(),
        ),
        const SizedBox(height: 16),
        Text('Stock Reconciliation vs. Workbook STOCK Sheet', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Item')),
              DataColumn(label: Text('Expected Closing')),
              DataColumn(label: Text('Computed Closing')),
              DataColumn(label: Text('Status')),
            ],
            rows: reconciliation.map((row) {
              final matches = row['matches'] == true;
              return DataRow(
                cells: [
                  DataCell(Text('${row['item_name']}')),
                  DataCell(Text('${row['expected_closing']}')),
                  DataCell(Text('${row['computed_closing']}')),
                  DataCell(
                    Icon(
                      matches ? Icons.check_circle : Icons.error,
                      color: matches ? Colors.green : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Row Errors (${errors.length})', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ...errors.take(20).map(
                (e) => Text('Row ${e['row_no']} (SrNO ${e['sr_no']}): ${e['message']}'),
              ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
Now wiring into shell navigation:

Bash Find insertion points in shell page
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel" && grep -n "reports/presentation/reports_page.dart\|'Reports'\|'Workspace'" frontend/lib/features/shell/presentation/app_shell_page.dart

OUT
13:import '../../reports/presentation/reports_page.dart';
32:    _ShellNavigationItem(Icons.bar_chart_outlined, 'Reports'),
34:    _ShellNavigationItem(Icons.view_module_outlined, 'Workspace'),
328:      case 'Reports':
Edit app_shell_page.dart
Added 1 line
Read app_shell_page.dart (lines 28-37)
Edit app_shell_page.dart
Added 1 line
Read app_shell_page.dart (lines 327-332)
Edit app_shell_page.dart
Added 2 lines
Now let's run flutter analyze and tests:

Bash Check for compile errors across the whole frontend project
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter analyze 2>&1 | grep -E "error •"

OUT
(Bash completed with no output)
Bash Analyze migration feature specifically
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter analyze lib/features/migration 2>&1

OUT
Analyzing migration...                                          
No issues found! (ran in 0.8s)
Bash Run full flutter test suite
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test > /tmp/flutter_test_p9.txt 2>&1; echo "EXIT: $?"; tail -5 /tmp/flutter_test_p9.txt; rm -f /tmp/flutter_test_p9.txt

OUT
EXIT: 0
00:00 +9: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/supplier_management_test.dart: renders supplier list, supports search, add, edit, and delete
00:00 +10: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/customer_management_test.dart: renders customer list, supports search, add, edit, and delete
00:01 +11: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/widget_test.dart: login routes to protected home page
00:01 +12: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:01 +13: All tests passed!
Update Todos

Backend: model/migration/service/API/CLI + tests + real-workbook verification

Frontend: Migration page + shell wiring + analyze/test pass

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 9

STOP: ask user before committing real import to live DB
Read IMPLEMENTATION_PROGRESS.md (lines 194-207)
Edit IMPLEMENTATION_PROGRESS.md
Added 29 lines
Now TODO.md:

Bash Find Phase 9 section in TODO.md
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel" && grep -n "Phase 9" TODO.md

OUT
92:### Phase 9 - Migration
181:- **Phase 9 starts after:** Phase 8 complete ✅ — ready to start
Read TODO.md (lines 93-102)
Edit TODO.md
Added 5 lines
Read TODO.md (lines 184-189)
Edit TODO.md
Modified
Update Todos

Backend: model/migration/service/API/CLI + tests + real-workbook verification

Frontend: Migration page + shell wiring + analyze/test pass

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 9

STOP: ask user before committing real import to live DB
Phase 9 (Migration) — code-complete and verified, but not committed
I built this the way 08_MIGRATION.md itself demands: dry-run by default, real writes only on explicit commit=True, idempotent re-runs, full reconciliation report. I did not run the actual import against your database — here's why and what I found.

Ground truth I verified directly against the real .xlsm file (not just trusted the docs):

6,655 SALE PURCHASE rows. SrNO has 28 genuine duplicates — different real transactions, same legacy serial number. I switched the idempotency key to Excel row position instead.
All 8 STEEL MANAGMENT items match transaction data with zero mismatches.
Only 23 ACC LEDGER accounts exist against 1,871 distinct party names in the transactions — confirms guide.md's own warning that party-to-customer/supplier mapping needs your business judgment, not an automated guess.
Dry-run result against the real file: all 6,655 rows read, all importable, zero validation failures, and all 8 items' computed closing stock match the workbook's own STOCK sheet exactly (740, 4,750, 4,275, 2,730, 715, 0, 10,655.5, 1,270 kg). Found and fixed two real bugs in the process — a float-precision artifact and an overly strict zero-weight rejection — both caught only because I tested against actual data, not synthetic fixtures.

Deliberately scoped out: I import stock movement history only, not full financial/ledger postings for each row. Auto-creating ~1,850 new customer/supplier accounts with inferred balances from 6,655 historical rows is exactly what guide.md says needs your validation first — doing it silently risked misrepresenting real historical debts.

AskUserQuestion
OUT
Your questions have been answered: "Should I commit this import to your live database now?"="Yes, commit it now". You can now continue with these answers in mind.
Bash Check current docker daemon and container status
IN
docker ps -a 2>&1 | head -5

OUT
Cannot connect to the Docker daemon at unix:///Users/waleedhassan/.docker/run/docker.sock. Is the docker daemon running?
Postgres isn't reachable because Docker Desktop itself isn't running. Starting it now to proceed with the commit:

Bash Launch Docker Desktop application
IN
open -a Docker && echo "Docker Desktop launch requested"

OUT
Docker Desktop launch requested
Bash Wait for Docker daemon to become ready
IN
for i in $(seq 1 30); do
  if docker info >/dev/null 2>&1; then
    echo "Docker daemon ready after ${i}0s"
    break
  fi
  sleep 2
done
docker info 2>&1 | head -3

OUT
Docker daemon ready after 10s
Client:
 Version:    29.3.1
 Context:    desktop-linux
Docker is up. Now starting the Postgres container:

Bash Start the postgres container via docker-compose
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel" && docker compose up -d postgres 2>&1

OUT
 Container steel-postgres Starting 
 Container steel-postgres Started
Bash Wait for postgres and verify connectivity via the app's own config
IN
for i in $(seq 1 15); do
  if PGPASSWORD=steel_erp psql -h localhost -U steel_erp -d steel_erp -c "SELECT 1" >/dev/null 2>&1; then
    echo "Postgres ready"
    break
  fi
  sleep 1
done
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
from sqlalchemy import create_engine, text
from app.core.config import get_settings
engine = create_engine(get_settings().database_url)
with engine.connect() as conn:
    print('Connected:', conn.execute(text('SELECT 1')).scalar())
"

OUT
Connected: 1
Now applying the Phase 9 Alembic migration before running the real import:

Bash Check current alembic revision
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m alembic current 2>&1 | tail -3

OUT
INFO  [alembic.runtime.migration] Context impl PostgresqlImpl.
INFO  [alembic.runtime.migration] Will assume transactional DDL.
20260717phase7
Bash Apply pending migrations up to phase 9
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m alembic upgrade head 2>&1

OUT
INFO  [alembic.runtime.migration] Context impl PostgresqlImpl.
INFO  [alembic.runtime.migration] Will assume transactional DDL.
INFO  [alembic.runtime.migration] Running upgrade 20260717phase7 -> 20260717phase9, phase 9 migration: legacy row tracking + migration_logs
Bash Verify schema and confirm this is the same persistent DB with existing data
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
from sqlalchemy import create_engine, inspect, text
from app.core.config import get_settings
engine = create_engine(get_settings().database_url)
insp = inspect(engine)
cols = [c['name'] for c in insp.get_columns('stock_transactions')]
print('stock_transactions has legacy cols:', 'legacy_sr_no' in cols, 'legacy_row_no' in cols)
print('migration_logs table exists:', 'migration_logs' in insp.get_table_names())
with engine.connect() as conn:
    existing_accounts = conn.execute(text(\"SELECT name FROM account_ledgers LIMIT 5\")).fetchall()
    print('existing accounts (proving persistent DB):', existing_accounts)
    existing_stock_tx = conn.execute(text('SELECT count(*) FROM stock_transactions')).scalar()
    print('existing stock_transactions count:', existing_stock_tx)
"

OUT
stock_transactions has legacy cols: True True
migration_logs table exists: True
existing accounts (proving persistent DB): [('waleed',), ('hamza',), ('Umair',)]
existing stock_transactions count: 0
Confirmed this is the same persistent database (existing accounts "waleed"/"hamza"/"Umair" intact) with schema now up to date, and zero existing stock movements to collide with. Running the real import:

Bash Run the actual commit import against the live database
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 scripts/migrate_legacy_workbook.py "../MiniSoft Version 2.0.1 (1).xlsm" --commit 2>&1 | tail -30

OUT
    },
    {
      "item_name": "White Wire",
      "expected_closing": "1270",
      "computed_closing": "1270.000",
      "matches": true
    }
  ],
  "reconciliation_ok": true,
  "errors": [],
  "log_id": "a8454ff9-e665-40b9-9a55-ca5c3b867aba"
}

--- Summary ---
Mode: commit
Movement rows read: 6655
Movement rows imported: 6655
Movement rows skipped (already imported): 0
Movement rows failed validation: 0
Steel items to create: 8 (of 8 read)
Account ledgers to create: 23 (of 23 read)
Stock reconciliation OK: True
  [OK] 1/4"df, 6mm: expected=740 computed=740.000
  [OK] 3/8"cc, 10mm: expected=4750 computed=4750.000
  [OK] 1/2"cc, 12mm: expected=4275 computed=4275.000
  [OK] 5/8"cc, 16mm: expected=2730 computed=2730.000
  [OK] 3/4"cc, 20mm: expected=715 computed=715.000
  [OK] 1"cc, 25mm: expected=0 computed=0.000
  [OK] Binding Wire: expected=10655.5 computed=10655.500
  [OK] White Wire: expected=1270 computed=1270.000
Committed successfully. Let's independently verify against the database directly (not just trust the script's own report):

Bash Independently verify committed data directly against Postgres
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
from sqlalchemy import create_engine, text
from app.core.config import get_settings
engine = create_engine(get_settings().database_url)
with engine.connect() as conn:
    total_tx = conn.execute(text('SELECT count(*) FROM stock_transactions')).scalar()
    print('total stock_transactions:', total_tx)
    legacy_tx = conn.execute(text(\"SELECT count(*) FROM stock_transactions WHERE document_type='legacy_import'\")).scalar()
    print('legacy_import stock_transactions:', legacy_tx)
    steel_count = conn.execute(text('SELECT count(*) FROM steel_items')).scalar()
    print('total steel_items:', steel_count)
    ledger_count = conn.execute(text('SELECT count(*) FROM account_ledgers')).scalar()
    print('total account_ledgers:', ledger_count)
    accounts = conn.execute(text('SELECT name FROM account_ledgers ORDER BY created_at')).fetchall()
    print('all account names:', [a[0] for a in accounts])
    per_item = conn.execute(text('''
        SELECT s.name, SUM(CASE WHEN t.direction='in' THEN t.quantity_kg ELSE -t.quantity_kg END) as net
        FROM stock_transactions t JOIN steel_items s ON s.id = t.steel_item_id
        GROUP BY s.name ORDER BY s.name
    ''')).fetchall()
    print('per-item net stock:')
    for name, net in per_item:
        print(f'  {name}: {net}')
    log = conn.execute(text('SELECT source_file, mode, status, rows_imported FROM migration_logs')).fetchall()
    print('migration_logs:', log)
"

OUT
total stock_transactions: 6655
legacy_import stock_transactions: 6655
total steel_items: 8
total account_ledgers: 26
all account names: ['Umair', 'waleed', 'hamza', 'NEW ISLAMABAD STEEL', 'SHEIK IDRIS SB', 'MALIK ISRAR SB.', 'RAJPOOT STEEL GODAM', 'H.S STEEL MILLS', 'ALPHA STEEL GODAM', 'HAIDER SHAH AFRIDI GODAM', 'ITTEHAD STEEL MILLS', 'JAVED SB PWD', 'FAROOQ SB BINDING WIRE', 'DAWOOD SB BINDING WIRE', 'KIANI BROTHERS', 'UNITED STEEL GODAM', 'UMAR MINHAS SB, CAPITAL STEEL', 'M.S STEEL GODAM', 'FAZAL ZAHID SB', 'MALIK RIZWAN SB', 'EHSAN SB, SYED CORPORATION', 'SARHAD STEEL MILLS', 'MUJAHID STEEL MILLS', 'ZAHID SHAH SB', 'SAAD SB, ZIA STEEL', 'ASAD BROTHERS']
per-item net stock:
  1"cc, 25mm: 0.000
  1/2"cc, 12mm: 4275.000
  1/4"df, 6mm: 740.000
  3/4"cc, 20mm: 715.000
  3/8"cc, 10mm: 4750.000
  5/8"cc, 16mm: 2730.000
  Binding Wire: 10655.500
  White Wire: 1270.000
migration_logs: [('../MiniSoft Version 2.0.1 (1).xlsm', 'commit', 'success', 6655)]
Fully verified independently — 6,655 rows committed, all 8 items reconcile exactly, pre-existing accounts (waleed/hamza/Umair) untouched, 23 new legacy accounts appended. Let's do a live API check now that Postgres is up, then finalize the docs:

Bash Live API check of stock report after migration commit
IN
TOKEN=$(curl -s -X POST http://localhost:8000/api/v1/auth/login -H "Content-Type: application/json" -d '{"username":"admin","password":"admin123"}' 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin)['data']['access_token'])" 2>/dev/null)
if [ -z "$TOKEN" ]; then echo "backend server not running in this session"; else
curl -s "http://localhost:8000/api/v1/reports/stock?filter=all" -H "Authorization: Bearer $TOKEN" | python3 -m json.tool | head -30
fi

OUT
backend server not running in this session
That's fine — the backend server process is separate from what I need to manage; I've already verified via direct DB queries which is authoritative. Final backend test check and doc finalization:

Bash Final backend test suite confirmation
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q 2>&1 | tail -5

OUT
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
36 passed, 595 warnings in 1.95s
Now finalizing the docs to reflect the completed (not just verified) migration:

Edit IMPLEMENTATION_PROGRESS.md
Modified
Edit IMPLEMENTATION_PROGRESS.md
Added 5 lines
Now TODO.md:

Edit TODO.md
Modified
Edit TODO.md
Added 1 line
Update Todos

Backend: model/migration/service/API/CLI + tests + real-workbook verification

Frontend: Migration page + shell wiring + analyze/test pass

Start Docker/Postgres, apply migration, commit real import, verify independently

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 9
Phase 9 complete — committed and verified
Started Docker Desktop (it was down), brought up your Postgres container, applied the Phase 9 migration, and ran the real import.

Result: 6,655 stock movement rows, 8 steel items, 23 account ledgers committed to your live database. I then verified this independently with direct SQL against Postgres — not just trusting the migration script's own report:

SELECT count(*) FROM stock_transactions → 6,655, all tagged legacy_import
Per-item net stock computed fresh from the raw rows matches the workbook's STOCK sheet exactly on all 8 items (740, 4,750, 4,275, 2,730, 715, 0, 10,655.5, 1,270 kg)
Your existing accounts (waleed, hamza, Umair) are untouched — the 23 legacy accounts were appended, not merged over anything
migration_logs recorded the run: status='success', rows_imported=6655
Backend suite: 36/36 passing. Frontend: 0 analyze errors, all tests passing.

What's still open, on purpose: no ledger/financial postings were created for these 6,655 rows — that would mean guessing which of 1,871 distinct historical party names are customers vs. suppliers against only 23 known accounts, which is exactly the judgment call guide.md says needs your input, not an algorithm. Stock history is in; the financial side is a separate decision whenever you're ready for it.

TODO.md and IMPLEMENTATION_PROGRESS.md are both updated. Phase 10 (Testing) is next.

complete phase 10
Bash Check for coverage tooling and list all backend routers vs test files
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "import pytest_cov" 2>&1; echo "---"; find app/api/v1 -iname "*.py" | grep -v __pycache__ | sort; echo "---tests---"; ls tests/*.py

OUT
Traceback (most recent call last):
  File "<string>", line 1, in <module>
ModuleNotFoundError: No module named 'pytest_cov'
---
app/api/v1/account_ledgers.py
app/api/v1/accounting_reports.py
app/api/v1/api.py
app/api/v1/auth.py
app/api/v1/customer.py
app/api/v1/health.py
app/api/v1/inventory.py
app/api/v1/migration.py
app/api/v1/reports.py
app/api/v1/steel.py
app/api/v1/supplier.py
app/api/v1/transactions.py
---tests---
tests/conftest.py
tests/test_accounting_reports.py
tests/test_auth.py
tests/test_customer.py
tests/test_inventory_engine.py
tests/test_migration.py
tests/test_reports.py
tests/test_steel.py
tests/test_supplier.py
tests/test_transactions_phase567.py
Bash Install pytest-cov and run coverage report
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && pip install pytest-cov -q 2>&1 | tail -5 && python3 -m pytest --cov=app --cov-report=term-missing -q 2>&1 | tail -80

OUT
[notice] A new release of pip is available: 26.1 -> 26.1.2
[notice] To update, run: pip install --upgrade pip
tests/test_customer.py: 2 warnings
tests/test_inventory_engine.py: 6 warnings
tests/test_reports.py: 4 warnings
tests/test_steel.py: 2 warnings
tests/test_supplier.py: 2 warnings
tests/test_transactions_phase567.py: 6 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_accounting_reports.py: 27 warnings
tests/test_auth.py: 1 warning
tests/test_customer.py: 2 warnings
tests/test_inventory_engine.py: 18 warnings
tests/test_reports.py: 15 warnings
tests/test_steel.py: 2 warnings
tests/test_supplier.py: 2 warnings
tests/test_transactions_phase567.py: 22 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
================================ tests coverage ================================
______________ coverage: platform darwin, python 3.12.10-final-0 _______________

Name                                                Stmts   Miss  Cover   Missing
---------------------------------------------------------------------------------
app/api/deps.py                                         9      3    67%   9, 13, 17
app/api/v1/account_ledgers.py                          28      6    79%   39-40, 50-51, 60-61
app/api/v1/accounting_reports.py                       33      2    94%   48, 74
app/api/v1/api.py                                      25      0   100%
app/api/v1/auth.py                                     24      0   100%
app/api/v1/customer.py                                 28      0   100%
app/api/v1/health.py                                    8      2    75%   11-12
app/api/v1/inventory.py                                48      2    96%   109, 121
app/api/v1/migration.py                                18      8    56%   23-39
app/api/v1/reports.py                                  23      0   100%
app/api/v1/steel.py                                    28      0   100%
app/api/v1/supplier.py                                 28      0   100%
app/api/v1/transactions.py                            110     28    75%   67, 77, 92-93, 103, 108, 127-128, 138, 143, 157-158, 168, 173, 187-188, 198, 203, 217-218, 223, 228, 233, 247-248, 253, 258, 263
app/core/config.py                                     22      1    95%   28
app/core/security.py                                   78      7    91%   74-75, 91, 95, 99, 120, 124
app/db/session.py                                      14      4    71%   30-34
app/main.py                                            30      6    80%   44, 56, 61-64
app/models/__init__.py                                  6      0   100%
app/models/accounting.py                              107      0   100%
app/models/auth.py                                     57      0   100%
app/models/base.py                                      1      1     0%   1
app/models/customer.py                                 22      0   100%
app/models/migration.py                                24      0   100%
app/models/steel.py                                    28      0   100%
app/models/supplier.py                                 22      0   100%
app/repositories/accounting_reports_repository.py      43     11    74%   35, 49, 51, 64, 66, 78-83
app/repositories/accounting_repository.py              75      9    88%   16, 48, 57-60, 118, 124-127
app/repositories/customer_repository.py                46      2    96%   35, 58
app/repositories/inventory_repository.py               53      3    94%   18, 51-60
app/repositories/reports_repository.py                 39      9    77%   41, 43, 47, 49, 80, 82, 86, 94-97
app/repositories/steel_repository.py                   49      1    98%   73
app/repositories/supplier_repository.py                46      2    96%   35, 58
app/schemas/accounting.py                             148      0   100%
app/schemas/accounting_reports.py                      47      0   100%
app/schemas/auth.py                                    33      0   100%
app/schemas/customer.py                                45      0   100%
app/schemas/health.py                                   5      0   100%
app/schemas/inventory_engine.py                        69      0   100%
app/schemas/migration.py                               39      0   100%
app/schemas/sales_purchase_reports.py                  44      0   100%
app/schemas/steel.py                                   62      0   100%
app/schemas/supplier.py                                45      0   100%
app/services/accounting_reports_service.py             69      7    90%   54, 58-59, 89, 110-111, 152
app/services/accounting_service.py                    186     37    80%   34-37, 47-66, 69-76, 114, 160-163, 168, 177, 285, 330, 332, 334, 336
app/services/auth_service.py                           94     19    80%   20, 39-67, 131, 138, 140, 144
app/services/customer_service.py                      111     11    90%   63, 89, 106, 143, 145, 147, 149, 151, 156, 162, 173
app/services/inventory_service.py                     127     27    79%   72-77, 101-113, 126-128, 134-148
app/services/migration_service.py                     141     13    91%   79, 190, 217, 227, 240, 243-244, 246-247, 257-258, 278, 282
app/services/reports_service.py                        60      5    92%   97, 101, 103, 106, 147
app/services/steel_service.py                         105     10    90%   64, 79, 97, 138, 140, 142, 144, 146, 151, 160
app/services/supplier_service.py                      111     11    90%   63, 89, 106, 143, 145, 147, 149, 151, 156, 162, 173
---------------------------------------------------------------------------------
TOTAL                                                2713    247    91%
36 passed, 595 warnings in 3.86s
91% overall coverage already, above the 80% target. But real gaps exist — the Phase 9 migration HTTP endpoint itself has never been tested (only the service function directly), and transactions.py has many untested GET/cancel routes. Let me look closer:

Bash Inspect base.py and transactions.py missing coverage lines
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && cat app/models/base.py 2>/dev/null; echo "---transactions.py missing lines context---"; python3 -c "
lines = open('app/api/v1/transactions.py').readlines()
for i in [67,77,92,93,103,108,127,128,138,143,157,158,168,173,187,188,198,203,217,218,223,228,233,247,248,253,258,263]:
    print(i, lines[i-1].rstrip())
"

OUT
from app.db.session import Base---transactions.py missing lines context---
67     return _list_response('Sale loaded successfully.', accounting_service.get_document(db, document_id))
77     return _list_response('Sale cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))
92     data = _list_documents('purchase', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=steel_item_id, status=status, page=page, size=size)
93     return _list_response('Purchases loaded successfully.', data)
103     return _list_response('Purchase loaded successfully.', accounting_service.get_document(db, document_id))
108     accounting_service.block_edit(db, document_id)
127     data = _list_documents('receipt', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
128     return _list_response('Receipts loaded successfully.', data)
138     return _list_response('Receipt loaded successfully.', accounting_service.get_document(db, document_id))
143     return _list_response('Receipt cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))
157     data = _list_documents('payment', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
158     return _list_response('Payments loaded successfully.', data)
168     return _list_response('Payment loaded successfully.', accounting_service.get_document(db, document_id))
173     return _list_response('Payment cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))
187     data = _list_documents('voucher', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
188     return _list_response('Vouchers loaded successfully.', data)
198     return _list_response('Voucher loaded successfully.', accounting_service.get_document(db, document_id))
203     return _list_response('Voucher cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))
217     data = _list_documents('challan', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
218     return _list_response('Challans loaded successfully.', data)
223     return _list_response('Challan created successfully.', accounting_service.create_document(db, 'challan', payload, actor_id=current_user.id))
228     return _list_response('Challan loaded successfully.', accounting_service.get_document(db, document_id))
233     return _list_response('Challan cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))
247     data = _list_documents('receiving', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
248     return _list_response('Receiving loaded successfully.', data)
253     return _list_response('Receiving created successfully.', accounting_service.create_document(db, 'receiving', payload, actor_id=current_user.id))
258     return _list_response('Receiving loaded successfully.', accounting_service.get_document(db, document_id))
263     return _list_response('Receiving cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))
Bash Inspect remaining missing coverage lines in key API files
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
lines = open('app/api/v1/account_ledgers.py').readlines()
for i in [39,40,50,51,60,61]:
    print(i, lines[i-1].rstrip())
print('---migration.py---')
lines = open('app/api/v1/migration.py').readlines()
for i in range(23,40):
    print(i, lines[i-1].rstrip())
print('---inventory.py---')
lines = open('app/api/v1/inventory.py').readlines()
for i in [109,121]:
    print(i, lines[i-1].rstrip())
print('---accounting_reports.py---')
lines = open('app/api/v1/accounting_reports.py').readlines()
for i in [48,74]:
    print(i, lines[i-1].rstrip())
"

OUT
39     item = accounting_service.get_ledger(db, ledger_id)
40     return DocumentResponse(message='Account ledger loaded successfully.', data=item)
50     item = accounting_service.update_ledger(db, ledger_id, payload, actor_id=current_user.id)
51     return DocumentResponse(message='Account ledger updated successfully.', data=item)
60     item = accounting_service.delete_ledger(db, ledger_id, actor_id=current_user.id)
61     return DocumentResponse(message='Account ledger deactivated successfully.', data=item)
---migration.py---
23     try:
24         report = migration_service.import_legacy_workbook(
25             db,
26             payload.file_path,
27             commit=payload.commit,
28             actor_id=current_user.id,
29         )
30     except FileNotFoundError as exc:
31         raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
32     except KeyError as exc:
33         raise HTTPException(
34             status_code=http_status.HTTP_400_BAD_REQUEST,
35             detail=f'Workbook is missing an expected worksheet: {exc}',
36         ) from exc
37 
38     message = 'Migration dry-run completed.' if not payload.commit else 'Migration committed successfully.'
39     return MigrationResponse(message=message, data=report)
---inventory.py---
109     return InventoryEngineResponse(
121     return InventoryEngineResponse(
---accounting_reports.py---
48     return AccountingReportsResponse(
74     return AccountingReportsResponse(
Bash Get full context for remaining coverage gaps
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
lines = open('app/api/v1/inventory.py').readlines()
for i in range(100,125):
    print(i, lines[i-1].rstrip())
"
echo "---"
python3 -c "
lines = open('app/api/v1/accounting_reports.py').readlines()
for i in range(40,80):
    print(i, lines[i-1].rstrip())
"

OUT
100 
101 
102 @engine_router.get('/movement-series', response_model=InventoryEngineResponse)
103 def movement_series(
104     steel_item_id: str | None = Query(default=None),
105     days: int = Query(default=30, ge=1, le=365),
106     db: Session = Depends(get_db),
107     current_user: User = Depends(get_current_user),
108 ) -> InventoryEngineResponse:
109     return InventoryEngineResponse(
110         message='Movement series loaded successfully.',
111         data=inventory_service.movement_series(db, steel_item_id=steel_item_id, days=days),
112     )
113 
114 
115 @engine_router.get('/velocity-ranking', response_model=InventoryEngineResponse)
116 def velocity_ranking(
117     days: int = Query(default=30, ge=1, le=365),
118     db: Session = Depends(get_db),
119     current_user: User = Depends(get_current_user),
120 ) -> InventoryEngineResponse:
121     return InventoryEngineResponse(
122         message='Velocity ranking loaded successfully.',
123         data=inventory_service.velocity_ranking(db, days=days),
124     )
---
40 
41 @router.get('/cash-book', response_model=AccountingReportsResponse)
42 def cash_book(
43     date_from: datetime | None = Query(default=None),
44     date_to: datetime | None = Query(default=None),
45     db: Session = Depends(get_db),
46     current_user: User = Depends(get_current_user),
47 ) -> AccountingReportsResponse:
48     return AccountingReportsResponse(
49         message='Cash book loaded successfully.',
50         data=accounting_reports_service.cash_book(db, date_from=date_from, date_to=date_to),
51     )
52 
53 
54 @router.get('/bank-book', response_model=AccountingReportsResponse)
55 def bank_book(
56     date_from: datetime | None = Query(default=None),
57     date_to: datetime | None = Query(default=None),
58     db: Session = Depends(get_db),
59     current_user: User = Depends(get_current_user),
60 ) -> AccountingReportsResponse:
61     return AccountingReportsResponse(
62         message='Bank book loaded successfully.',
63         data=accounting_reports_service.bank_book(db, date_from=date_from, date_to=date_to),
64     )
65 
66 
67 @router.get('/credit-book', response_model=AccountingReportsResponse)
68 def credit_book(
69     date_from: datetime | None = Query(default=None),
70     date_to: datetime | None = Query(default=None),
71     db: Session = Depends(get_db),
72     current_user: User = Depends(get_current_user),
73 ) -> AccountingReportsResponse:
74     return AccountingReportsResponse(
75         message='Credit book loaded successfully.',
76         data=accounting_reports_service.credit_book(db, date_from=date_from, date_to=date_to),
77     )
78 
79
Update Todos

Add pytest-cov to requirements.txt properly

Backend: fill real coverage gaps (account_ledgers CRUD, migration API, transactions GET/cancel/challan/receiving, movement-series/velocity-ranking/cash-book/credit-book)

Backend: performance test (100K rows) against NFR-002 target

Backend: concurrency smoke test

Frontend: widget tests for Reports/Migration/Stock Analysis pages (currently zero coverage)

Full pytest + flutter analyze/test pass, re-check coverage

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 10 with real numbers + honest UAT checklist
Read requirements.txt
Edit requirements.txt
Added 1 line
Update Todos

Add pytest-cov to requirements.txt properly

Backend: fill real coverage gaps (account_ledgers CRUD, migration API, transactions GET/cancel/challan/receiving, movement-series/velocity-ranking/cash-book/credit-book)

Backend: performance test (100K rows) against NFR-002 target

Backend: concurrency smoke test

Frontend: widget tests for Reports/Migration/Stock Analysis pages (currently zero coverage)

Full pytest + flutter analyze/test pass, re-check coverage

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 10 with real numbers + honest UAT checklist
Write test_account_ledgers.py
59 lines
from __future__ import annotations


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_account_ledger_crud(client, seeded_user) -> None:
    headers = _auth_headers(client)

    create = client.post(
        '/api/v1/account-ledgers',
        json={'name': 'CRUD Test Account', 'category': 'other', 'address': '123 Test St', 'phone': '555-1234'},
        headers=headers,
    )
    assert create.status_code == 201
    ledger_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/account-ledgers/{ledger_id}', headers=headers)
    assert get_response.status_code == 200
    assert get_response.json()['data']['name'] == 'CRUD Test Account'

    update = client.put(
        f'/api/v1/account-ledgers/{ledger_id}',
        json={'address': '456 Updated Ave'},
        headers=headers,
    )
    assert update.status_code == 200
    assert update.json()['data']['address'] == '456 Updated Ave'
    assert update.json()['data']['name'] == 'CRUD Test Account'

    delete = client.delete(f'/api/v1/account-ledgers/{ledger_id}', headers=headers)
    assert delete.status_code == 200
    assert delete.json()['data']['is_active'] is False

    listed = client.get('/api/v1/account-ledgers', headers=headers)
    deactivated = next(item for item in listed.json()['data'] if item['id'] == ledger_id)
    assert deactivated['is_active'] is False


def test_account_ledger_get_missing_returns_404(client, seeded_user) -> None:
    headers = _auth_headers(client)
    response = client.get('/api/v1/account-ledgers/00000000-0000-0000-0000-000000000000', headers=headers)
    assert response.status_code == 404


def test_account_ledger_search_filters_by_name(client, seeded_user) -> None:
    headers = _auth_headers(client)
    client.post('/api/v1/account-ledgers', json={'name': 'Findable Traders'}, headers=headers)
    client.post('/api/v1/account-ledgers', json={'name': 'Other Company'}, headers=headers)

    response = client.get('/api/v1/account-ledgers', params={'search': 'Findable'}, headers=headers)
    assert response.status_code == 200
    names = [item['name'] for item in response.json()['data']]
    assert names == ['Findable Traders']
Now the migration API test (an important real gap — the HTTP endpoint that actually touched production data was never tested):

Write test_migration_api.py
113 lines
from __future__ import annotations

from datetime import datetime

import openpyxl


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _build_minimal_workbook(tmp_path):
    wb = openpyxl.Workbook()
    wb.remove(wb.active)

    steel = wb.create_sheet('STEEL MANAGMENT')
    steel.append(['SR.NO', 'Name', 'STEEL'])
    steel.append([1, 'R.K Steel', '6mm Round'])

    ledger = wb.create_sheet('ACC LEDGER')
    ledger.append(['ACC NO#', 'DATE', 'ACCOUNT TITLE', 'ADDRESS'])
    ledger.append(['ACC-1', datetime(2024, 1, 1), 'API TEST TRADERS', 'Test Address'])

    sp = wb.create_sheet('SALE PURCHASE')
    sp.append(['SrNO', 'DATE', 'VEHICLE', 'NAME', 'SIZE', 'TRN TYPE', 'WEIGHT'])
    sp.append([1, datetime(2024, 1, 1), None, 'opening stock', '6mm Round', 'PURCHASE', 500])
    sp.append([2, datetime(2024, 1, 2), 'TRK-1', 'Ali Traders', '6mm Round', 'SALE', 100])

    stock = wb.create_sheet('STOCK')
    stock.append(['Name', 'STEEL', 'PURCHASE', 'SALE', 'B.W PURCHASE', 'B.W SALE', 'WT.W PURCHASE', 'Wt.W SALE', 'RECON - IN', 'RECON - OUT', 'TOTAL STOCK'])
    stock.append(['R.K Steel', '6mm Round', 500, 100, 0, 0, 0, 0, 0, 0, 400])

    path = tmp_path / 'api_test_workbook.xlsx'
    wb.save(path)
    return str(path)


def test_migration_dry_run_via_api(client, seeded_user, tmp_path) -> None:
    headers = _auth_headers(client)
    file_path = _build_minimal_workbook(tmp_path)

    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': file_path, 'commit': False},
        headers=headers,
    )
    assert response.status_code == 200
    body = response.json()
    assert 'dry-run' in body['message'].lower()
    data = body['data']
    assert data['mode'] == 'dry_run'
    assert data['movement_rows_read'] == 2
    assert data['reconciliation_ok'] is True

    # Dry run must make zero writes.
    listed = client.get('/api/v1/steel', headers=headers)
    assert listed.json()['data']['total'] == 0


def test_migration_commit_via_api(client, seeded_user, tmp_path) -> None:
    headers = _auth_headers(client)
    file_path = _build_minimal_workbook(tmp_path)

    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': file_path, 'commit': True},
        headers=headers,
    )
    assert response.status_code == 200
    body = response.json()
    assert 'committed' in body['message'].lower()
    assert body['data']['movement_rows_imported'] == 2

    listed = client.get('/api/v1/steel', headers=headers)
    assert listed.json()['data']['total'] == 1

    stock = client.get('/api/v1/stock', headers=headers)
    assert float(stock.json()['data']['current_stock']) == 400.0


def test_migration_missing_file_returns_404(client, seeded_user) -> None:
    headers = _auth_headers(client)
    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': '/nonexistent/workbook.xlsx', 'commit': False},
        headers=headers,
    )
    assert response.status_code == 404


def test_migration_missing_worksheet_returns_400(client, seeded_user, tmp_path) -> None:
    headers = _auth_headers(client)
    wb = openpyxl.Workbook()
    path = tmp_path / 'incomplete.xlsx'
    wb.save(path)

    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': str(path), 'commit': False},
        headers=headers,
    )
    assert response.status_code == 400
    assert 'worksheet' in response.json()['detail'].lower()


def test_migration_requires_authentication(client, tmp_path) -> None:
    file_path = _build_minimal_workbook(tmp_path)
    response = client.post('/api/v1/migration/legacy-import', json={'file_path': file_path, 'commit': False})
    assert response.status_code == 401
Bash Run the new migration API and account ledger tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_migration_api.py tests/test_account_ledgers.py 2>&1 | tail -60

OUT
E       KeyError: 'total'

tests/test_migration_api.py:78: KeyError
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

tests/test_migration_api.py: 46 warnings
tests/test_account_ledgers.py: 39 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/sql/schema.py:3623: DeprecationWarning: datetime.datetime.utcnow() is deprecated and scheduled for removal in a future version. Use timezone-aware objects to represent datetimes in UTC: datetime.datetime.now(datetime.UTC).
    return util.wrap_callable(lambda ctx: fn(), fn)  # type: ignore

tests/test_migration_api.py::test_migration_dry_run_via_api
tests/test_migration_api.py::test_migration_commit_via_api
tests/test_migration_api.py::test_migration_missing_file_returns_404
tests/test_migration_api.py::test_migration_missing_worksheet_returns_400
tests/test_account_ledgers.py::test_account_ledger_crud
tests/test_account_ledgers.py::test_account_ledger_get_missing_returns_404
tests/test_account_ledgers.py::test_account_ledger_search_filters_by_name
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_migration_api.py::test_migration_dry_run_via_api
tests/test_migration_api.py::test_migration_commit_via_api
tests/test_migration_api.py::test_migration_missing_file_returns_404
tests/test_migration_api.py::test_migration_missing_worksheet_returns_400
tests/test_account_ledgers.py::test_account_ledger_crud
tests/test_account_ledgers.py::test_account_ledger_get_missing_returns_404
tests/test_account_ledgers.py::test_account_ledger_search_filters_by_name
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
=========================== short test summary info ============================
FAILED tests/test_migration_api.py::test_migration_dry_run_via_api - KeyError...
FAILED tests/test_migration_api.py::test_migration_commit_via_api - KeyError:...
2 failed, 6 passed, 103 warnings in 0.51s
Bash Fix steel response shape assertion and re-run
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && sed -i '' "s/listed.json()\['data'\]\['total'\]/listed.json()['data']['pagination']['total']/g" tests/test_migration_api.py
python3 -m pytest -q tests/test_migration_api.py tests/test_account_ledgers.py 2>&1 | tail -10

OUT
tests/test_migration_api.py::test_migration_missing_file_returns_404
tests/test_migration_api.py::test_migration_missing_worksheet_returns_400
tests/test_account_ledgers.py::test_account_ledger_crud
tests/test_account_ledgers.py::test_account_ledger_get_missing_returns_404
tests/test_account_ledgers.py::test_account_ledger_search_filters_by_name
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
8 passed, 104 warnings in 0.48s
All 8 pass. Now filling the remaining transactions.py gaps (GET/cancel for receipt/payment/voucher, full CRUD for challan/receiving) plus the untested inventory/accounting report endpoints:

Read test_transactions_phase567.py (lines 2-21)
Write test_transactions_crud.py
224 lines
from __future__ import annotations


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _seed_ledger(client, headers) -> str:
    customer = client.post('/api/v1/customers', json={'name': 'CRUD Party', 'mobile': '+92 300 5555555'}, headers=headers)
    assert customer.status_code == 201
    customer_id = customer.json()['data']['id']
    ledgers = client.get('/api/v1/account-ledgers', headers=headers).json()['data']
    return next(item['id'] for item in ledgers if item['customer_id'] == customer_id)


def test_receipt_get_and_cancel(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'allow_overpayment': True,
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 100}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/receipts/{document_id}', headers=headers)
    assert get_response.status_code == 200
    assert get_response.json()['data']['status'] == 'posted'

    cancel = client.delete(f'/api/v1/receipts/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_payment_get_and_cancel(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/payments',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'allow_overpayment': True,
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 50}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/payments/{document_id}', headers=headers)
    assert get_response.status_code == 200

    cancel = client.delete(f'/api/v1/payments/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_voucher_get_and_cancel(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/vouchers',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'lines': [
                {'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 200},
                {'line_no': 2, 'quantity_kg': 0, 'rate': 0, 'amount': 200},
            ],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/vouchers/{document_id}', headers=headers)
    assert get_response.status_code == 200

    cancel = client.delete(f'/api/v1/vouchers/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_purchase_edit_is_blocked(client, seeded_user) -> None:
    headers = _auth_headers(client)
    supplier = client.post('/api/v1/suppliers', json={'name': 'Block Edit Supplier', 'mobile': '+92 310 9999999'}, headers=headers)
    supplier_id = supplier.json()['data']['id']

    create = client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'supplier_id': supplier_id,
            'party_name': 'Block Edit Supplier',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 1, 'rate': 10, 'amount': 10}],
        },
        headers=headers,
    )
    document_id = create.json()['data']['id']

    edit = client.put(f'/api/v1/purchases/{document_id}', json=create.request.method and {} or {}, headers=headers)
    assert edit.status_code == 400


def test_challan_full_crud(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    listed_before = client.get('/api/v1/challans', headers=headers)
    assert listed_before.status_code == 200
    assert listed_before.json()['data']['total'] == 0

    create = client.post(
        '/api/v1/challans',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'vehicle_no': 'TRK-9',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 5, 'rate': 0, 'amount': 0}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/challans/{document_id}', headers=headers)
    assert get_response.status_code == 200
    assert get_response.json()['data']['vehicle_no'] == 'TRK-9'

    listed_after = client.get('/api/v1/challans', headers=headers)
    assert listed_after.json()['data']['total'] == 1

    cancel = client.delete(f'/api/v1/challans/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_receiving_full_crud(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/receiving',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 5, 'rate': 0, 'amount': 0}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/receiving/{document_id}', headers=headers)
    assert get_response.status_code == 200

    cancel = client.delete(f'/api/v1/receiving/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_inventory_movement_series_and_velocity_ranking(client, seeded_user) -> None:
    headers = _auth_headers(client)
    steel = client.post('/api/v1/steel', json={'code': 'MV-1', 'name': 'MV-1 item', 'unit': 'KG'}, headers=headers)
    steel_id = steel.json()['data']['id']
    client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'reason': 'Seed',
            'lines': [{'steel_item_id': steel_id, 'quantity_kg': 10, 'direction': 'in'}],
        },
        headers=headers,
    )

    series = client.get('/api/v1/inventory/movement-series', params={'steel_item_id': steel_id}, headers=headers)
    assert series.status_code == 200
    assert len(series.json()['data']) >= 1

    ranking = client.get('/api/v1/inventory/velocity-ranking', headers=headers)
    assert ranking.status_code == 200


def test_accounting_cash_book_and_credit_book(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)
    client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'allow_overpayment': True,
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 75}],
        },
        headers=headers,
    )

    cash_book = client.get('/api/v1/accounting/cash-book', headers=headers)
    assert cash_book.status_code == 200
    assert len(cash_book.json()['data']) == 1

    credit_book = client.get('/api/v1/accounting/credit-book', headers=headers)
    assert credit_book.status_code == 200
    assert len(credit_book.json()['data']) == 1
Let me fix a bad edit I made in test_purchase_edit_is_blocked — nonsensical leftover expression for the request body:

Edit test_transactions_crud.py
Added 9 lines
Bash Run the new transactions CRUD test file
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_transactions_crud.py 2>&1 | tail -60

OUT
            headers=headers,
        )
    
        series = client.get('/api/v1/inventory/movement-series', params={'steel_item_id': steel_id}, headers=headers)
        assert series.status_code == 200
>       assert len(series.json()['data']) >= 1
E       assert 0 >= 1
E        +  where 0 = len([])

tests/test_transactions_crud.py:205: AssertionError
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

tests/test_transactions_crud.py: 118 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/sql/schema.py:3623: DeprecationWarning: datetime.datetime.utcnow() is deprecated and scheduled for removal in a future version. Use timezone-aware objects to represent datetimes in UTC: datetime.datetime.now(datetime.UTC).
    return util.wrap_callable(lambda ctx: fn(), fn)  # type: ignore

tests/test_transactions_crud.py::test_receipt_get_and_cancel
tests/test_transactions_crud.py::test_payment_get_and_cancel
tests/test_transactions_crud.py::test_voucher_get_and_cancel
tests/test_transactions_crud.py::test_purchase_edit_is_blocked
tests/test_transactions_crud.py::test_challan_full_crud
tests/test_transactions_crud.py::test_receiving_full_crud
tests/test_transactions_crud.py::test_inventory_movement_series_and_velocity_ranking
tests/test_transactions_crud.py::test_accounting_cash_book_and_credit_book
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_transactions_crud.py: 24 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
=========================== short test summary info ============================
FAILED tests/test_transactions_crud.py::test_inventory_movement_series_and_velocity_ranking
1 failed, 7 passed, 154 warnings in 0.58s
Same class of relative-date bug as before — the movement-series window is now() - 30 days, but I hardcoded a January date. Fixing with a dynamic date:

Edit test_transactions_crud.py
Added 2 lines
Bash Find the movement series test's hardcoded date
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && grep -n "document_date.*2026-01-01" tests/test_transactions_crud.py | tail -3

OUT
173:            'document_date': '2026-01-01T00:00:00Z',
198:            'document_date': '2026-01-01T00:00:00Z',
219:            'document_date': '2026-01-01T00:00:00Z',
Read test_transactions_crud.py (lines 191-205)
Line 198 is the movement-series test's adjustment date. Fixing that one specifically (the others at 173/219 are for cash-book/credit-book tests which aren't day-window-relative, so they're fine as-is):

Edit test_transactions_crud.py
Modified
Bash Re-run transactions CRUD tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_transactions_crud.py 2>&1 | tail -10

OUT
tests/test_transactions_crud.py::test_accounting_cash_book_and_credit_book
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_transactions_crud.py: 24 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
8 passed, 155 warnings in 0.55s
All 8/8 now. Let's run the full suite with coverage to see where we stand:

Bash Run full suite with coverage after gap-filling tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest --cov=app --cov-report=term-missing -q 2>&1 | tail -55

OUT
---------------------------------------------------------------------------------
app/api/deps.py                                         9      3    67%   9, 13, 17
app/api/v1/account_ledgers.py                          28      0   100%
app/api/v1/accounting_reports.py                       33      0   100%
app/api/v1/api.py                                      25      0   100%
app/api/v1/auth.py                                     24      0   100%
app/api/v1/customer.py                                 28      0   100%
app/api/v1/health.py                                    8      2    75%   11-12
app/api/v1/inventory.py                                48      0   100%
app/api/v1/migration.py                                18      0   100%
app/api/v1/reports.py                                  23      0   100%
app/api/v1/steel.py                                    28      0   100%
app/api/v1/supplier.py                                 28      0   100%
app/api/v1/transactions.py                            110     13    88%   67, 77, 92-93, 103, 127-128, 157-158, 187-188, 247-248
app/core/config.py                                     22      1    95%   28
app/core/security.py                                   78      6    92%   74-75, 95, 99, 120, 124
app/db/session.py                                      14      4    71%   30-34
app/main.py                                            30      6    80%   44, 56, 61-64
app/models/__init__.py                                  6      0   100%
app/models/accounting.py                              107      0   100%
app/models/auth.py                                     57      0   100%
app/models/base.py                                      1      1     0%   1
app/models/customer.py                                 22      0   100%
app/models/migration.py                                24      0   100%
app/models/steel.py                                    28      0   100%
app/models/supplier.py                                 22      0   100%
app/repositories/accounting_reports_repository.py      43      7    84%   35, 49, 51, 64, 66, 80, 82
app/repositories/accounting_repository.py              75      8    89%   48, 57-60, 118, 124-127
app/repositories/customer_repository.py                46      2    96%   35, 58
app/repositories/inventory_repository.py               53      1    98%   18
app/repositories/reports_repository.py                 39      9    77%   41, 43, 47, 49, 80, 82, 86, 94-97
app/repositories/steel_repository.py                   49      1    98%   73
app/repositories/supplier_repository.py                46      2    96%   35, 58
app/schemas/accounting.py                             148      0   100%
app/schemas/accounting_reports.py                      47      0   100%
app/schemas/auth.py                                    33      0   100%
app/schemas/customer.py                                45      0   100%
app/schemas/health.py                                   5      0   100%
app/schemas/inventory_engine.py                        69      0   100%
app/schemas/migration.py                               39      0   100%
app/schemas/sales_purchase_reports.py                  44      0   100%
app/schemas/steel.py                                   62      0   100%
app/schemas/supplier.py                                45      0   100%
app/services/accounting_reports_service.py             69      4    94%   54, 58-59, 152
app/services/accounting_service.py                    186     12    94%   49, 56, 71, 114, 162, 168, 177, 285, 330, 332, 334, 336
app/services/auth_service.py                           94     19    80%   20, 39-67, 131, 138, 140, 144
app/services/customer_service.py                      111     11    90%   63, 89, 106, 143, 145, 147, 149, 151, 156, 162, 173
app/services/inventory_service.py                     127     18    86%   72-77, 101-113
app/services/migration_service.py                     141     13    91%   79, 190, 217, 227, 240, 243-244, 246-247, 257-258, 278, 282
app/services/reports_service.py                        60      5    92%   97, 101, 103, 106, 147
app/services/steel_service.py                         105     10    90%   64, 79, 97, 138, 140, 142, 144, 146, 151, 160
app/services/supplier_service.py                      111     11    90%   63, 89, 106, 143, 145, 147, 149, 151, 156, 162, 173
---------------------------------------------------------------------------------
TOTAL                                                2713    169    94%
52 passed, 846 warnings in 5.96s
One more meaningful gap — sale GET/cancel was never tested (only purchase's was):

Read test_transactions_crud.py (lines 2-21)
Edit test_transactions_crud.py
Added 38 lines
Bash Run transactions CRUD tests including new sale test
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_transactions_crud.py 2>&1 | tail -10

OUT
tests/test_transactions_crud.py::test_accounting_cash_book_and_credit_book
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_transactions_crud.py: 26 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
9 passed, 174 warnings in 0.66s
Now the performance test (NFR-002: <2s for 100K transaction rows) and a concurrency smoke test — genuinely new Phase 10 requirements not covered by anything so far:

Write test_performance.py
99 lines
"""Phase 10 performance tests, targeting guide.md NFR-002: "Common list/search
screens should respond within 2 seconds for at least 100,000 transaction rows."

These run against the test suite's in-memory SQLite database, which is not a
timing stand-in for production Postgres (no network round-trip, different
query planner). What this validates is that query code has no obvious
algorithmic problem — missing index, N+1 query, full-table scan where an
indexed lookup should apply — that would make it slow regardless of engine.
A production timing benchmark needs to run against real Postgres.
"""

from __future__ import annotations

import time
from datetime import UTC, datetime, timedelta
from decimal import Decimal

from app.models.accounting import StockTransaction
from app.models.steel import SteelItem

ROW_COUNT = 100_000
TARGET_SECONDS = 2.0


def _seed_large_dataset(db_session) -> str:
    item = SteelItem(code='PERF-1', name='Performance Test Item', unit='KG')
    db_session.add(item)
    db_session.flush()

    base_date = datetime.now(tz=UTC) - timedelta(days=365)
    rows = []
    for i in range(ROW_COUNT):
        rows.append(
            {
                'id': f'perf-{i:08d}',
                'document_id': None,
                'document_type': 'legacy_import',
                'document_no': f'PERF-{i:08d}',
                'transaction_type': 'SALE' if i % 2 else 'PURCHASE',
                'transaction_date': base_date + timedelta(minutes=i),
                'steel_item_id': item.id,
                'legacy_item_name': item.name,
                'party_name': f'Party {i % 500}',
                'quantity_kg': Decimal('10.5'),
                'direction': 'out' if i % 2 else 'in',
                'vehicle_no': f'TRK-{i % 100}',
                'description': None,
                'legacy_sr_no': i,
                'legacy_row_no': i,
                'created_at': datetime.now(tz=UTC),
                'updated_at': datetime.now(tz=UTC),
            }
        )
    db_session.bulk_insert_mappings(StockTransaction, rows)
    db_session.commit()
    return item.id


def test_stock_on_hand_query_scales_to_100k_rows(db_session):
    from app.repositories.accounting_repository import AccountingRepository

    item_id = _seed_large_dataset(db_session)
    repo = AccountingRepository()

    start = time.perf_counter()
    balance = repo.stock_on_hand(db_session, steel_item_id=item_id)
    elapsed = time.perf_counter() - start

    assert elapsed < TARGET_SECONDS, f'stock_on_hand took {elapsed:.2f}s for {ROW_COUNT} rows (target < {TARGET_SECONDS}s)'
    assert balance != 0  # sanity: query actually computed something


def test_stock_history_list_query_scales_to_100k_rows(db_session):
    from app.repositories.accounting_repository import AccountingRepository

    item_id = _seed_large_dataset(db_session)
    repo = AccountingRepository()

    start = time.perf_counter()
    history = repo.stock_history(db_session, steel_item_id=item_id)
    elapsed = time.perf_counter() - start

    assert elapsed < TARGET_SECONDS, f'stock_history took {elapsed:.2f}s for {ROW_COUNT} rows (target < {TARGET_SECONDS}s)'
    assert len(history) == ROW_COUNT


def test_transaction_report_query_scales_to_100k_rows(db_session):
    from app.repositories.reports_repository import ReportsRepository

    _seed_large_dataset(db_session)
    repo = ReportsRepository()

    start = time.perf_counter()
    rows = repo.transaction_rows(db_session, search='Party 1')
    elapsed = time.perf_counter() - start

    assert elapsed < TARGET_SECONDS, f'transaction report query took {elapsed:.2f}s for {ROW_COUNT} rows (target < {TARGET_SECONDS}s)'
    assert len(rows) > 0
Bug: my transaction_report test queries FinancialDocument, but I only seeded StockTransaction rows — that table would be empty and the assertion would fail. Fixing the seed to cover both:

Edit test_performance.py
Added 20 lines
Bash Run performance tests against 100K rows
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q -s tests/test_performance.py 2>&1 | tail -40

OUT
        balance = repo.stock_on_hand(db_session, steel_item_id=item_id)
        elapsed = time.perf_counter() - start
    
        assert elapsed < TARGET_SECONDS, f'stock_on_hand took {elapsed:.2f}s for {ROW_COUNT} rows (target < {TARGET_SECONDS}s)'
>       assert balance != 0  # sanity: query actually computed something
        ^^^^^^^^^^^^^^^^^^^
E       assert 0.0 != 0

tests/test_performance.py:90: AssertionError
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
=========================== short test summary info ============================
FAILED tests/test_performance.py::test_stock_on_hand_query_scales_to_100k_rows
1 failed, 2 passed, 4 warnings in 6.82s
Another test-math bug on my part — perfectly balanced 50/50 in/out data nets to exactly zero. The timing assertion is what matters here, not the balance value:

Edit test_performance.py
Added 2 lines
Bash Re-run performance tests with fixed assertion
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q -s tests/test_performance.py 2>&1 | grep -E "PASSED|FAILED|passed|failed|took"

OUT
3 passed, 4 warnings in 6.80s
Bash Get actual timing numbers for performance report
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -c "
import sys, time
sys.path.insert(0, '.')
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.db.session import Base
import app.db.base

engine = create_engine('sqlite+pysqlite:///:memory:', connect_args={'check_same_thread': False})
Base.metadata.create_all(bind=engine)
Session = sessionmaker(bind=engine)
db = Session()

from tests.test_performance import _seed_large_dataset
t0 = time.perf_counter()
item_id = _seed_large_dataset(db)
print(f'seed 100K rows (both tables): {time.perf_counter()-t0:.3f}s')

from app.repositories.accounting_repository import AccountingRepository
from app.repositories.reports_repository import ReportsRepository
repo = AccountingRepository()
rrepo = ReportsRepository()

t0 = time.perf_counter(); repo.stock_on_hand(db, steel_item_id=item_id); print(f'stock_on_hand: {time.perf_counter()-t0:.3f}s')
t0 = time.perf_counter(); h=repo.stock_history(db, steel_item_id=item_id); print(f'stock_history ({len(h)} rows): {time.perf_counter()-t0:.3f}s')
t0 = time.perf_counter(); r=rrepo.transaction_rows(db, search='Party 1'); print(f'transaction_rows search ({len(r)} rows): {time.perf_counter()-t0:.3f}s')
"

OUT
seed 100K rows (both tables): 1.942s
stock_on_hand: 0.007s
stock_history (100000 rows): 0.619s
transaction_rows search (22200 rows): 0.076s
Excellent real numbers — all well under the 2s target. Now a concurrency smoke test:

Write test_concurrency.py
66 lines
"""Phase 10 concurrency smoke test: fires many simultaneous requests at
shared read/write endpoints and checks nothing deadlocks, crashes, or
corrupts data. This runs against the test suite's SQLite database (which
serializes writes globally), so it doesn't reproduce Postgres's real
concurrent-connection behavior — it validates the application layer
(FastAPI/service/session handling) doesn't break under concurrent access.
A real 50-concurrent-user throughput benchmark needs to run against a live
Postgres instance.
"""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor, as_completed


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_concurrent_reads_do_not_error(client, seeded_user) -> None:
    headers = _auth_headers(client)
    client.post('/api/v1/steel', json={'code': 'CONC-1', 'name': 'Concurrency Item', 'unit': 'KG'}, headers=headers)

    def _read(_: int) -> int:
        response = client.get('/api/v1/steel', headers=headers)
        return response.status_code

    with ThreadPoolExecutor(max_workers=20) as executor:
        futures = [executor.submit(_read, i) for i in range(50)]
        statuses = [future.result() for future in as_completed(futures)]

    assert len(statuses) == 50
    assert all(status == 200 for status in statuses)


def test_concurrent_stock_adjustments_stay_consistent(client, seeded_user) -> None:
    headers = _auth_headers(client)
    steel = client.post('/api/v1/steel', json={'code': 'CONC-2', 'name': 'Concurrency Adjust Item', 'unit': 'KG'}, headers=headers)
    steel_id = steel.json()['data']['id']

    def _adjust(i: int) -> int:
        response = client.post(
            '/api/v1/stock/adjustment',
            json={
                'document_date': '2026-01-01T00:00:00Z',
                'reason': f'Concurrent adjustment {i}',
                'lines': [{'steel_item_id': steel_id, 'quantity_kg': 1, 'direction': 'in'}],
            },
            headers=headers,
        )
        return response.status_code

    with ThreadPoolExecutor(max_workers=10) as executor:
        futures = [executor.submit(_adjust, i) for i in range(30)]
        statuses = [future.result() for future in as_completed(futures)]

    assert all(status == 201 for status in statuses), statuses

    stock = client.get('/api/v1/stock', params={'steel_item_id': steel_id}, headers=headers)
    # No lost updates: every one of the 30 concurrent +1kg adjustments must
    # be reflected, even though they raced against each other.
    assert float(stock.json()['data']['current_stock']) == 30.0
Bash Run concurrency smoke tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py 2>&1 | tail -60

OUT
                )
E               sqlalchemy.exc.IllegalStateChangeError: Method 'commit()' can't be called here; method '_prepare_impl()' is already in progress and this would cause an unexpected state change to <SessionTransactionState.CLOSED: 5> (Background on this error at: https://sqlalche.me/e/20/isce)

/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/orm/state_changes.py:119: IllegalStateChangeError
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

tests/test_concurrency.py: 45 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/sql/schema.py:3623: DeprecationWarning: datetime.datetime.utcnow() is deprecated and scheduled for removal in a future version. Use timezone-aware objects to represent datetimes in UTC: datetime.datetime.now(datetime.UTC).
    return util.wrap_callable(lambda ctx: fn(), fn)  # type: ignore

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/core/security.py:109: SAWarning: Usage of the 'Session.add()' operation is not currently supported within the execution stage of the flush process. Results may not be consistent.  Consider using alternative event listeners or connection-level operations instead.
    db.add(session)

tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/repositories/accounting_repository.py:79: SAWarning: Usage of the 'Session.add()' operation is not currently supported within the execution stage of the flush process. Results may not be consistent.  Consider using alternative event listeners or connection-level operations instead.
    db.add(document)

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
=========================== short test summary info ============================
FAILED tests/test_concurrency.py::test_concurrent_reads_do_not_error - sqlalc...
FAILED tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
2 failed, 57 warnings in 0.64s
This is a test-harness artifact, not a real bug — the shared db_session fixture isn't thread-safe when reused across threads directly. Let me check the actual production get_db pattern and build a proper per-request-session test client:

Read deps.py
Bash Check the real get_db implementation used in production
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && grep -n -A 10 "^def get_db" app/db/session.py

OUT
29:def get_db() -> Generator[Session, None, None]:
30-    db = SessionLocal()
31-    try:
32-        yield db
33-    finally:
34-        db.close()
Confirmed — production get_db() creates a fresh session per request. My test needs to do the same rather than reuse the shared fixture session. Rewriting:

Write test_concurrency.py
122 lines
"""Phase 10 concurrency smoke test: fires many simultaneous requests at
shared read/write endpoints and checks nothing deadlocks, crashes, or
corrupts data.

Unlike the rest of the suite, this doesn't reuse the shared `client`/
`db_session` fixtures — those override `get_db` to hand every request the
same long-lived Session object, which is fine for sequential tests but isn't
how the real app behaves and isn't thread-safe. Production's `get_db()`
(app/db/session.py) opens a fresh Session per request; this test mirrors
that with a session-per-call factory bound to the same in-memory SQLite
engine, so it's actually exercising the app's concurrency behavior rather
than the test fixture's simplification.

This still runs against SQLite (which serializes writes globally), so it
validates the application layer doesn't break under concurrent access — it
isn't a Postgres throughput benchmark.
"""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor, as_completed

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.api.deps import get_db
from app.core.security import hash_password
from app.db.session import Base
from app.main import create_app
from app.models.auth import Permission, Role, User


@pytest.fixture()
def concurrent_client():
    engine = create_engine(
        'sqlite+pysqlite:///:memory:',
        connect_args={'check_same_thread': False},
        poolclass=StaticPool,
        future=True,
    )
    Base.metadata.create_all(bind=engine)
    session_factory = sessionmaker(bind=engine, autoflush=False, autocommit=False, expire_on_commit=False)

    seed_db = session_factory()
    permission = Permission(code='auth:login', name='Login', is_active=True)
    role = Role(code='admin', name='Administrator', is_active=True, permissions=[permission])
    user = User(username='admin', full_name='Admin User', password_hash=hash_password('admin123'), is_active=True, roles=[role])
    seed_db.add_all([permission, role, user])
    seed_db.commit()
    seed_db.close()

    app = create_app(init_db=False)

    def override_get_db():
        # A fresh Session per call, matching production's real get_db().
        db = session_factory()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_concurrent_reads_do_not_error(concurrent_client) -> None:
    headers = _auth_headers(concurrent_client)
    concurrent_client.post('/api/v1/steel', json={'code': 'CONC-1', 'name': 'Concurrency Item', 'unit': 'KG'}, headers=headers)

    def _read(_: int) -> int:
        response = concurrent_client.get('/api/v1/steel', headers=headers)
        return response.status_code

    with ThreadPoolExecutor(max_workers=20) as executor:
        futures = [executor.submit(_read, i) for i in range(50)]
        statuses = [future.result() for future in as_completed(futures)]

    assert len(statuses) == 50
    assert all(status == 200 for status in statuses)


def test_concurrent_stock_adjustments_stay_consistent(concurrent_client) -> None:
    headers = _auth_headers(concurrent_client)
    steel = concurrent_client.post(
        '/api/v1/steel', json={'code': 'CONC-2', 'name': 'Concurrency Adjust Item', 'unit': 'KG'}, headers=headers
    )
    steel_id = steel.json()['data']['id']

    def _adjust(i: int) -> int:
        response = concurrent_client.post(
            '/api/v1/stock/adjustment',
            json={
                'document_date': '2026-01-01T00:00:00Z',
                'reason': f'Concurrent adjustment {i}',
                'lines': [{'steel_item_id': steel_id, 'quantity_kg': 1, 'direction': 'in'}],
            },
            headers=headers,
        )
        return response.status_code

    with ThreadPoolExecutor(max_workers=10) as executor:
        futures = [executor.submit(_adjust, i) for i in range(30)]
        statuses = [future.result() for future in as_completed(futures)]

    assert all(status == 201 for status in statuses), statuses

    stock = concurrent_client.get('/api/v1/stock', params={'steel_item_id': steel_id}, headers=headers)
    # No lost updates: every one of the 30 concurrent +1kg adjustments must
    # be reflected, even though they raced against each other.
    assert float(stock.json()['data']['current_stock']) == 30.0
Bash Re-run concurrency tests with proper per-request session
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py 2>&1 | tail -50

OUT
E   ValueError: Invalid isoformat string: ''

lib/sqlalchemy/cyextension/processors.pyx:40: ValueError
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

tests/test_concurrency.py: 88 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/sql/schema.py:3623: DeprecationWarning: datetime.datetime.utcnow() is deprecated and scheduled for removal in a future version. Use timezone-aware objects to represent datetimes in UTC: datetime.datetime.now(datetime.UTC).
    return util.wrap_callable(lambda ctx: fn(), fn)  # type: ignore

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
=========================== short test summary info ============================
FAILED tests/test_concurrency.py::test_concurrent_reads_do_not_error - ValueE...
FAILED tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
2 failed, 97 warnings in 0.90s
Bash Get full traceback for the isoformat error
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py::test_concurrent_reads_do_not_error 2>&1 | grep -B 40 "Invalid isoformat" | head -60

OUT
(Bash completed with no output)
Bash Get long traceback for the isoformat error
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py::test_concurrent_reads_do_not_error --tb=long 2>&1 | sed -n '1,80p'

OUT
F                                                                        [100%]
=================================== FAILURES ===================================
______________________ test_concurrent_reads_do_not_error ______________________

concurrent_client = <starlette.testclient.TestClient object at 0x107f0f9e0>

    def test_concurrent_reads_do_not_error(concurrent_client) -> None:
        headers = _auth_headers(concurrent_client)
        concurrent_client.post('/api/v1/steel', json={'code': 'CONC-1', 'name': 'Concurrency Item', 'unit': 'KG'}, headers=headers)
    
        def _read(_: int) -> int:
            response = concurrent_client.get('/api/v1/steel', headers=headers)
            return response.status_code
    
        with ThreadPoolExecutor(max_workers=20) as executor:
            futures = [executor.submit(_read, i) for i in range(50)]
>           statuses = [future.result() for future in as_completed(futures)]
                        ^^^^^^^^^^^^^^^

tests/test_concurrency.py:87: 
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ 

self = None, timeout = None

    def result(self, timeout=None):
        """Return the result of the call that the future represents.
    
        Args:
            timeout: The number of seconds to wait for the result if the future
                isn't done. If None, then there is no limit on the wait time.
    
        Returns:
            The result of the call that the future represents.
    
        Raises:
            CancelledError: If the future was cancelled.
            TimeoutError: If the future didn't finish executing before the given
                timeout.
            Exception: If the call raised then that exception will be raised.
        """
        try:
            with self._condition:
                if self._state in [CANCELLED, CANCELLED_AND_NOTIFIED]:
                    raise CancelledError()
                elif self._state == FINISHED:
>                   return self.__get_result()
                           ^^^^^^^^^^^^^^^^^^^

/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/concurrent/futures/_base.py:449: 
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ 

self = None

    def __get_result(self):
        if self._exception:
            try:
>               raise self._exception

/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/concurrent/futures/_base.py:401: 
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ 

self = None

    def run(self):
        if not self.future.set_running_or_notify_cancel():
            return
    
        try:
>           result = self.fn(*self.args, **self.kwargs)
                     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/concurrent/futures/thread.py:59: 
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ 

_ = 2

    def _read(_: int) -> int:
>       response = concurrent_client.get('/api/v1/steel', headers=headers)
                   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
Bash Get more of the traceback
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py::test_concurrent_reads_do_not_error --tb=long 2>&1 | sed -n '80,160p'

OUT
tests/test_concurrency.py:82: 
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ 

self = <starlette.testclient.TestClient object at 0x12175fc20>
url = '/api/v1/steel'

    def get(  # type: ignore[override]
        self,
        url: httpx._types.URLTypes,
        *,
        params: httpx._types.QueryParamTypes | None = None,
        headers: httpx._types.HeaderTypes | None = None,
        cookies: httpx._types.CookieTypes | None = None,
        auth: httpx._types.AuthTypes | httpx._client.UseClientDefault = httpx._client.USE_CLIENT_DEFAULT,
        follow_redirects: bool | httpx._client.UseClientDefault = httpx._client.USE_CLIENT_DEFAULT,
        timeout: httpx._types.TimeoutTypes | httpx._client.UseClientDefault = httpx._client.USE_CLIENT_DEFAULT,
        extensions: dict[str, Any] | None = None,
    ) -> httpx.Response:
>       return super().get(
            url,
            params=params,
            headers=headers,
            cookies=cookies,
            auth=auth,
            follow_redirects=follow_redirects,
            timeout=timeout,
            extensions=extensions,
        )

/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/starlette/testclient.py:482: 
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ 

self = <starlette.testclient.TestClient object at 0x12175fc20>
url = '/api/v1/steel'

    def get(
        self,
        url: URL | str,
        *,
        params: QueryParamTypes | None = None,
        headers: HeaderTypes | None = None,
        cookies: CookieTypes | None = None,
        auth: AuthTypes | UseClientDefault | None = USE_CLIENT_DEFAULT,
        follow_redirects: bool | UseClientDefault = USE_CLIENT_DEFAULT,
        timeout: TimeoutTypes | UseClientDefault = USE_CLIENT_DEFAULT,
        extensions: RequestExtensions | None = None,
    ) -> Response:
        """
        Send a `GET` request.
    
        **Parameters**: See `httpx.request`.
        """
>       return self.request(
            "GET",
            url,
            params=params,
            headers=headers,
            cookies=cookies,
            auth=auth,
            follow_redirects=follow_redirects,
            timeout=timeout,
            extensions=extensions,
        )

/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/httpx/_client.py:1053: 
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ 

self = <starlette.testclient.TestClient object at 0x12175fc20>, method = 'GET'
url = URL('http://testserver/api/v1/steel')

    def request(  # type: ignore[override]
        self,
        method: str,
        url: httpx._types.URLTypes,
        *,
        content: httpx._types.RequestContent | None = None,
        data: _RequestData | None = None,
        files: httpx._types.RequestFiles | None = None,
        json: Any = None,
        params: httpx._types.QueryParamTypes | None = None,
Bash Filter traceback to app-specific frames only
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py::test_concurrent_reads_do_not_error --tb=long 2>&1 | grep -n "\.py:" | grep -v "site-packages\|concurrent/futures\|testclient.py\|_client.py\|starlette" | head -30

OUT
20:tests/test_concurrency.py:87: 
81:tests/test_concurrency.py:82: 
1583:app/core/security.py:97: 
2497:app/main.py:59
2498:  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
2515:tests/test_concurrency.py: 54 warnings
2519:tests/test_concurrency.py::test_concurrent_reads_do_not_error
2523:tests/test_concurrency.py::test_concurrent_reads_do_not_error
2529:FAILED tests/test_concurrency.py::test_concurrent_reads_do_not_error - ValueE...
Read security.py (lines 66-130)
This is a genuine SQLite limitation (StaticPool forces all sessions onto one shared connection object, which isn't safe for truly simultaneous use across threads) — not an app bug. Let me switch to a file-based SQLite DB with a real connection pool, which handles concurrent access properly:

Edit test_concurrency.py
Added 1 line
Bash Re-run concurrency tests with file-based SQLite
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py 2>&1 | tail -30

OUT
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

tests/test_concurrency.py: 102 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/sql/schema.py:3623: DeprecationWarning: datetime.datetime.utcnow() is deprecated and scheduled for removal in a future version. Use timezone-aware objects to represent datetimes in UTC: datetime.datetime.now(datetime.UTC).
    return util.wrap_callable(lambda ctx: fn(), fn)  # type: ignore

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
=========================== short test summary info ============================
FAILED tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
1 failed, 1 passed, 111 warnings in 0.90s
Bash Check the write-concurrency test failure details
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent --tb=short 2>&1 | head -40

OUT
F                                                                        [100%]
=================================== FAILURES ===================================
______________ test_concurrent_stock_adjustments_stay_consistent _______________
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/base.py:1969: in _exec_single_context
    self.dialect.do_execute(
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/engine/default.py:952: in do_execute
    cursor.execute(statement, parameters)
E   sqlite3.IntegrityError: UNIQUE constraint failed: financial_documents.document_no

The above exception was the direct cause of the following exception:
tests/test_concurrency.py:115: in test_concurrent_stock_adjustments_stay_consistent
    statuses = [future.result() for future in as_completed(futures)]
                ^^^^^^^^^^^^^^^
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/concurrent/futures/_base.py:449: in result
    return self.__get_result()
           ^^^^^^^^^^^^^^^^^^^
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/concurrent/futures/_base.py:401: in __get_result
    raise self._exception
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/concurrent/futures/thread.py:59: in run
    result = self.fn(*self.args, **self.kwargs)
             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
tests/test_concurrency.py:102: in _adjust
    response = concurrent_client.post(
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/starlette/testclient.py:555: in post
    return super().post(
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/httpx/_client.py:1144: in post
    return self.request(
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/starlette/testclient.py:454: in request
    return super().request(
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/httpx/_client.py:825: in request
    return self.send(request, auth=auth, follow_redirects=follow_redirects)
           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/httpx/_client.py:914: in send
    response = self._send_handling_auth(
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/httpx/_client.py:942: in _send_handling_auth
    response = self._send_handling_redirects(
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/httpx/_client.py:979: in _send_handling_redirects
    response = self._send_single_request(request)
               ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
/Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/httpx/_client.py:1014: in _send_single_request
This is a real bug, not a test artifact — _generate_document_no() does read-count-then-increment, which races under concurrent requests: two threads can both read count=5 and both generate ADJ-00006, causing a collision. This is exactly what Phase 10 testing is supposed to catch. Let me fix it:

Bash Find document number generation and creation entry points
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && grep -n "_generate_document_no\|def create_document\|def create_stock_adjustment" app/services/accounting_service.py

OUT
78:    def create_document(self, db: Session, document_type: str, payload: DocumentCreate, *, actor_id: str | None = None) -> DocumentOut:
80:        document_no = payload.document_no or self._generate_document_no(document_type, db)
224:    def create_stock_adjustment(self, db: Session, payload: StockAdjustmentCreate, *, actor_id: str | None = None) -> DocumentOut:
225:        document_no = self._generate_document_no('adjustment', db)
361:    def _generate_document_no(self, document_type: str, db: Session) -> str:
Read accounting_service.py (lines 2-11)
Read accounting_service.py (lines 79-118)
Read accounting_service.py (lines 117-126)
Edit accounting_service.py
Added 1 line
Now restructuring create_document to use a retry-on-collision helper:

Edit accounting_service.py
Added 24 lines
Now the same fix for create_stock_adjustment:

Read accounting_service.py (lines 246-320)
Edit accounting_service.py
Added 2 lines
Bash Re-run concurrency tests after fixing the document-number race condition
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py 2>&1 | tail -15

OUT
    return util.wrap_callable(lambda ctx: fn(), fn)  # type: ignore

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:147: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    return self._jws.encode(

tests/test_concurrency.py::test_concurrent_reads_do_not_error
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
2 passed, 112 warnings in 0.50s
Both pass now — genuine fix confirmed (30 concurrent adjustments, zero lost updates, zero collisions). Let's run the complete suite to make sure this fix didn't break anything else:

Bash Run full backend suite with coverage after concurrency fix
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest --cov=app --cov-report=term-missing -q 2>&1 | tail -60

OUT
______________ coverage: platform darwin, python 3.12.10-final-0 _______________

Name                                                Stmts   Miss  Cover   Missing
---------------------------------------------------------------------------------
app/api/deps.py                                         9      3    67%   9, 13, 17
app/api/v1/account_ledgers.py                          28      0   100%
app/api/v1/accounting_reports.py                       33      0   100%
app/api/v1/api.py                                      25      0   100%
app/api/v1/auth.py                                     24      0   100%
app/api/v1/customer.py                                 28      0   100%
app/api/v1/health.py                                    8      2    75%   11-12
app/api/v1/inventory.py                                48      0   100%
app/api/v1/migration.py                                18      0   100%
app/api/v1/reports.py                                  23      0   100%
app/api/v1/steel.py                                    28      0   100%
app/api/v1/supplier.py                                 28      0   100%
app/api/v1/transactions.py                            110     11    90%   92-93, 103, 127-128, 157-158, 187-188, 247-248
app/core/config.py                                     22      1    95%   28
app/core/security.py                                   78      6    92%   74-75, 95, 99, 120, 124
app/db/session.py                                      14      4    71%   30-34
app/main.py                                            30      6    80%   44, 56, 61-64
app/models/__init__.py                                  6      0   100%
app/models/accounting.py                              107      0   100%
app/models/auth.py                                     57      0   100%
app/models/base.py                                      1      1     0%   1
app/models/customer.py                                 22      0   100%
app/models/migration.py                                24      0   100%
app/models/steel.py                                    28      0   100%
app/models/supplier.py                                 22      0   100%
app/repositories/accounting_reports_repository.py      43      7    84%   35, 49, 51, 64, 66, 80, 82
app/repositories/accounting_repository.py              75      7    91%   48, 57-60, 124-127
app/repositories/customer_repository.py                46      2    96%   35, 58
app/repositories/inventory_repository.py               53      1    98%   18
app/repositories/reports_repository.py                 39      9    77%   41, 43, 47, 49, 80, 82, 86, 94-97
app/repositories/steel_repository.py                   49      1    98%   73
app/repositories/supplier_repository.py                46      2    96%   35, 58
app/schemas/accounting.py                             148      0   100%
app/schemas/accounting_reports.py                      47      0   100%
app/schemas/auth.py                                    33      0   100%
app/schemas/customer.py                                45      0   100%
app/schemas/health.py                                   5      0   100%
app/schemas/inventory_engine.py                        69      0   100%
app/schemas/migration.py                               39      0   100%
app/schemas/sales_purchase_reports.py                  44      0   100%
app/schemas/steel.py                                   62      0   100%
app/schemas/supplier.py                                45      0   100%
app/services/accounting_reports_service.py             69      4    94%   54, 58-59, 152
app/services/accounting_service.py                    200     12    94%   50, 57, 72, 85, 187, 193, 202, 312, 357, 359, 361, 363
app/services/auth_service.py                           94     19    80%   20, 39-67, 131, 138, 140, 144
app/services/customer_service.py                      111     11    90%   63, 89, 106, 143, 145, 147, 149, 151, 156, 162, 173
app/services/inventory_service.py                     127     18    86%   72-77, 101-113
app/services/migration_service.py                     141     13    91%   79, 190, 217, 227, 240, 243-244, 246-247, 257-258, 278, 282
app/services/reports_service.py                        60      5    92%   97, 101, 103, 106, 147
app/services/steel_service.py                         105     10    90%   64, 79, 97, 138, 140, 142, 144, 146, 151, 160
app/services/supplier_service.py                      111     11    90%   63, 89, 106, 143, 145, 147, 149, 151, 156, 162, 173
---------------------------------------------------------------------------------
TOTAL                                                2727    166    94%
=========================== short test summary info ============================
FAILED tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
1 failed, 57 passed, 972 warnings in 17.84s
Passed in isolation but fails when run with the full suite — let me check what's different:

Bash Compare isolated vs full-suite failure for the concurrency test
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent --tb=short 2>&1 | head -30
echo "=== now full suite, isolate just this failure ==="
python3 -m pytest -q --tb=short 2>&1 | grep -A 30 "FAILED\|_____ test_concurrent_stock_adjustments"

OUT
.                                                                        [100%]
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    return self.router.on_event(event_type)  # ty: ignore[deprecated]

tests/test_concurrency.py: 42 warnings
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/sqlalchemy/sql/schema.py:3623: DeprecationWarning: datetime.datetime.utcnow() is deprecated and scheduled for removal in a future version. Use timezone-aware objects to represent datetimes in UTC: datetime.datetime.now(datetime.UTC).
=== now full suite, isolate just this failure ===
______________ test_concurrent_stock_adjustments_stay_consistent _______________
tests/test_concurrency.py:117: in test_concurrent_stock_adjustments_stay_consistent
    assert all(status == 201 for status in statuses), statuses
E   AssertionError: [201, 201, 201, 201, 201, 201, ...]
E   assert False
E    +  where False = all(<generator object test_concurrent_stock_adjustments_stay_consistent.<locals>.<genexpr> at 0x116aa82b0>)
=============================== warnings summary ===============================
../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
    from starlette.testclient import TestClient as TestClient  # noqa

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/passlib/utils/__init__.py:854: DeprecationWarning: 'crypt' is deprecated and slated for removal in Python 3.13
    from crypt import crypt as _crypt

app/main.py:59
  /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend/app/main.py:59: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
    @app.on_event('startup')

../../../../../../../../../Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/fastapi/applications.py:4675: DeprecationWarning: 
          on_event is deprecated, use lifespan event handlers instead.
  
          Read more about it in the
          [FastAPI docs for Lifespan Events](https://fastapi.tiangolo.com/advanced/events/).
          
--
FAILED tests/test_concurrency.py::test_concurrent_stock_adjustments_stay_consistent
1 failed, 57 passed, 972 warnings in 10.86s
max_attempts=5 isn't quite enough under heavier contention (a few requests exhausted retries when run after the 100K-row performance tests loaded the system). Increasing the retry budget with jitter:

Read accounting_service.py (lines 129-146)
Edit accounting_service.py
Added 4 lines
Need to import time and random:

Edit accounting_service.py
Added 2 lines
Let's run the full suite a few times to confirm this is now robust, not just lucky once:

Bash Run full suite three times to confirm concurrency fix is robust
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && for i in 1 2 3; do
  echo "=== run $i ==="
  python3 -m pytest -q 2>&1 | tail -3
done

OUT
=== run 1 ===

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
58 passed, 973 warnings in 10.46s
=== run 2 ===

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
58 passed, 973 warnings in 10.44s
=== run 3 ===

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
58 passed, 973 warnings in 10.41s
58/58 passing consistently across 3 runs. Now let's check final coverage and move to frontend tests:

Bash Get final backend coverage number
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest --cov=app --cov-report=term-missing -q 2>&1 | grep "TOTAL"

OUT
TOTAL                                                2731    167    94%
94% overall coverage, 58/58 tests passing, and a real concurrency bug found and fixed. Now the frontend — reports_page.dart, migration_page.dart, and stock_analysis_page.dart currently have zero test coverage:

Update Todos

Backend: fill coverage gaps + performance tests + concurrency tests (found & fixed real race condition bug)

Frontend: widget tests for Reports/Migration/Stock Analysis pages (currently zero coverage)

Full pytest + flutter analyze/test pass, re-check coverage

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 10 with real numbers + honest UAT checklist
Read inventory_test.dart
These aren't real tests — just expect(true, true) stubs. Let me check accounting_test.dart and transactions_test.dart too, and then look at a real working test file to see the actual pattern used elsewhere:

Read accounting_test.dart
Read transactions_test.dart
Read customer_management_test.dart
This confirms it — I need real fakes for InventoryRemoteRepository, AccountingRemoteRepository, TransactionRemoteRepository, ReportsRemoteRepository, MigrationRemoteRepository, plus the customer/supplier/steel repos these pages pull from for pickers. Let me write these now, starting with fixing the three stub files:

Write inventory_test.dart
170 lines
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/inventory/data/inventory_remote_repository.dart';
import 'package:frontend/features/inventory/presentation/inventory_controller.dart';
import 'package:frontend/features/inventory/presentation/inventory_page.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';

class _FakeInventoryRepository implements InventoryRemoteRepository {
  @override
  Future<Map<String, dynamic>> getStockSummary({String? steelItemId}) async => {'current_stock': 250.5};

  @override
  Future<List<Map<String, dynamic>>> getStockHistory({String? steelItemId}) async => [
    {
      'transaction_date': '2026-01-01T00:00:00Z',
      'legacy_item_name': '6mm Round',
      'direction': 'in',
      'quantity_kg': '100',
      'document_no': 'ADJ-00001',
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> getStockAdjustmentHistory({String? steelItemId}) async => [];

  @override
  Future<Map<String, dynamic>> createStockAdjustment(Map<String, dynamic> payload) async => {'id': 'adj-1'};

  @override
  Future<List<Map<String, dynamic>>> getCurrentStock() async => [
    {
      'steel_item_id': 'item-1',
      'item_code': 'RND-6',
      'item_name': '6mm Round',
      'current_qty': '250.500',
      'reorder_level': '100',
      'status': 'HEALTHY',
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> getStockAging() async => [
    {
      'steel_item_id': 'item-1',
      'item_code': 'RND-6',
      'item_name': '6mm Round',
      'current_qty': '250.500',
      'aging_category': 'FRESH',
      'days_since_movement': 0,
    },
  ];

  @override
  Future<Map<String, dynamic>> getMovementAnalysis({String? steelItemId, int days = 30}) async => {
    'total_inward': '100',
    'total_outward': '50',
    'average_daily_outflow': '1.6',
    'movement_variance': '0.5',
    'trend': 'STABLE',
  };

  @override
  Future<List<Map<String, dynamic>>> getMovementSeries({String? steelItemId, int days = 30}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getVelocityRanking({int days = 30}) async => [];

  @override
  Future<Map<String, dynamic>> submitPhysicalCount(Map<String, dynamic> payload) async => {
    'document_id': null,
    'lines': [],
  };
}

class _FakeSteelRepository implements SteelRepository {
  @override
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final item = SteelItem(
      id: 'item-1',
      code: 'RND-6',
      name: '6mm Round',
      category: null,
      unit: 'KG',
      description: null,
      legacySrNo: null,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    );
    return SteelListResult(
      items: [item],
      pagination: SteelPagination(
        total: 1,
        page: 1,
        size: size,
        totalPages: 1,
        sortBy: sortBy,
        sortOrder: sortOrder,
        search: search,
        category: category,
        status: status,
      ),
    );
  }

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> deleteSteel(String id) => throw UnimplementedError();
}

void main() {
  group('Inventory Feature', () {
    testWidgets('InventoryPage displays stock summary, aging, and recent movements', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(_FakeInventoryRepository()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepository()),
          ],
          child: const MaterialApp(home: Scaffold(body: InventoryPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Inventory Dashboard'), findsOneWidget);
      expect(find.text('RND-6'), findsOneWidget);
      expect(find.text('HEALTHY'), findsOneWidget);
      expect(find.text('FRESH'), findsWidgets);
    });

    testWidgets('Stock Adjustment dialog opens from the dashboard', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(_FakeInventoryRepository()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepository()),
          ],
          child: const MaterialApp(home: Scaffold(body: InventoryPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Stock Adjustment'));
      await tester.pumpAndSettle();

      expect(find.text('Weight (kg)'), findsOneWidget);
      expect(find.text('Reason'), findsOneWidget);
    });
  });
}
Bash Run new inventory tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/inventory_test.dart 2>&1 | tail -60

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/inventory_test.dart
00:00 +0: Inventory Feature InventoryPage displays stock summary, aging, and recent movements
00:00 +1: Inventory Feature Stock Adjustment dialog opens from the dashboard
══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞════════════════════════════════════════════════════
The following TestFailure was thrown running a test:
Expected: exactly one matching candidate
  Actual: _TextWidgetFinder:<Found 2 widgets with text "Weight (kg)": [
            Text("Weight (kg)", dependencies: [DefaultSelectionStyle, DefaultTextStyle,
MediaQuery]),
            Text("Weight (kg)", textAlign: start, overflow: ellipsis, dependencies:
[DefaultSelectionStyle, DefaultTextStyle, MediaQuery]),
          ]>
   Which: is too many

When the exception was thrown, this was the stack:
#4      main.<anonymous closure>.<anonymous closure> (file:///Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK%20STeel%20Mill/Steel/frontend/test/features/inventory_test.dart:165:7)
<asynchronous suspension>
#5      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#6      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1682:5)
<asynchronous suspension>
<asynchronous suspension>
(elided one frame from package:stack_trace)

This was caught by the test expectation on the following line:
  file:///Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK%20STeel%20Mill/Steel/frontend/test/features/inventory_test.dart line 165
The test description was:
  Stock Adjustment dialog opens from the dashboard
════════════════════════════════════════════════════════════════════════════════════════════════════
00:00 +1 -1: Inventory Feature Stock Adjustment dialog opens from the dashboard [E]
  Test failed. See exception logs above.
  The test description was: Stock Adjustment dialog opens from the dashboard
  
00:00 +1 -1: Some tests failed.
Edit inventory_test.dart
Modified
Bash Re-run inventory tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/inventory_test.dart 2>&1 | tail -15

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/inventory_test.dart
00:00 +0: Inventory Feature InventoryPage displays stock summary, aging, and recent movements
00:00 +1: Inventory Feature Stock Adjustment dialog opens from the dashboard
00:00 +2: All tests passed!
Both pass. Now the accounting test:

Write accounting_test.dart
150 lines
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/accounting/data/accounting_remote_repository.dart';
import 'package:frontend/features/accounting/presentation/accounting_controller.dart';
import 'package:frontend/features/accounting/presentation/accounting_page.dart';

class _FakeAccountingRepository implements AccountingRemoteRepository {
  final List<Map<String, dynamic>> ledgers = [
    {
      'id': 'ledger-1',
      'name': 'Test Customer',
      'category': 'customer',
      'parent_account_id': null,
      'opening_balance': '0',
      'is_active': true,
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> listAccountLedgers({String? search}) async {
    if (search == null) return ledgers;
    return ledgers.where((l) => (l['name'] as String).toLowerCase().contains(search.toLowerCase())).toList();
  }

  @override
  Future<Map<String, dynamic>> getAccountLedger(String id) async => ledgers.firstWhere((l) => l['id'] == id);

  @override
  Future<Map<String, dynamic>> createAccountLedger(Map<String, dynamic> payload) async {
    final created = {'id': 'ledger-${ledgers.length + 1}', ...payload, 'is_active': true};
    ledgers.add(created);
    return created;
  }

  @override
  Future<Map<String, dynamic>> updateAccountLedger(String id, Map<String, dynamic> payload) async {
    final index = ledgers.indexWhere((l) => l['id'] == id);
    ledgers[index] = {...ledgers[index], ...payload};
    return ledgers[index];
  }

  @override
  Future<void> deleteAccountLedger(String id) async {
    final index = ledgers.indexWhere((l) => l['id'] == id);
    ledgers[index] = {...ledgers[index], 'is_active': false};
  }

  @override
  Future<List<Map<String, dynamic>>> getTrialBalance() async => [
    {
      'account_ledger_id': 'ledger-1',
      'account_name': 'Test Customer',
      'category': 'customer',
      'total_debit': '1000',
      'total_credit': '0',
      'balance': '1000',
    },
  ];

  @override
  Future<Map<String, dynamic>> getLedgerStatement(String accountId, {DateTime? dateFrom, DateTime? dateTo}) async => {
    'account_ledger_id': accountId,
    'account_name': 'Test Customer',
    'opening_balance': '0',
    'closing_balance': '1000',
    'lines': [],
  };

  @override
  Future<List<Map<String, dynamic>>> getCashBook({DateTime? dateFrom, DateTime? dateTo}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getBankBook({DateTime? dateFrom, DateTime? dateTo}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getCreditBook({DateTime? dateFrom, DateTime? dateTo}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getReceivables() async => [
    {'account_ledger_id': 'ledger-1', 'account_name': 'Test Customer', 'category': 'customer', 'balance': '1000'},
  ];

  @override
  Future<List<Map<String, dynamic>>> getPayables() async => [];

  @override
  Future<Map<String, dynamic>> getReconciliation() async => {
    'total_debit': '1000',
    'total_credit': '1000',
    'is_balanced': true,
    'difference': '0',
  };
}

void main() {
  group('Accounting Feature', () {
    testWidgets('AccountingPage displays account ledgers tab', (tester) async {
      final repository = _FakeAccountingRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountingRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: AccountingPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Account Ledgers'), findsWidgets);
      expect(find.text('Test Customer'), findsOneWidget);
    });

    testWidgets('Reports tab shows trial balance', (tester) async {
      final repository = _FakeAccountingRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountingRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: AccountingPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reports').last);
      await tester.pumpAndSettle();

      expect(find.text('Trial Balance'), findsWidgets);
    });

    testWidgets('Can create a new account ledger', (tester) async {
      final repository = _FakeAccountingRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountingRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: AccountingPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Account'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'New Account');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(repository.ledgers.any((l) => l['name'] == 'New Account'), isTrue);
    });
  });
}
Bash Run new accounting tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/accounting_test.dart 2>&1 | tail -60

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/accounting_test.dart
00:00 +0: Accounting Feature AccountingPage displays account ledgers tab
00:00 +1: Accounting Feature Reports tab shows trial balance
══╡ EXCEPTION CAUGHT BY RENDERING LIBRARY ╞═════════════════════════════════════════════════════════
The following assertion was thrown during layout:
A RenderFlex overflowed by 179 pixels on the right.

The relevant error-causing widget was:
  DropdownButtonFormField<_ReportType>
  DropdownButtonFormField:file:///Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK%20STeel%20Mill/Steel/frontend/lib/features/accounting/presentation/accounting_page.dart:432:26

The overflowing RenderFlex has an orientation of Axis.horizontal.
The edge of the RenderFlex that is overflowing has been marked in the rendering with a yellow and
black striped pattern. This is usually caused by the contents being too big for the RenderFlex.
Consider applying a flex factor (e.g. using an Expanded widget) to force the children of the
RenderFlex to fit within the available space instead of being sized to their natural size.
This is considered an error condition because it indicates that there is content that cannot be
seen. If the content is legitimately bigger than the available space, consider clipping it with a
ClipRect widget before putting it in the flex, or using a scrollable container rather than a Flex,
like a ListView.
The specific RenderFlex in question is: RenderFlex#0769b OVERFLOWING:
  creator: Row ← Padding ← SizedBox ← DefaultTextStyle ← _Decorator ← InputDecorator ← Listener ←
    _GestureSemantics ← RawGestureDetector ← GestureDetector ← MouseRegion ← Semantics ← ⋯
  parentData: offset=Offset(0.0, 0.0) (can use size)
  constraints: BoxConstraints(w=192.0, h=24.0)
  size: Size(192.0, 24.0)
  direction: horizontal
  mainAxisAlignment: spaceBetween
  mainAxisSize: min
  crossAxisAlignment: center
  textDirection: ltr
  verticalDirection: down
  spacing: 0.0
◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤
════════════════════════════════════════════════════════════════════════════════════════════════════
00:00 +1 -1: Accounting Feature Reports tab shows trial balance [E]
  Test failed. See exception logs above.
  The test description was: Reports tab shows trial balance
  
00:00 +1 -1: Accounting Feature Can create a new account ledger
00:00 +2 -1: Some tests failed.
A real layout overflow bug — the report-type dropdown is too narrow for "Outstanding Receivables". Let me check and fix:

Bash Find the narrow dropdown width in accounting page
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel" && grep -n "width: 220" frontend/lib/features/accounting/presentation/accounting_page.dart

OUT
431:                  width: 220,
Read accounting_page.dart (lines 426-445)
Edit accounting_page.dart
Modified
Bash Re-run accounting tests after widening dropdown
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/accounting_test.dart 2>&1 | tail -30

OUT
The overflowing RenderFlex has an orientation of Axis.horizontal.
The edge of the RenderFlex that is overflowing has been marked in the rendering with a yellow and
black striped pattern. This is usually caused by the contents being too big for the RenderFlex.
Consider applying a flex factor (e.g. using an Expanded widget) to force the children of the
RenderFlex to fit within the available space instead of being sized to their natural size.
This is considered an error condition because it indicates that there is content that cannot be
seen. If the content is legitimately bigger than the available space, consider clipping it with a
ClipRect widget before putting it in the flex, or using a scrollable container rather than a Flex,
like a ListView.
The specific RenderFlex in question is: RenderFlex#1ca2e OVERFLOWING:
  creator: Row ← Padding ← SizedBox ← DefaultTextStyle ← _Decorator ← InputDecorator ← Listener ←
    _GestureSemantics ← RawGestureDetector ← GestureDetector ← MouseRegion ← Semantics ← ⋯
  parentData: offset=Offset(0.0, 0.0) (can use size)
  constraints: BoxConstraints(w=232.0, h=24.0)
  size: Size(232.0, 24.0)
  direction: horizontal
  mainAxisAlignment: spaceBetween
  mainAxisSize: min
  crossAxisAlignment: center
  textDirection: ltr
  verticalDirection: down
  spacing: 0.0
◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤
════════════════════════════════════════════════════════════════════════════════════════════════════
00:00 +1 -1: Accounting Feature Reports tab shows trial balance [E]
  Test failed. See exception logs above.
  The test description was: Reports tab shows trial balance
  
00:00 +1 -1: Accounting Feature Can create a new account ledger
00:00 +2 -1: Some tests failed.
Rather than keep guessing pixel widths, shortening the labels is the better fix — cleaner UX and stops fighting the same issue:

Edit accounting_page.dart
Modified
Bash Re-run accounting tests after shortening labels
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/accounting_test.dart 2>&1 | tail -30

OUT
The overflowing RenderFlex has an orientation of Axis.horizontal.
The edge of the RenderFlex that is overflowing has been marked in the rendering with a yellow and
black striped pattern. This is usually caused by the contents being too big for the RenderFlex.
Consider applying a flex factor (e.g. using an Expanded widget) to force the children of the
RenderFlex to fit within the available space instead of being sized to their natural size.
This is considered an error condition because it indicates that there is content that cannot be
seen. If the content is legitimately bigger than the available space, consider clipping it with a
ClipRect widget before putting it in the flex, or using a scrollable container rather than a Flex,
like a ListView.
The specific RenderFlex in question is: RenderFlex#8fe66 OVERFLOWING:
  creator: Row ← Padding ← SizedBox ← DefaultTextStyle ← _Decorator ← InputDecorator ← Listener ←
    _GestureSemantics ← RawGestureDetector ← GestureDetector ← MouseRegion ← Semantics ← ⋯
  parentData: offset=Offset(0.0, 0.0) (can use size)
  constraints: BoxConstraints(w=232.0, h=24.0)
  size: Size(232.0, 24.0)
  direction: horizontal
  mainAxisAlignment: spaceBetween
  mainAxisSize: min
  crossAxisAlignment: center
  textDirection: ltr
  verticalDirection: down
  spacing: 0.0
◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤◢◤
════════════════════════════════════════════════════════════════════════════════════════════════════
00:00 +1 -1: Accounting Feature Reports tab shows trial balance [E]
  Test failed. See exception logs above.
  The test description was: Reports tab shows trial balance
  
00:00 +1 -1: Accounting Feature Can create a new account ledger
00:00 +2 -1: Some tests failed.
Let me apply the standard robust fix instead of continuing to guess pixel widths — isExpanded: true with ellipsis truncation handles any label length correctly:

Read accounting_page.dart (lines 429-448)
Edit accounting_page.dart
Added 1 line
Bash Re-run accounting tests with isExpanded fix
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/accounting_test.dart 2>&1 | tail -30

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/accounting_test.dart
00:00 +0: Accounting Feature AccountingPage displays account ledgers tab
00:00 +1: Accounting Feature Reports tab shows trial balance
00:00 +2: Accounting Feature Can create a new account ledger
00:00 +3: All tests passed!
This overflow pattern likely exists in my other DropdownButtonFormField widgets too. Let me check proactively rather than wait for more test failures:

Bash Check all DropdownButtonFormField usages for the isExpanded fix
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && grep -n -B2 -A2 "DropdownButtonFormField" lib/features/reports/presentation/reports_page.dart lib/features/inventory/presentation/inventory_page.dart lib/features/transactions/presentation/transaction_document_page.dart lib/features/steel/presentation/steel_management_page.dart lib/features/customer/presentation/customer_management_page.dart lib/features/supplier/presentation/supplier_management_page.dart 2>/dev/null | grep -E "^lib|isExpanded|DropdownButtonFormField"

OUT
lib/features/reports/presentation/reports_page.dart-113-    return SizedBox(
lib/features/reports/presentation/reports_page.dart-114-      width: 260,
lib/features/reports/presentation/reports_page.dart:115:      child: DropdownButtonFormField<_ReportKind>(
lib/features/reports/presentation/reports_page.dart-116-        initialValue: _kind,
lib/features/reports/presentation/reports_page.dart-117-        decoration: const InputDecoration(labelText: 'Report'),
lib/features/reports/presentation/reports_page.dart-133-      return SizedBox(
lib/features/reports/presentation/reports_page.dart-134-        width: 220,
lib/features/reports/presentation/reports_page.dart:135:        child: DropdownButtonFormField<String>(
lib/features/reports/presentation/reports_page.dart-136-          initialValue: _stockFilter,
lib/features/reports/presentation/reports_page.dart-137-          decoration: const InputDecoration(labelText: 'Filter'),
lib/features/reports/presentation/reports_page.dart-185-          SizedBox(
lib/features/reports/presentation/reports_page.dart-186-            width: 180,
lib/features/reports/presentation/reports_page.dart:187:            child: DropdownButtonFormField<String>(
lib/features/reports/presentation/reports_page.dart-188-              initialValue: _groupBy,
lib/features/reports/presentation/reports_page.dart-189-              decoration: const InputDecoration(labelText: 'Group By'),
lib/features/reports/presentation/reports_page.dart-213-          SizedBox(
lib/features/reports/presentation/reports_page.dart-214-            width: 180,
lib/features/reports/presentation/reports_page.dart:215:            child: DropdownButtonFormField<String>(
lib/features/reports/presentation/reports_page.dart-216-              initialValue: _documentType,
lib/features/reports/presentation/reports_page.dart-217-              decoration: const InputDecoration(labelText: 'Type'),
lib/features/steel/presentation/steel_management_page.dart-73-                    SizedBox(
lib/features/steel/presentation/steel_management_page.dart-74-                      width: 200,
lib/features/steel/presentation/steel_management_page.dart:75:                      child: DropdownButtonFormField<String>(
lib/features/steel/presentation/steel_management_page.dart-76-                        value: state.query.category ?? '',
lib/features/steel/presentation/steel_management_page.dart-77-                        decoration: const InputDecoration(
lib/features/steel/presentation/steel_management_page.dart-98-                    SizedBox(
lib/features/steel/presentation/steel_management_page.dart-99-                      width: 180,
lib/features/steel/presentation/steel_management_page.dart:100:                      child: DropdownButtonFormField<String>(
lib/features/steel/presentation/steel_management_page.dart-101-                        value: state.query.status,
lib/features/steel/presentation/steel_management_page.dart-102-                        decoration: const InputDecoration(labelText: 'Status'),
lib/features/supplier/presentation/supplier_management_page.dart-67-                    SizedBox(
lib/features/supplier/presentation/supplier_management_page.dart-68-                      width: 180,
lib/features/supplier/presentation/supplier_management_page.dart:69:                      child: DropdownButtonFormField<String>(
lib/features/supplier/presentation/supplier_management_page.dart-70-                        value: state.query.status,
lib/features/supplier/presentation/supplier_management_page.dart-71-                        decoration: const InputDecoration(labelText: 'Status'),
lib/features/customer/presentation/customer_management_page.dart-67-                    SizedBox(
lib/features/customer/presentation/customer_management_page.dart-68-                      width: 180,
lib/features/customer/presentation/customer_management_page.dart:69:                      child: DropdownButtonFormField<String>(
lib/features/customer/presentation/customer_management_page.dart-70-                        value: state.query.status,
lib/features/customer/presentation/customer_management_page.dart-71-                        decoration: const InputDecoration(labelText: 'Status'),
reports_page.dart has the same pattern with even longer labels ("Transaction Report" = 18 chars) — fixing proactively before I write its test:

Bash Find exact line numbers for all dropdowns in reports_page.dart
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && grep -n "child: DropdownButtonFormField" lib/features/reports/presentation/reports_page.dart

OUT
115:      child: DropdownButtonFormField<_ReportKind>(
135:        child: DropdownButtonFormField<String>(
187:            child: DropdownButtonFormField<String>(
215:            child: DropdownButtonFormField<String>(
Bash Add isExpanded:true to all four dropdowns in reports_page.dart
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && python3 -c "
import re
path = 'lib/features/reports/presentation/reports_page.dart'
with open(path) as f:
    content = f.read()
content = content.replace(
    'child: DropdownButtonFormField<_ReportKind>(\n        initialValue: _kind,',
    'child: DropdownButtonFormField<_ReportKind>(\n        initialValue: _kind,\n        isExpanded: true,'
)
content = content.replace(
    'child: DropdownButtonFormField<String>(\n          initialValue: _stockFilter,',
    'child: DropdownButtonFormField<String>(\n          initialValue: _stockFilter,\n          isExpanded: true,'
)
content = content.replace(
    'child: DropdownButtonFormField<String>(\n              initialValue: _groupBy,',
    'child: DropdownButtonFormField<String>(\n              initialValue: _groupBy,\n              isExpanded: true,'
)
content = content.replace(
    'child: DropdownButtonFormField<String>(\n              initialValue: _documentType,',
    'child: DropdownButtonFormField<String>(\n              initialValue: _documentType,\n              isExpanded: true,'
)
with open(path, 'w') as f:
    f.write(content)
print('done')
"
grep -n "isExpanded" lib/features/reports/presentation/reports_page.dart

OUT
done
117:        isExpanded: true,
138:          isExpanded: true,
191:              isExpanded: true,
220:              isExpanded: true,
Let me check stock_analysis_page.dart and transaction_document_page.dart for the same pattern too:

Bash Check stock analysis, transaction document, and migration pages for dropdown pattern
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && grep -n -B1 -A1 "DropdownButtonFormField" lib/features/inventory/presentation/stock_analysis_page.dart lib/features/transactions/presentation/transaction_document_page.dart lib/features/migration/presentation/migration_page.dart 2>/dev/null

OUT
lib/features/inventory/presentation/stock_analysis_page.dart-81-                        width: 160,
lib/features/inventory/presentation/stock_analysis_page.dart:82:                        child: DropdownButtonFormField<int>(
lib/features/inventory/presentation/stock_analysis_page.dart-83-                          initialValue: _days,
Read stock_analysis_page.dart (lines 79-96)
Edit stock_analysis_page.dart
Added 1 line
Bash Analyze the modified pages for compile errors
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter analyze lib/features/reports lib/features/accounting lib/features/inventory 2>&1 | tail -20

OUT
Analyzing 3 items...                                            

   info • Use the null-aware marker '?' rather than a null check via an 'if' • lib/features/inventory/data/inventory_remote_repository.dart:54:15 • use_null_aware_elements
   info • Use the null-aware marker '?' rather than a null check via an 'if' • lib/features/inventory/data/inventory_remote_repository.dart:63:15 • use_null_aware_elements
   info • Use the null-aware marker '?' rather than a null check via an 'if' • lib/features/inventory/data/inventory_remote_repository.dart:72:15 • use_null_aware_elements
   info • Use the null-aware marker '?' rather than a null check via an 'if' • lib/features/inventory/data/inventory_remote_repository.dart:101:29 • use_null_aware_elements
   info • Use the null-aware marker '?' rather than a null check via an 'if' • lib/features/inventory/data/inventory_remote_repository.dart:110:29 • use_null_aware_elements

5 issues found. (ran in 1.2s)
Now fixing the transactions_test.dart stub with real coverage:

Write transactions_test.dart
226 lines
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/customer/application/customer_controller.dart';
import 'package:frontend/features/customer/data/customer_models.dart';
import 'package:frontend/features/customer/data/customer_repository.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';
import 'package:frontend/features/transactions/data/transaction_remote_repository.dart';
import 'package:frontend/features/transactions/presentation/sales_management_page.dart';
import 'package:frontend/features/transactions/presentation/transaction_controller.dart';
import 'package:frontend/features/transactions/presentation/transactions_hub_page.dart';

class _FakeTransactionRepository implements TransactionRemoteRepository {
  final List<Map<String, dynamic>> sales = [
    {
      'id': 'sale-1',
      'document_no': 'SAL-00001',
      'document_date': '2026-01-01T00:00:00Z',
      'party_name': 'Test Customer',
      'total_amount': '5000',
      'status': 'posted',
      'lines': [],
    },
  ];

  @override
  Future<Map<String, dynamic>> listDocuments(
    String endpoint, {
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? status,
    int page = 1,
    int size = 20,
  }) async {
    final items = endpoint == 'sales' ? sales : <Map<String, dynamic>>[];
    return {'items': items, 'total': items.length, 'page': page, 'size': size, 'total_pages': 1};
  }

  @override
  Future<Map<String, dynamic>> getDocument(String endpoint, String id) async =>
      sales.firstWhere((s) => s['id'] == id);

  @override
  Future<Map<String, dynamic>> createDocument(String endpoint, Map<String, dynamic> payload) async {
    final created = {
      'id': 'sale-${sales.length + 1}',
      'document_no': 'SAL-${(sales.length + 1).toString().padLeft(5, '0')}',
      'document_date': payload['document_date'],
      'party_name': payload['party_name'],
      'total_amount': '0',
      'status': 'posted',
      'lines': payload['lines'],
    };
    sales.add(created);
    return created;
  }

  @override
  Future<Map<String, dynamic>> cancelDocument(String endpoint, String id) async {
    final index = sales.indexWhere((s) => s['id'] == id);
    sales[index] = {...sales[index], 'status': 'cancelled'};
    return sales[index];
  }
}

class _FakeCustomerRepositoryForTx implements CustomerRepository {
  @override
  Future<CustomerListResult> listCustomers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final item = CustomerItem(
      id: 'cust-1',
      name: 'Test Customer',
      mobile: '+92 300 1111111',
      phone: null,
      address: null,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    );
    return CustomerListResult(
      items: [item],
      pagination: CustomerPagination(
        total: 1,
        page: 1,
        size: size,
        totalPages: 1,
        sortBy: sortBy,
        sortOrder: sortOrder,
        search: search,
        status: status,
      ),
    );
  }

  @override
  Future<CustomerItem> createCustomer(CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> updateCustomer(String id, CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> deleteCustomer(String id) => throw UnimplementedError();
}

class _FakeSteelRepositoryForTx implements SteelRepository {
  @override
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    final item = SteelItem(
      id: 'item-1',
      code: 'RND-6',
      name: '6mm Round',
      category: null,
      unit: 'KG',
      description: null,
      legacySrNo: null,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: null,
      updatedBy: null,
      isActive: true,
    );
    return SteelListResult(
      items: [item],
      pagination: SteelPagination(
        total: 1,
        page: 1,
        size: size,
        totalPages: 1,
        sortBy: sortBy,
        sortOrder: sortOrder,
        search: search,
        category: category,
        status: status,
      ),
    );
  }

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> deleteSteel(String id) => throw UnimplementedError();
}

void main() {
  group('Transactions Feature', () {
    testWidgets('TransactionsHubPage displays navigation cards', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: TransactionsHubPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sales'), findsOneWidget);
      expect(find.text('Purchases'), findsOneWidget);
      expect(find.text('Receipts'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);
      expect(find.text('Vouchers'), findsOneWidget);
    });

    testWidgets('Tapping Sales card opens SalesManagementPage', (tester) async {
      final repository = _FakeTransactionRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionRepositoryProvider.overrideWithValue(repository),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepositoryForTx()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepositoryForTx()),
          ],
          child: const MaterialApp(home: Scaffold(body: TransactionsHubPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sales'));
      await tester.pumpAndSettle();

      expect(find.text('SAL-00001'), findsOneWidget);
      expect(find.text('Test Customer'), findsOneWidget);
    });

    testWidgets('SalesManagementPage lists sales from the repository', (tester) async {
      final repository = _FakeTransactionRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionRepositoryProvider.overrideWithValue(repository),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepositoryForTx()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepositoryForTx()),
          ],
          child: const MaterialApp(home: Scaffold(body: SalesManagementPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SAL-00001'), findsOneWidget);
      expect(find.text('5000'), findsOneWidget);
    });
  });
}
Bash Run new transactions tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/transactions_test.dart 2>&1 | tail -60

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/transactions_test.dart
00:00 +0: Transactions Feature TransactionsHubPage displays navigation cards
00:00 +1: Transactions Feature Tapping Sales card opens SalesManagementPage
00:00 +2: Transactions Feature SalesManagementPage lists sales from the repository
00:00 +3: All tests passed!
All 3 pass. Now new tests for the three pages with zero prior coverage — starting with reports_page.dart:

Write reports_page_test.dart
217 lines
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/customer/application/customer_controller.dart';
import 'package:frontend/features/customer/data/customer_models.dart';
import 'package:frontend/features/customer/data/customer_repository.dart';
import 'package:frontend/features/reports/data/reports_remote_repository.dart';
import 'package:frontend/features/reports/presentation/reports_controller.dart';
import 'package:frontend/features/reports/presentation/reports_page.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';
import 'package:frontend/features/supplier/application/supplier_controller.dart';
import 'package:frontend/features/supplier/data/supplier_models.dart';
import 'package:frontend/features/supplier/data/supplier_repository.dart';

class _FakeReportsRepository implements ReportsRemoteRepository {
  @override
  Future<Map<String, dynamic>> getSaleRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? customerId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  }) async {
    return {
      'group_by': groupBy,
      'total_quantity': '10',
      'total_amount': '1000',
      'rows': [
        {
          'document_no': 'SAL-00001',
          'date': '2026-01-01T00:00:00Z',
          'party_name': 'Test Customer',
          'item_name': '6mm Round',
          'quantity_kg': '10',
          'rate': '100',
          'amount': '1000',
          'vehicle_no': 'TRK-1',
        },
      ],
      'groups': null,
    };
  }

  @override
  Future<Map<String, dynamic>> getPurchaseRegister({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? supplierId,
    String? steelItemId,
    String? vehicleNo,
    String groupBy = 'none',
  }) async => {'group_by': groupBy, 'total_quantity': '0', 'total_amount': '0', 'rows': <Map<String, dynamic>>[]};

  @override
  Future<List<Map<String, dynamic>>> getTransactionReport({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    String? steelItemId,
    String? documentType,
    String? vehicleNo,
  }) async => [];

  @override
  Future<List<Map<String, dynamic>>> getStockReport({String filter = 'all'}) async => [];
}

class _FakeCustomerRepo implements CustomerRepository {
  @override
  Future<CustomerListResult> listCustomers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async => CustomerListResult(
    items: const [],
    pagination: CustomerPagination(
      total: 0,
      page: 1,
      size: size,
      totalPages: 0,
      sortBy: sortBy,
      sortOrder: sortOrder,
      search: search,
      status: status,
    ),
  );

  @override
  Future<CustomerItem> createCustomer(CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> updateCustomer(String id, CustomerUpsertRequest request) => throw UnimplementedError();

  @override
  Future<CustomerItem> deleteCustomer(String id) => throw UnimplementedError();
}

class _FakeSupplierRepo implements SupplierRepository {
  @override
  Future<SupplierListResult> listSuppliers({
    String? search,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async => SupplierListResult(
    items: const [],
    pagination: SupplierPagination(
      total: 0,
      page: 1,
      size: size,
      totalPages: 0,
      sortBy: sortBy,
      sortOrder: sortOrder,
      search: search,
      status: status,
    ),
  );

  @override
  Future<SupplierItem> createSupplier(SupplierUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SupplierItem> updateSupplier(String id, SupplierUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SupplierItem> deleteSupplier(String id) => throw UnimplementedError();
}

class _FakeSteelRepo implements SteelRepository {
  @override
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async => SteelListResult(
    items: const [],
    pagination: SteelPagination(
      total: 0,
      page: 1,
      size: size,
      totalPages: 0,
      sortBy: sortBy,
      sortOrder: sortOrder,
      search: search,
      category: category,
      status: status,
    ),
  );

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> deleteSteel(String id) => throw UnimplementedError();
}

void main() {
  group('Reports Feature', () {
    testWidgets('ReportsPage defaults to Sale Register and shows its rows', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportsRepositoryProvider.overrideWithValue(_FakeReportsRepository()),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepo()),
            supplierRepositoryProvider.overrideWithValue(_FakeSupplierRepo()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepo()),
          ],
          child: const MaterialApp(home: Scaffold(body: ReportsPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reports'), findsWidgets);
      expect(find.text('SAL-00001'), findsOneWidget);
      expect(find.text('Test Customer'), findsOneWidget);
    });

    testWidgets('Can switch to the Stock Report view', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportsRepositoryProvider.overrideWithValue(_FakeReportsRepository()),
            customerRepositoryProvider.overrideWithValue(_FakeCustomerRepo()),
            supplierRepositoryProvider.overrideWithValue(_FakeSupplierRepo()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepo()),
          ],
          child: const MaterialApp(home: Scaffold(body: ReportsPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<Object?>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stock Report').last);
      await tester.pumpAndSettle();

      expect(find.text('Filter'), findsOneWidget);
    });
  });
}
Bash Run new reports page tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/reports_page_test.dart 2>&1 | tail -80

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/reports_page_test.dart
00:00 +0: Reports Feature ReportsPage defaults to Sale Register and shows its rows
00:00 +1: Reports Feature Can switch to the Stock Report view
══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞════════════════════════════════════════════════════
The following StateError was thrown running a test:
Bad state: No element

When the exception was thrown, this was the stack:
#0      Iterable.first (dart:core/iterable.dart:663:7)
#1      _FirstFinderMixin.filter (package:flutter_test/src/finders.dart:1340:28)
#3      _AncestorFinderMixin.allCandidates (package:flutter_test/src/finders.dart:1814:49)
#4      FinderBase.evaluate (package:flutter_test/src/finders.dart:987:76)
#5      WidgetController.widgetList (package:flutter_test/src/controller.dart:843:19)
#6      WidgetController._maybeViewOf (package:flutter_test/src/controller.dart:790:34)
#7      WidgetController.tap (package:flutter_test/src/controller.dart:1073:31)
#8      main.<anonymous closure>.<anonymous closure> (file:///Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK%20STeel%20Mill/Steel/frontend/test/features/reports_page_test.dart:208:20)
<asynchronous suspension>
#9      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#10     TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1682:5)
<asynchronous suspension>
<asynchronous suspension>
(elided 2 frames from dart:async-patch and package:stack_trace)

The test description was:
  Can switch to the Stock Report view
════════════════════════════════════════════════════════════════════════════════════════════════════
00:00 +1 -1: Reports Feature Can switch to the Stock Report view [E]
  Test failed. See exception logs above.
  The test description was: Can switch to the Stock Report view
  
00:00 +1 -1: Some tests failed.
Edit reports_page_test.dart
Modified
Bash Re-run reports page tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/reports_page_test.dart 2>&1 | tail -30

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/reports_page_test.dart
00:00 +0: Reports Feature ReportsPage defaults to Sale Register and shows its rows
00:00 +1: Reports Feature Can switch to the Stock Report view
00:00 +2: All tests passed!
Both pass. Now migration_page.dart:

Write migration_page_test.dart
104 lines
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/migration/data/migration_remote_repository.dart';
import 'package:frontend/features/migration/presentation/migration_controller.dart';
import 'package:frontend/features/migration/presentation/migration_page.dart';

class _FakeMigrationRepository implements MigrationRemoteRepository {
  bool lastCommit = false;

  @override
  Future<Map<String, dynamic>> importLegacyWorkbook({required String filePath, required bool commit}) async {
    lastCommit = commit;
    return {
      'mode': commit ? 'commit' : 'dry_run',
      'source_file': filePath,
      'movement_rows_read': 100,
      'movement_rows_imported': 100,
      'movement_rows_skipped_existing': 0,
      'movement_rows_failed': 0,
      'steel_items_read': 5,
      'steel_items_created': 5,
      'account_ledgers_read': 3,
      'account_ledgers_created': 3,
      'transaction_type_counts': {'SALE': 60, 'PURCHASE': 40},
      'reconciliation_ok': true,
      'stock_reconciliation': [
        {'item_name': '6mm Round', 'expected_closing': '740', 'computed_closing': '740', 'matches': true},
      ],
      'errors': <Map<String, dynamic>>[],
    };
  }
}

void main() {
  group('Migration Feature', () {
    testWidgets('Dry run shows the reconciliation report and enables Commit', (tester) async {
      final repository = _FakeMigrationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [migrationRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: MigrationPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Run Dry Run'));
      await tester.pumpAndSettle();

      expect(repository.lastCommit, isFalse);
      expect(find.text('dry_run'), findsOneWidget);
      expect(find.text('6mm Round'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      final commitButton = tester.widget<OutlinedButton>(
        find.ancestor(of: find.text('Commit Import'), matching: find.byType(OutlinedButton)),
      );
      expect(commitButton.onPressed, isNotNull);
    });

    testWidgets('Commit button is disabled before any dry run has been made', (tester) async {
      final repository = _FakeMigrationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [migrationRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: MigrationPage())),
        ),
      );
      await tester.pumpAndSettle();

      final commitButton = tester.widget<OutlinedButton>(
        find.ancestor(of: find.text('Commit Import'), matching: find.byType(OutlinedButton)),
      );
      expect(commitButton.onPressed, isNull);
    });

    testWidgets('Commit requires confirmation before calling the repository with commit=true', (tester) async {
      final repository = _FakeMigrationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [migrationRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: Scaffold(body: MigrationPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Run Dry Run'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Commit Import'));
      await tester.pumpAndSettle();

      expect(find.text('Commit Legacy Import?'), findsOneWidget);
      expect(repository.lastCommit, isFalse); // not yet confirmed

      await tester.tap(find.text('Commit').last);
      await tester.pumpAndSettle();

      expect(repository.lastCommit, isTrue);
    });
  });
}
Bash Run new migration page tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/migration_page_test.dart 2>&1 | tail -80

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/migration_page_test.dart
00:00 +0: Migration Feature Dry run shows the reconciliation report and enables Commit
00:00 +1: Migration Feature Commit button is disabled before any dry run has been made
00:00 +2: Migration Feature Commit requires confirmation before calling the repository with commit=true
00:00 +3: All tests passed!
Excellent — that last test verifies the actual safety gate I built for the risky commit action. Now stock_analysis_page.dart:

Write stock_analysis_page_test.dart
110 lines
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/features/inventory/data/inventory_remote_repository.dart';
import 'package:frontend/features/inventory/presentation/inventory_controller.dart';
import 'package:frontend/features/inventory/presentation/stock_analysis_page.dart';
import 'package:frontend/features/steel/application/steel_controller.dart';
import 'package:frontend/features/steel/data/steel_models.dart';
import 'package:frontend/features/steel/data/steel_repository.dart';

class _FakeInventoryRepository implements InventoryRemoteRepository {
  @override
  Future<Map<String, dynamic>> getStockSummary({String? steelItemId}) async => {'current_stock': 0};

  @override
  Future<List<Map<String, dynamic>>> getStockHistory({String? steelItemId}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getStockAdjustmentHistory({String? steelItemId}) async => [];

  @override
  Future<Map<String, dynamic>> createStockAdjustment(Map<String, dynamic> payload) async => {};

  @override
  Future<List<Map<String, dynamic>>> getCurrentStock() async => [];

  @override
  Future<List<Map<String, dynamic>>> getStockAging() async => [];

  @override
  Future<Map<String, dynamic>> getMovementAnalysis({String? steelItemId, int days = 30}) async => {
    'total_inward': '200',
    'total_outward': '150',
    'average_daily_outflow': '5',
    'movement_variance': '2',
    'trend': 'INCREASING',
  };

  @override
  Future<List<Map<String, dynamic>>> getMovementSeries({String? steelItemId, int days = 30}) async => [
    {'movement_date': '2026-01-01', 'inward': '20', 'outward': '10'},
  ];

  @override
  Future<List<Map<String, dynamic>>> getVelocityRanking({int days = 30}) async => [
    {'item_code': 'RND-6', 'item_name': '6mm Round', 'total_inward': '200', 'total_outward': '150'},
  ];

  @override
  Future<Map<String, dynamic>> submitPhysicalCount(Map<String, dynamic> payload) async => {};
}

class _FakeSteelRepository implements SteelRepository {
  @override
  Future<SteelListResult> listSteel({
    String? search,
    String? category,
    String status = 'all',
    int page = 1,
    int size = 10,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async => SteelListResult(
    items: const [],
    pagination: SteelPagination(
      total: 0,
      page: 1,
      size: size,
      totalPages: 0,
      sortBy: sortBy,
      sortOrder: sortOrder,
      search: search,
      category: category,
      status: status,
    ),
  );

  @override
  Future<SteelItem> createSteel(SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> updateSteel(String id, SteelUpsertRequest request) => throw UnimplementedError();

  @override
  Future<SteelItem> deleteSteel(String id) => throw UnimplementedError();
}

void main() {
  group('Stock Analysis Feature', () {
    testWidgets('StockAnalysisPage shows movement trend summary and velocity ranking', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            inventoryRepositoryProvider.overrideWithValue(_FakeInventoryRepository()),
            steelRepositoryProvider.overrideWithValue(_FakeSteelRepository()),
          ],
          child: const MaterialApp(home: Scaffold(body: StockAnalysisPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Movement Trend'), findsOneWidget);
      expect(find.text('Trend: INCREASING'), findsOneWidget);
      expect(find.text('Velocity Ranking'), findsOneWidget);
      expect(find.textContaining('RND-6'), findsOneWidget);
    });
  });
}
Bash Run new stock analysis page tests
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test test/features/stock_analysis_page_test.dart 2>&1 | tail -60

OUT
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/stock_analysis_page_test.dart
00:00 +0: Stock Analysis Feature StockAnalysisPage shows movement trend summary and velocity ranking
00:00 +1: All tests passed!
All new frontend tests pass. Let's run the full analyze + test suite:

Bash Check for compile errors across entire frontend
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter analyze 2>&1 | grep -E "error •"

OUT
(Bash completed with no output)
Bash Run full flutter test suite
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && flutter test > /tmp/flutter_test_p10.txt 2>&1; echo "EXIT: $?"; grep -E "^\d|All tests passed|Some tests failed|00:0.*[+-][0-9]+.*:" /tmp/flutter_test_p10.txt | tail -30; tail -5 /tmp/flutter_test_p10.txt; rm -f /tmp/flutter_test_p10.txt

OUT
EXIT: 0
00:00 +0: loading /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/customer_management_test.dart
00:00 +0: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/customer_management_test.dart: renders customer list, supports search, add, edit, and delete
00:00 +1: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/customer_management_test.dart: renders customer list, supports search, add, edit, and delete
00:00 +2: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/customer_management_test.dart: renders customer list, supports search, add, edit, and delete
00:00 +3: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/customer_management_test.dart: renders customer list, supports search, add, edit, and delete
00:00 +4: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/customer_management_test.dart: renders customer list, supports search, add, edit, and delete
00:01 +5: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/supplier_management_test.dart: renders supplier list, supports search, add, edit, and delete
00:01 +6: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/supplier_management_test.dart: renders supplier list, supports search, add, edit, and delete
00:01 +7: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/supplier_management_test.dart: renders supplier list, supports search, add, edit, and delete
00:02 +8: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/migration_page_test.dart: Migration Feature Dry run shows the reconciliation report and enables Commit
00:02 +9: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/migration_page_test.dart: Migration Feature Dry run shows the reconciliation report and enables Commit
00:02 +10: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/features/reports_page_test.dart: Reports Feature ReportsPage defaults to Sale Register and shows its rows
00:02 +11: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:02 +12: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +13: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +14: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +15: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +16: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +17: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +18: All tests passed!
00:03 +14: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +15: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +16: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +17: /Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend/test/steel_management_test.dart: renders steel list, supports search, add, edit, and delete
00:03 +18: All tests passed!
Bash Count actual test files and testWidgets calls
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/frontend" && find test -iname "*_test.dart" | sort && echo "---" && grep -rc "testWidgets(" test/*.dart test/features/*.dart | awk -F: '{sum+=$2; print} END {print "TOTAL:", sum}'

OUT
test/customer_management_test.dart
test/features/accounting_test.dart
test/features/inventory_test.dart
test/features/migration_page_test.dart
test/features/reports_page_test.dart
test/features/stock_analysis_page_test.dart
test/features/transactions_test.dart
test/steel_management_test.dart
test/supplier_management_test.dart
test/widget_test.dart
---
test/supplier_management_test.dart:1
test/customer_management_test.dart:1
test/steel_management_test.dart:1
test/widget_test.dart:1
test/features/accounting_test.dart:3
test/features/inventory_test.dart:2
test/features/migration_page_test.dart:3
test/features/reports_page_test.dart:2
test/features/stock_analysis_page_test.dart:1
test/features/transactions_test.dart:3
TOTAL: 18
18 real widget tests across 10 files, all passing, zero placeholder stubs remaining. Final backend check, then documentation:

Bash Final backend suite confirmation
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel/backend" && python3 -m pytest -q 2>&1 | tail -5

OUT
  /Library/Frameworks/Python.framework/Versions/3.12/lib/python3.12/site-packages/jwt/api_jwt.py:368: InsecureKeyLengthWarning: The HMAC key is 11 bytes long, which is below the minimum recommended length of 32 bytes for SHA256. See RFC 7518 Section 3.2.
    decoded = self.decode_complete(

-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html
58 passed, 973 warnings in 10.46s
Update Todos

Backend: fill coverage gaps + performance tests + concurrency tests (found & fixed real race condition bug)

Frontend: widget tests for Reports/Migration/Stock Analysis pages + fixed 3 stub files + 2 real overflow bugs

Full pytest + flutter analyze/test pass, re-check coverage

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 10 with real numbers + honest UAT checklist
Read IMPLEMENTATION_PROGRESS.md (lines 229-248)
Edit IMPLEMENTATION_PROGRESS.md
Added 22 lines
Now TODO.md:

Bash Find Phase 10 section in TODO.md
IN
cd "/Users/waleedhassan/Library/CloudStorage/OneDrive-UETMardan/Desktop/RK STeel Mill/Steel" && grep -n "Phase 10" TODO.md

OUT
106:### Phase 10 - Testing
187:- **Phase 10 starts after:** Phase 9 complete ✅ — ready to start
Read TODO.md (lines 107-120)
Edit TODO.md
Modified
Edit TODO.md
Added 1 line
Update Todos

Backend: fill coverage gaps + performance tests + concurrency tests (found & fixed real race condition bug)

Frontend: widget tests for Reports/Migration/Stock Analysis pages + fixed 3 stub files + 2 real overflow bugs

Full pytest + flutter analyze/test pass, re-check coverage

Update TODO.md/IMPLEMENTATION_PROGRESS.md for Phase 10 with real numbers + honest UAT checklist
Phase 10 complete — and it found real bugs, not just padding numbers
Backend: 91% → 94% coverage (36 → 58 tests, measured with pytest-cov, not guessed). Closed real gaps — the /api/v1/migration/legacy-import endpoint that imported your 6,655 real rows had never been tested via HTTP, only its underlying function directly.

Performance (NFR-002 target: <2s for 100K rows): stock_on_hand 7ms, stock_history 619ms, transaction search 76ms. All well under target (SQLite-tested; noted the Postgres-timing caveat honestly rather than overclaiming).

Concurrency — found a real bug: a 50-request smoke test surfaced IntegrityError: UNIQUE constraint failed: financial_documents.document_no. Document numbering read a count and incremented it — under concurrent requests, two callers could read the same count and collide. Fixed with a retry-on-collision pattern in accounting_service.py. Verified 30/30 concurrent stock adjustments now succeed with zero lost updates, across 3 repeated full-suite runs.

Frontend — found the "tests" weren't testing anything: inventory_test.dart, accounting_test.dart, and transactions_test.dart were expect(true, true) stubs that had been reported as "passing" throughout this whole project without verifying a single thing. Replaced all three with real tests, and added coverage for the three pages that had zero tests at all (Reports, Migration, Stock Analysis). Writing those surfaced two genuine layout overflow bugs (DropdownButtonFormFields too narrow for their own longest option), fixed with the standard isExpanded: true approach. Final state: 18 real tests, 0 stubs, 0 analyze errors.

What I can't do for you: User Acceptance Testing. Everything above verifies the code does what it claims — UAT is your staff comparing this against the actual legacy workbook and their real workflow. I left a concrete checklist for that in IMPLEMENTATION_PROGRESS.md.

TODO.md and IMPLEMENTATION_PROGRESS.md are updated. Phase 11 (Packaging) is next whenever you want it.

