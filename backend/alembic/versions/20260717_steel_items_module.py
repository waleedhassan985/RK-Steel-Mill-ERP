"""create steel items table

Revision ID: 20260717steelitems
Revises: 
Create Date: 2026-07-17 00:00:00.000000
"""

from __future__ import annotations

from alembic import op
import sqlalchemy as sa


revision = '20260717steelitems'
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        'steel_items',
        sa.Column('id', sa.String(length=36), primary_key=True, nullable=False),
        sa.Column('legacy_sr_no', sa.Integer(), nullable=True),
        sa.Column('code', sa.String(length=50), nullable=False),
        sa.Column('name', sa.String(length=150), nullable=False),
        sa.Column('category', sa.String(length=100), nullable=True),
        sa.Column('unit', sa.String(length=32), nullable=True),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('created_by', sa.String(length=36), nullable=True),
        sa.Column('updated_by', sa.String(length=36), nullable=True),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.UniqueConstraint('legacy_sr_no', name='uq_steel_items_legacy_sr_no'),
        sa.UniqueConstraint('code', name='uq_steel_items_code'),
        sa.UniqueConstraint('name', name='uq_steel_items_name'),
    )
    op.create_index(op.f('ix_steel_items_legacy_sr_no'), 'steel_items', ['legacy_sr_no'], unique=False)
    op.create_index(op.f('ix_steel_items_code'), 'steel_items', ['code'], unique=False)
    op.create_index(op.f('ix_steel_items_name'), 'steel_items', ['name'], unique=False)
    op.create_index(op.f('ix_steel_items_category'), 'steel_items', ['category'], unique=False)


def downgrade() -> None:
    op.drop_index(op.f('ix_steel_items_category'), table_name='steel_items')
    op.drop_index(op.f('ix_steel_items_name'), table_name='steel_items')
    op.drop_index(op.f('ix_steel_items_code'), table_name='steel_items')
    op.drop_index(op.f('ix_steel_items_legacy_sr_no'), table_name='steel_items')
    op.drop_table('steel_items')
