"""add source column to raw schema tables

Revision ID: 9a67327852a5
Revises: f9df8b1ad19f
Create Date: 2026-12-17 17:08:09.983068

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '9a67327852a5'
down_revision: Union[str, None] = 'f9df8b1ad19f'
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
        if inspector.has_table(table, schema=schema):
            columns = {
                column["name"]
                for column in inspector.get_columns(table, schema=schema)
            }

            if "source" not in columns:
                op.add_column(
                    table,
                    sa.Column(
                        "source",
                        sa.String(length=100),
                        nullable=False,
                        server_default="FMP",
                    ),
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
            columns = {
                column["name"]
                for column in inspector.get_columns(table, schema=schema)
            }

            if "source" in columns:
                op.drop_column(table, "source", schema=schema)