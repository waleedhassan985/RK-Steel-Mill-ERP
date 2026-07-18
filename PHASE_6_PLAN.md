# Phase 6 Planning: Inventory Engine

**Estimated Duration:** 2-3 sessions  
**Dependency:** Phase 5 (Transactions) ✅ COMPLETE

---

## Overview

Phase 6 builds on the stock transaction foundation from Phase 5 to create comprehensive inventory management and reporting capabilities. This phase transforms raw stock movements into actionable inventory intelligence.

---

## Phase 6 Modules

### 1. Stock Ledger (New Table)
**Purpose:** Periodic snapshot of stock balances per item per date

**Fields:**
- `steel_item_id` (FK to SteelItem)
- `ledger_date` (date when snapshot taken)
- `opening_balance` (kg)
- `inward_qty` (kg)
- `outward_qty` (kg)
- `closing_balance` (kg)
- `created_at`

**Business Logic:**
- Calculated daily from StockTransaction aggregations
- Supports stock valuation (if cost tracking added in Phase 7)
- Enables historical analysis and audits

---

### 2. Current Stock View
**Purpose:** Real-time inventory position by steel item

**API Endpoint:**
```
GET /api/v1/inventory/current-stock
Response:
{
  "data": [
    {
      "steel_item_id": "uuid",
      "item_code": "MS-PLATE-10MM",
      "item_name": "Mild Steel Plate 10MM",
      "current_qty": 250.5,
      "uom": "kg",
      "reorder_level": 100,
      "status": "HEALTHY|LOW|CRITICAL"
    }
  ]
}
```

**Logic:**
- Query aggregated `stock_on_hand()` from StockTransaction
- Compare against reorder_level from SteelItem
- Flag items below reorder_level

---

### 3. Stock Aging Report
**Purpose:** Identify slow-moving inventory

**Calculation:**
- Group by `created_at` date in StockTransaction
- For each steel item, calculate days since last movement
- Classify: Fresh (0-7d), Active (8-30d), Aged (31-90d), Stale (>90d)

**API Endpoint:**
```
GET /api/v1/inventory/stock-aging
Response:
{
  "data": [
    {
      "steel_item_id": "uuid",
      "item_name": "Mild Steel Plate",
      "current_qty": 150,
      "last_movement_date": "2026-07-10",
      "days_since_movement": 7,
      "aging_category": "FRESH"
    }
  ]
}
```

---

### 4. Stock Movement Analysis
**Purpose:** Track velocity and trends

**Query Pattern:**
```python
# Get last 30 days movements per item
SELECT 
  steel_item_id,
  DATE(transaction_date) as movement_date,
  SUM(CASE WHEN direction='in' THEN quantity_kg ELSE 0 END) as inward,
  SUM(CASE WHEN direction='out' THEN quantity_kg ELSE 0 END) as outward
FROM stock_transaction
WHERE transaction_date >= NOW() - INTERVAL '30 days'
GROUP BY steel_item_id, DATE(transaction_date)
```

**API Endpoint:**
```
GET /api/v1/inventory/movement-analysis?days=30&steel_item_id=uuid
Response:
{
  "data": {
    "steel_item_id": "uuid",
    "period_days": 30,
    "total_inward": 500.0,
    "total_outward": 450.0,
    "average_daily_outflow": 15.0,
    "movement_variance": 25.5,
    "trend": "INCREASING|STABLE|DECREASING"
  }
}
```

---

### 5. Stock Valuation (Optional - Phase 6B)
**Purpose:** Inventory value tracking

**Logic:**
- Track cost per unit in StockTransaction or separate CostHistory table
- Valuation = current_qty × average_cost_per_unit
- Support FIFO/LIFO/weighted average costing

**API Endpoint:**
```
GET /api/v1/inventory/valuation
Response:
{
  "data": {
    "total_items": 15,
    "total_qty_kg": 5000.0,
    "total_value_usd": 125000.0,
    "by_item": [...]
  }
}
```

---

### 6. Reorder Level Management
**Purpose:** Automatic purchase order triggers

**Enhancement to SteelItem:**
- Add fields: `reorder_level`, `economic_order_qty`, `lead_time_days`
- API to update reorder levels per item

**Feature (Phase 6B):**
- Automatic PO suggestion when stock falls below reorder_level
- Calculate order qty = EOQ or 1.5× monthly consumption
- Integrate with purchase requisition workflow

---

### 7. Stock Count & Reconciliation
**Purpose:** Physical inventory verification

**New API Endpoint:**
```
POST /api/v1/inventory/physical-count
Body:
{
  "count_date": "2026-07-31",
  "items": [
    {
      "steel_item_id": "uuid",
      "physical_qty": 245.5,
      "reason_variance": "Stock theft detected"
    }
  ]
}

Result:
- Creates adjustment document
- Logs variance (system vs physical)
- Posts corrective stock transaction
```

---

## Frontend Enhancements (Phase 6)

### 1. Inventory Dashboard
- **Widget 1:** Current Stock Grid
  - Item code, current qty, reorder level, status
  - Color-coded: Green (OK), Yellow (Low), Red (Critical)
  
- **Widget 2:** Stock Aging Summary
  - Pie chart: Fresh/Active/Aged/Stale percentages
  
