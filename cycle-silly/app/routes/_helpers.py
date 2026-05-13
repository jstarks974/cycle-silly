from __future__ import annotations

import logging
from functools import wraps
from typing import Callable

from flask import redirect

logger = logging.getLogger(__name__)


def handle_errors(redirect_path: str):
    """Catch unhandled exceptions in a route and redirect with an error flag."""

    def decorator(view: Callable):
        @wraps(view)
        def wrapper(*args, **kwargs):
            try:
                return view(*args, **kwargs)
            except ValueError as exc:
                logger.warning("Bad input in %s: %s", view.__name__, exc)
                return redirect(f"{redirect_path}?error=invalid_input")
            except Exception:
                logger.exception("Error in %s", view.__name__)
                return redirect(f"{redirect_path}?error=server_error")

        return wrapper

    return decorator


def proc_status(result: dict | None) -> str:
    """Extract the status string from a stored procedure result row."""
    if not result:
        return ""
    if "result" in result:
        return str(result["result"])
    # Some procedures return rows_deleted only
    if "rows_deleted" in result:
        return f"rows_deleted={result['rows_deleted']}"
    return str(next(iter(result.values()), ""))


def parse_int(value: str | None, field: str) -> int:
    """Parse an integer form field, raising ValueError with a message."""
    if value is None or value == "":
        raise ValueError(f"{field} is required")
    try:
        return int(value)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{field} must be an integer") from exc
