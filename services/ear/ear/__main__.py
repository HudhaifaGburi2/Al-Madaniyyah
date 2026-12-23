"""Run the ear: `python -m ear`. Listens on $PORT (default 8080), plain HTTP: HTTPS is
terminated by the host in front of it (Cloud Run). Reads $EAR_REFS_DIR and $EAR_CONFIG."""

from __future__ import annotations

import logging.config
import os

import uvicorn

from .app import create_app
from .logsetup import LOG_CONFIG


def server_options() -> dict:
    return {
        "host": os.environ.get("HOST", "0.0.0.0"),
        "port": int(os.environ.get("PORT", "8080")),
        "access_log": False,      # it would log client addresses and full URLs
        "server_header": False,
        "log_config": LOG_CONFIG,
        "proxy_headers": False,   # nothing here uses the client's address
    }


def main() -> None:
    logging.config.dictConfig(LOG_CONFIG)
    uvicorn.run(create_app(), **server_options())


if __name__ == "__main__":
    main()