- **Widget 3:** Recent Movements
  - Last 10 transactions with item, qty, direction, date

### 2. Stock Analysis Page
- Movement trends chart (30-day inbound/outbound)
- Velocity ranking (fastest/slowest movers)
- Variance analysis (expected vs actual)

### 3. Physical Count Workflow
- Form to enter physical count by item
- Auto-calculate variance
- Post adjustment transactions
- Print count sheet template

### 4. Reorder Management (Phase 6B)
- List of items below reorder level
- Auto-generated PO suggestions
- One-click purchase requisition creation

---

## Database Changes

### New Table: StockLedger
```sql
CREATE TABLE stock_ledger (
  id UUID PRIMARY KEY,
  steel_item_id UUID NOT NULL,
  ledger_date DATE NOT NULL,
  opening_balance DECIMAL(18,3),
  inward_qty DECIMAL(18,3),
  outward_qty DECIMAL(18,3),
  closing_balance DECIMAL(18,3),
  created_at TIMESTAMP,
  FOREIGN KEY (steel_item_id) REFERENCES steel_items(id),
  UNIQUE(steel_item_id, ledger_date)
);
```

### New Columns: SteelItem (Phase 6B)
```sql
ALTER TABLE steel_items ADD COLUMN reorder_level DECIMAL(18,3) DEFAULT 0;
ALTER TABLE steel_items ADD COLUMN economic_order_qty DECIMAL(18,3);
ALTER TABLE steel_items ADD COLUMN lead_time_days INT DEFAULT 0;
```

---

## Backend Implementation Order

1. **Stock Ledger Service** (queries + aggregations)
   - `get_current_stock_by_item()`
   - `get_stock_aging()`
   - `get_movement_analysis(days=30)`

2. **Stock Ledger APIs**
   - GET `/api/v1/inventory/current-stock`
   - GET `/api/v1/inventory/stock-aging`
   - GET `/api/v1/inventory/movement-analysis`

3. **Valuation Service** (Phase 6B)
   - `calculate_stock_valuation()`
   - `get_average_cost_per_unit(steel_item_id)`

4. **Physical Count Service**
   - `create_physical_count(items)`
   - Auto-post adjustment transactions
   - Calculate and log variances

5. **Integration Tests**
   - Test stock aging calculation
   - Test movement analysis aggregations
   - Test physical count adjustment posting

---

## Frontend Implementation Order

1. **Inventory Dashboard**
   - Display current stock by item
   - Reorder status indicators
   - Last 10 movements

2. **Stock Analysis Page**
   - Movement trends chart
   - Velocity ranking table

3. **Physical Count Form**
   - Multi-item entry
   - Variance preview
   - Adjustment posting

4. **Reorder Management** (Phase 6B)
   - List items below reorder level
   - PO suggestion UI
   - Purchase requisition creation

---

## Acceptance Criteria

- ✅ Current stock query returns accurate balances
- ✅ Stock aging classification correct (days calculated properly)
- ✅ Movement analysis aggregates last 30/60/90 days correctly
- ✅ Physical count creates adjustment transactions
- ✅ Variances logged and tracked
- ✅ Dashboard displays real-time inventory position
- ✅ Charts render movement trends accurately
- ✅ Reorder alerts triggered when stock < reorder_level
- ✅ All queries optimized (< 500ms for 10K+ items)
- ✅ Tests cover: calculations, edge cases, data integrity

---

## Estimated Effort

| Task | Complexity | Time |
|------|-----------|------|
| Stock Ledger Service | Low | 2h |
| Current Stock/Aging APIs | Low | 3h |
| Movement Analysis API | Medium | 4h |
| Physical Count Workflow | Medium | 4h |
| Dashboard UI | Medium | 4h |
| Stock Analysis Charts | Medium | 3h |
| Integration Tests | Medium | 3h |
| **Total** | | **23h** |

**Estimated Duration:** 2-3 full sessions

---

## Dependencies & Blockers

- ✅ Phase 5 complete (StockTransaction table ready)
- ✅ Phase 4 master data (SteelItem table ready)
- ✅ Phase 2 auth (API authentication ready)
- ⏳ No external dependencies

---

## Success Metrics

1. **Accuracy:** Stock balances match source transactions (100%)
2. **Performance:** Current stock query < 200ms for 10K items
3. **Coverage:** All 7 transaction types reflected in stock ledger
4. **Usability:** Dashboard loads in < 2 seconds
5. **Reliability:** Zero lost stock movements (ACID compliance)

---

## Rollback Plan

If Phase 6 introduces issues:
1. Keep Phase 5 database schema unchanged
2. New queries are read-only on existing tables
3. Rollback: Delete stock_ledger table, revert APIs
4. Stock transactions remain intact; re-run aggregations on restore

---

## Next Steps

1. ✅ Complete Phase 5 (current status)
2. ⏳ Review and approve Phase 6 plan
3. ⏳ Begin database schema enhancements
4. ⏳ Implement stock ledger queries
5. ⏳ Build inventory APIs
6. ⏳ Create frontend dashboard and analysis pages

---

*Last Updated: 2026-07-17*  
*Ready for Implementation: YES*
