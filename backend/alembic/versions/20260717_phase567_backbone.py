"""create transaction backbone

Revision ID: 20260717phase567
Revises: 20260717suppliers
Create Date: 2026-07-17 00:00:03.000000
"""

from __future__ import annotations

from alembic import op
import sqlalchemy as sa


revision = '20260717phase567'
down_revision = '20260717suppliers'
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        'account_ledgers',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('legacy_account_no', sa.String(length=50), nullable=True),
        sa.Column('name', sa.String(length=150), nullable=False),
        sa.Column('category', sa.String(length=50), nullable=True),
        sa.Column('address', sa.Text(), nullable=True),
        sa.Column('phone', sa.String(length=32), nullable=True),
        sa.Column('opening_balance', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('customer_id', sa.String(length=36), nullable=True),
        sa.Column('supplier_id', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('created_by', sa.String(length=36), nullable=True),
        sa.Column('updated_by', sa.String(length=36), nullable=True),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.UniqueConstraint('legacy_account_no', name='uq_account_ledgers_legacy_account_no'),
        sa.UniqueConstraint('name', name='uq_account_ledgers_name'),
    )
    op.create_index(op.f('ix_account_ledgers_legacy_account_no'), 'account_ledgers', ['legacy_account_no'], unique=False)
    op.create_index(op.f('ix_account_ledgers_name'), 'account_ledgers', ['name'], unique=False)
    op.create_index(op.f('ix_account_ledgers_category'), 'account_ledgers', ['category'], unique=False)

    op.create_table(
        'financial_documents',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('document_type', sa.String(length=32), nullable=False),
        sa.Column('document_no', sa.String(length=50), nullable=False),
        sa.Column('document_date', sa.DateTime(timezone=True), nullable=False),
        sa.Column('status', sa.String(length=20), nullable=False, server_default='posted'),
        sa.Column('customer_id', sa.String(length=36), nullable=True),
        sa.Column('supplier_id', sa.String(length=36), nullable=True),
        sa.Column('account_ledger_id', sa.String(length=36), nullable=True),
        sa.Column('party_name', sa.String(length=150), nullable=True),
        sa.Column('reference_no', sa.String(length=100), nullable=True),
        sa.Column('vehicle_no', sa.String(length=50), nullable=True),
        sa.Column('driver_name', sa.String(length=100), nullable=True),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('total_quantity', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('total_amount', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('created_by', sa.String(length=36), nullable=True),
        sa.Column('updated_by', sa.String(length=36), nullable=True),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.UniqueConstraint('document_no', name='uq_financial_documents_document_no'),
    )
    op.create_index(op.f('ix_financial_documents_document_type'), 'financial_documents', ['document_type'], unique=False)
    op.create_index(op.f('ix_financial_documents_document_no'), 'financial_documents', ['document_no'], unique=False)
    op.create_index(op.f('ix_financial_documents_document_date'), 'financial_documents', ['document_date'], unique=False)
    op.create_index(op.f('ix_financial_documents_status'), 'financial_documents', ['status'], unique=False)

    op.create_table(
        'financial_document_lines',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('document_id', sa.String(length=36), nullable=False),
        sa.Column('line_no', sa.Integer(), nullable=False),
        sa.Column('steel_item_id', sa.String(length=36), nullable=True),
        sa.Column('legacy_item_name', sa.String(length=150), nullable=True),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('quantity_kg', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('rate', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('amount', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index(op.f('ix_financial_document_lines_document_id'), 'financial_document_lines', ['document_id'], unique=False)

    op.create_table(
        'stock_transactions',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('document_id', sa.String(length=36), nullable=True),
        sa.Column('document_type', sa.String(length=32), nullable=False),
        sa.Column('document_no', sa.String(length=50), nullable=False),
        sa.Column('transaction_type', sa.String(length=50), nullable=False),
        sa.Column('transaction_date', sa.DateTime(timezone=True), nullable=False),
        sa.Column('steel_item_id', sa.String(length=36), nullable=True),
        sa.Column('legacy_item_name', sa.String(length=150), nullable=True),
        sa.Column('party_name', sa.String(length=150), nullable=True),
        sa.Column('quantity_kg', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('direction', sa.String(length=12), nullable=False),
        sa.Column('vehicle_no', sa.String(length=50), nullable=True),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index(op.f('ix_stock_transactions_document_id'), 'stock_transactions', ['document_id'], unique=False)
    op.create_index(op.f('ix_stock_transactions_document_type'), 'stock_transactions', ['document_type'], unique=False)
    op.create_index(op.f('ix_stock_transactions_document_no'), 'stock_transactions', ['document_no'], unique=False)
    op.create_index(op.f('ix_stock_transactions_transaction_type'), 'stock_transactions', ['transaction_type'], unique=False)
    op.create_index(op.f('ix_stock_transactions_transaction_date'), 'stock_transactions', ['transaction_date'], unique=False)

    op.create_table(
        'ledger_entries',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('document_id', sa.String(length=36), nullable=True),
        sa.Column('account_ledger_id', sa.String(length=36), nullable=True),
        sa.Column('ledger_name', sa.String(length=150), nullable=False),
        sa.Column('entry_type', sa.String(length=12), nullable=False),
        sa.Column('amount', sa.Numeric(18, 3), nullable=False, server_default='0'),
        sa.Column('narration', sa.Text(), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index(op.f('ix_ledger_entries_document_id'), 'ledger_entries', ['document_id'], unique=False)
    op.create_index(op.f('ix_ledger_entries_account_ledger_id'), 'ledger_entries', ['account_ledger_id'], unique=False)
    op.create_index(op.f('ix_ledger_entries_ledger_name'), 'ledger_entries', ['ledger_name'], unique=False)


def downgrade() -> None:
    op.drop_index(op.f('ix_ledger_entries_ledger_name'), table_name='ledger_entries')
    op.drop_index(op.f('ix_ledger_entries_account_ledger_id'), table_name='ledger_entries')
    op.drop_index(op.f('ix_ledger_entries_document_id'), table_name='ledger_entries')
    op.drop_table('ledger_entries')
    op.drop_index(op.f('ix_stock_transactions_transaction_date'), table_name='stock_transactions')
    op.drop_index(op.f('ix_stock_transactions_transaction_type'), table_name='stock_transactions')
    op.drop_index(op.f('ix_stock_transactions_document_no'), table_name='stock_transactions')
    op.drop_index(op.f('ix_stock_transactions_document_type'), table_name='stock_transactions')
    op.drop_index(op.f('ix_stock_transactions_document_id'), table_name='stock_transactions')
    op.drop_table('stock_transactions')
    op.drop_index(op.f('ix_financial_document_lines_document_id'), table_name='financial_document_lines')
    op.drop_table('financial_document_lines')
    op.drop_index(op.f('ix_financial_documents_status'), table_name='financial_documents')
    op.drop_index(op.f('ix_financial_documents_document_date'), table_name='financial_documents')
    op.drop_index(op.f('ix_financial_documents_document_no'), table_name='financial_documents')
    op.drop_index(op.f('ix_financial_documents_document_type'), table_name='financial_documents')
    op.drop_table('financial_documents')
    op.drop_index(op.f('ix_account_ledgers_category'), table_name='account_ledgers')
    op.drop_index(op.f('ix_account_ledgers_name'), table_name='account_ledgers')
    op.drop_index(op.f('ix_account_ledgers_legacy_account_no'), table_name='account_ledgers')
    op.drop_table('account_ledgers')