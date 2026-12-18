"""create raw tables

Revision ID: f9df8b1ad19f
Revises: 58d924540743
Create Date: 2026-12-17 17:07:33.683162

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'f9df8b1ad19f'
down_revision: Union[str, None] = '58d924540743'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""

    inspector = sa.inspect(op.get_bind())
    schema = "raw"
    tables = [
        "balance_sheet_stmt",
        "cash_flow_stmt",
        "company_dividends",
        "company_profile",
        "earnings_reports",
        "income_stmt",
        "price_changes",
        "shares_float",
        "stock_quotes",
        "stock_splits",
    ]

    for table in tables:
        if not inspector.has_table(table, schema=schema):
            op.create_table(
                table,
                sa.Column("id", sa.Integer(), autoincrement=True, nullable=False),
                sa.Column("json_list", sa.JSON(), nullable=False),
                sa.Column(
                    "ingestion_ts",
                    sa.TIMESTAMP(),
                    server_default=sa.text("timezone('UTC', now())"),
                    nullable=True,
                ),
                sa.PrimaryKeyConstraint("id"),
                schema=schema,
            )


def downgrade() -> None:
    """Downgrade schema."""

    inspector = sa.inspect(op.get_bind())
    schema = "raw"
    tables = [
        "stock_splits",
        "stock_quotes",
        "shares_float",
        "price_changes",
        "income_stmt",
        "earnings_reports",
        "company_profile",
        "company_dividends",
        "cash_flow_stmt",
        "balance_sheet_stmt",
    ]

    for table in tables:
        if inspector.has_table(table, schema=schema):
            op.drop_table(table, schema=schema)