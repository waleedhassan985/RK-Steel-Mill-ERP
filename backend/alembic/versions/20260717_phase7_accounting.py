"""phase 7 accounting: sub-accounts + payment method

Revision ID: 20260717phase7
Revises: 20260717phase6
Create Date: 2026-07-17 00:00:05.000000
"""

from __future__ import annotations

from alembic import op
import sqlalchemy as sa


revision = '20260717phase7'
down_revision = '20260717phase6'
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column('account_ledgers', sa.Column('parent_account_id', sa.String(length=36), nullable=True))
    op.create_foreign_key(
        'fk_account_ledgers_parent_account_id',
        'account_ledgers',
        'account_ledgers',
        ['parent_account_id'],
        ['id'],
    )
    op.create_index(op.f('ix_account_ledgers_parent_account_id'), 'account_ledgers', ['parent_account_id'], unique=False)

    op.add_column('financial_documents', sa.Column('payment_method', sa.String(length=10), nullable=True))


def downgrade() -> None:
    op.drop_column('financial_documents', 'payment_method')
    op.drop_index(op.f('ix_account_ledgers_parent_account_id'), table_name='account_ledgers')
    op.drop_constraint('fk_account_ledgers_parent_account_id', 'account_ledgers', type_='foreignkey')
    op.drop_column('account_ledgers', 'parent_account_id')
