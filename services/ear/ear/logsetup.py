"""Logging that cannot carry a child's clip (G-10).

- uvicorn's access log is off: it would record the client's address and full URL.
  The service logs its own line per request instead: method, path, status, time.
- Every handler strips exception details: a traceback can quote data (an exception
  message may contain a repr of the bytes being parsed), so only the exception's type
  name is kept, whichever library logged it.
"""

from __future__ import annotations

import logging
import re

_CONTROL = re.compile(r"[\x00-\x1f\x7f]")


class ScrubExceptions(logging.Filter):
    """Replace exception info and stack traces by the exception's type name."""

    def filter(self, record: logging.LogRecord) -> bool:
        if record.exc_info or record.exc_text or record.stack_info:
            kind = record.exc_info[0].__name__ if record.exc_info and record.exc_info[0] else "exception"
            try:
                message = record.getMessage()
            except Exception:  # a broken format string: keep only the template
                message = str(record.msg)
            record.msg = f"{message} [{kind}; details withheld]"
            record.args = None
            record.exc_info = None
            record.exc_text = None
            record.stack_info = None
        return True


def safe(text: str, limit: int = 80) -> str:
    """Text from a request (a path), cut short and without control characters."""
    return _CONTROL.sub("?", text)[:limit]


LOG_CONFIG: dict = {
    "version": 1,
    "disable_existing_loggers": False,
    "filters": {"scrub": {"()": "ear.logsetup.ScrubExceptions"}},
    "formatters": {"plain": {"format": "%(levelname)s %(name)s: %(message)s"}},
    "handlers": {
        "stderr": {
            "class": "logging.StreamHandler",
            "stream": "ext://sys.stderr",
            "formatter": "plain",
            "filters": ["scrub"],
        }
    },
    "loggers": {
        "ear": {"handlers": ["stderr"], "level": "INFO", "propagate": False},
        "uvicorn": {"handlers": ["stderr"], "level": "INFO", "propagate": False},
        "uvicorn.error": {"level": "INFO"},
        "uvicorn.access": {"handlers": [], "level": "CRITICAL", "propagate": False},
    },
    "root": {"handlers": ["stderr"], "level": "WARNING"},
}
