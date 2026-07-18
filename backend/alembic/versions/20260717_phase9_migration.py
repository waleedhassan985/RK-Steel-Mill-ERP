"""phase 9 migration: legacy row tracking + migration_logs

Revision ID: 20260717phase9
Revises: 20260717phase7
Create Date: 2026-07-17 00:00:06.000000
"""

from __future__ import annotations

from alembic import op
import sqlalchemy as sa


revision = '20260717phase9'
down_revision = '20260717phase7'
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column('stock_transactions', sa.Column('legacy_sr_no', sa.Integer(), nullable=True))
    op.add_column('stock_transactions', sa.Column('legacy_row_no', sa.Integer(), nullable=True))
    op.create_index(op.f('ix_stock_transactions_legacy_sr_no'), 'stock_transactions', ['legacy_sr_no'], unique=False)
    op.create_index(op.f('ix_stock_transactions_legacy_row_no'), 'stock_transactions', ['legacy_row_no'], unique=True)

    op.create_table(
        'migration_logs',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('source_file', sa.String(length=255), nullable=False),
        sa.Column('mode', sa.String(length=10), nullable=False),
        sa.Column('status', sa.String(length=20), nullable=False),
        sa.Column('rows_read', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('rows_imported', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('rows_skipped', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('rows_failed', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('duration_seconds', sa.Float(), nullable=False, server_default='0'),
        sa.Column('details', sa.Text(), nullable=True),
        sa.Column('performed_by', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
    )


def downgrade() -> None:
    op.drop_table('migration_logs')
    op.drop_index(op.f('ix_stock_transactions_legacy_row_no'), table_name='stock_transactions')
    op.drop_index(op.f('ix_stock_transactions_legacy_sr_no'), table_name='stock_transactions')
    op.drop_column('stock_transactions', 'legacy_row_no')
    op.drop_column('stock_transactions', 'legacy_sr_no')
