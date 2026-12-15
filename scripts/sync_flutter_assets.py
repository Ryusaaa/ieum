import json
import shutil
from pathlib import Path

FONT_SOURCE = Path("source_assets/fonts/do_hyeon/DoHyeon-Regular.ttf")
FONT_DEST = Path("app/assets/fonts/DoHyeon-Regular.ttf")


def sync_runtime_assets(root: Path) -> list[str]:
    manifest = json.loads((root / "assets/manifest.json").read_text(encoding="utf-8"))
    app_assets_root = root / "app/assets"
    app_assets_root.mkdir(parents=True, exist_ok=True)
    copied: list[str] = []
    for entry in manifest["assets"]:
        if entry["format"] != "webp":
            continue
        src = root / entry["path"]
        rel = Path(entry["path"]).relative_to("assets")
        dest = app_assets_root / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dest)
        copied.append(f"assets/{rel.as_posix()}")
    font_dest = root / FONT_DEST
    font_dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(root / FONT_SOURCE, font_dest)
    return sorted(copied)


def generate_asset_catalog(root: Path, manifest_entries: list[dict]) -> None:
    webp_entries = [e for e in manifest_entries if e["format"] == "webp"]
    lines = [
        "class AssetCatalog {",
        "  AssetCatalog._();",
        "",
        "  static const Map<String, String> paths = {",
    ]
    for entry in webp_entries:
        rel = Path(entry["path"]).relative_to("assets").as_posix()
        lines.append(f"    '{entry['id']}': 'assets/{rel}',")
    lines.extend([
        "  };",
        "",
        "  static String resolve(String assetId) {",
        "    final path = paths[assetId];",
        "    if (path == null) {",
        "      throw ArgumentError('Unknown asset id: $assetId');",
        "    }",
        "    return path;",
        "  }",
        "}",
        "",
    ])
    out = root / "app/lib/assets/asset_catalog.dart"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    root = Path(".")
    manifest = json.loads((root / "assets/manifest.json").read_text(encoding="utf-8"))
    copied = sync_runtime_assets(root)
    generate_asset_catalog(root, manifest["assets"])
    print(f"synced_webp={len(copied)} font_bundled=DoHyeon-Regular.ttf")


if __name__ == "__main__":
    main()
