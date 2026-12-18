import json
from pathlib import Path

MANIFEST_RELATIVE = Path("assets/manifest.json")
LOCKED_CATEGORIES = frozenset({"brand"})
REGENERATED_STATUS = "Proposed"


def refresh_manifest_sizes(repo_root: Path) -> int:
    manifest_path = repo_root / MANIFEST_RELATIVE
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    refreshed = 0
    for entry in manifest["assets"]:
        if entry["category"] in LOCKED_CATEGORIES:
            continue
        asset_path = repo_root / entry["path"]
        entry["size_bytes"] = asset_path.stat().st_size
        entry["status"] = REGENERATED_STATUS
        refreshed += 1
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return refreshed
