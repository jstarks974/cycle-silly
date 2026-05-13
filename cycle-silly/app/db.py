"""MySQL connection helpers.

A thin wrapper around mysqlclient that gives us a context-managed
connection and a single `call_proc` helper for stored procedures. This
keeps cursor lifecycle and result-set draining out of every route.
"""

from __future__ import annotations

import logging
import os
from contextlib import contextmanager
from typing import Any, Iterator, Optional, Sequence

import MySQLdb
from MySQLdb.cursors import DictCursor

logger = logging.getLogger(__name__)


def _connect() -> MySQLdb.Connection:
    return MySQLdb.connect(
        host=os.getenv("DB_HOST", "localhost"),
        user=os.getenv("DB_USER", ""),
        passwd=os.getenv("DB_PASSWORD", ""),
        db=os.getenv("DB_NAME", ""),
        charset="utf8mb4",
    )


@contextmanager
def get_connection() -> Iterator[MySQLdb.Connection]:
    """Yield a database connection, ensuring it's closed on exit."""
    conn = _connect()
    try:
        yield conn
    finally:
        conn.close()


def fetch_all(query: str, params: Sequence[Any] = ()) -> list[dict]:
    """Run a SELECT and return rows as a list of dicts."""
    with get_connection() as conn:
        cursor = conn.cursor(DictCursor)
        cursor.execute(query, params)
        return list(cursor.fetchall())


def fetch_one(query: str, params: Sequence[Any] = ()) -> Optional[dict]:
    """Run a SELECT and return the first row as a dict (or None)."""
    with get_connection() as conn:
        cursor = conn.cursor(DictCursor)
        cursor.execute(query, params)
        return cursor.fetchone()


def call_proc(name: str, params: Sequence[Any] = ()) -> Optional[dict]:
    """Call a stored procedure, drain extra result sets, return the first row.

    All write operations in this app are stored procedures. They return a
    single status row (e.g. {'result': '...', 'rows_deleted': N}); some
    return multiple result sets which must be drained before the cursor
    can be closed cleanly.
    """
    placeholders = ", ".join(["%s"] * len(params))
    sql = f"CALL {name}({placeholders})"

    with get_connection() as conn:
        cursor = conn.cursor(DictCursor)
        try:
            cursor.execute(sql, params)
            try:
                result = cursor.fetchone()
            except MySQLdb.ProgrammingError:
                # Procedure returned no result set
                result = None

            # Drain any additional result sets so commit() can succeed
            while cursor.nextset():
                pass

            conn.commit()
            return result
        except Exception:
            conn.rollback()
            raise
        finally:
            cursor.close()
