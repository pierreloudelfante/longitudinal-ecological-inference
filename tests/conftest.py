"""Load the public sources at the paths used by the v2.6 imports and tests."""
from __future__ import annotations

import csv
import os
from pathlib import Path
import shutil
import sys
import tempfile

import pytest


PROJECT = Path(__file__).resolve().parents[1]
# Use a private copy so tests can write caches without touching a replication kit.
_workspace = tempfile.TemporaryDirectory(prefix="ei-tests-", ignore_cleanup_errors=True)
ROOT = Path(_workspace.name)
with (PROJECT / "replication/reference/source_paths.csv").open(encoding="utf-8", newline="") as stream:
    for row in csv.DictReader(stream):
        source = (PROJECT / row["github_path"]).resolve()
        target = (ROOT / row["kit_path"]).resolve()
        if not source.is_relative_to(PROJECT) or not target.is_relative_to(ROOT.resolve()):
            raise ValueError(f"Invalid source path in {row}")
        if target.exists():
            raise ValueError(f"Duplicate kit path in {row}")
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)

sys.path.insert(0, str(ROOT))
os.environ.setdefault("MPLCONFIGDIR", str(ROOT / ".cache" / "matplotlib"))
os.environ.setdefault("NUMBA_CACHE_DIR", str(ROOT / ".cache" / "numba"))


@pytest.fixture(scope="session")
def kit_path() -> Path:
    """Files whose original bytes are checked must come from the extracted kit."""
    location = os.environ.get("LONGITUDINAL_TEST_KIT")
    if not location:
        pytest.skip("Set LONGITUDINAL_TEST_KIT to the extracted v2.6 kit")
    return Path(location).resolve(strict=True)
