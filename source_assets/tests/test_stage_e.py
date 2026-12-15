import json
from pathlib import Path

from export_stage_e import (
    ANDROID_DENSITIES,
    MAX_MASTER_PNG_BYTES,
    MAX_RUNTIME_WEBP_BYTES,
    has_clean_alpha_edges,
)

ROOT = Path(".")


def test_manifest_exists_and_all_files_exist() -> None:
    manifest_path = ROOT / "assets/manifest.json"
    assert manifest_path.exists()
    payload = json.loads(manifest_path.read_text(encoding="utf-8"))
    entries = payload["assets"]
    assert len(entries) == 62
    for entry in entries:
        file_path = ROOT / entry["path"]
        assert file_path.exists(), f"Missing manifest file: {entry['path']}"
        assert has_clean_alpha_edges(file_path), f"Alpha halo detected: {entry['path']}"


def test_android_launcher_densities_match_spec() -> None:
    for density, expected_size in ANDROID_DENSITIES.items():
        for layer in ("foreground", "background", "monochrome"):
            path = ROOT / f"assets/brand/icon/launcher_android/{density}/ieum_launcher_{layer}.png"
            assert path.exists()
            assert path.stat().st_size <= MAX_MASTER_PNG_BYTES
            from PIL import Image

            assert Image.open(path).size == (expected_size, expected_size)


def test_runtime_webp_files_stay_within_size_budget() -> None:
    webp_files = [
        *sorted((ROOT / "assets/characters").rglob("*.webp")),
        *sorted((ROOT / "assets/world").rglob("*.webp")),
    ]
    assert len(webp_files) == 40
    for path in webp_files:
        assert path.stat().st_size <= MAX_RUNTIME_WEBP_BYTES
