from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
import pytest

SERVICE_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SERVICE_DIR))
sys.path.insert(0, str(Path(__file__).resolve().parent))

from ear import config as config_mod  # noqa: E402
from ear import refs as refs_mod  # noqa: E402
from ear.engine import Engine  # noqa: E402
from ear.wav import to_wav_bytes  # noqa: E402
from synth import RATE, write_refs  # noqa: E402


@pytest.fixture(scope="session")
def refs_dir(tmp_path_factory: pytest.TempPathFactory) -> Path:
    """SYNTHETIC reference clips (see synth.py) for seven test items, three 'reciters'."""
    return write_refs(tmp_path_factory.mktemp("refs"))


@pytest.fixture(scope="session")
def engine(refs_dir: Path) -> Engine:
    return Engine(config_mod.load(), refs_mod.load(refs_dir, RATE))


@pytest.fixture
def client(engine: Engine):
    from fastapi.testclient import TestClient

    from ear.app import create_app

    with TestClient(create_app(engine)) as c:
        yield c


def wav(samples: np.ndarray) -> bytes:
    return to_wav_bytes(samples, RATE)
