"""phase 6 inventory engine: stock ledger + reorder levels

Revision ID: 20260717phase6
Revises: 20260717phase567
Create Date: 2026-07-17 00:00:04.000000
"""

from __future__ import annotations

from alembic import op
import sqlalchemy as sa


revision = '20260717phase6'
down_revision = '20260717phase567'
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        'stock_ledger',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('steel_item_id', sa.String(length=36), nullable=True),
        sa.Column('ledger_date', sa.Date(), nullable=False),
        sa.Column('opening_balance', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('inward_qty', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('outward_qty', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('closing_balance', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['steel_item_id'], ['steel_items.id']),
        sa.UniqueConstraint('steel_item_id', 'ledger_date', name='uq_stock_ledger_item_date'),
    )
    op.create_index(op.f('ix_stock_ledger_steel_item_id'), 'stock_ledger', ['steel_item_id'], unique=False)
    op.create_index(op.f('ix_stock_ledger_ledger_date'), 'stock_ledger', ['ledger_date'], unique=False)

    op.add_column('steel_items', sa.Column('reorder_level', sa.Numeric(18, 3), nullable=False, server_default='0'))
    op.add_column('steel_items', sa.Column('economic_order_qty', sa.Numeric(18, 3), nullable=True))
    op.add_column('steel_items', sa.Column('lead_time_days', sa.Integer(), nullable=False, server_default='0'))


def downgrade() -> None:
    op.drop_column('steel_items', 'lead_time_days')
    op.drop_column('steel_items', 'economic_order_qty')
    op.drop_column('steel_items', 'reorder_level')
    op.drop_index(op.f('ix_stock_ledger_ledger_date'), table_name='stock_ledger')
    op.drop_index(op.f('ix_stock_ledger_steel_item_id'), table_name='stock_ledger')
    op.drop_table('stock_ledger')
