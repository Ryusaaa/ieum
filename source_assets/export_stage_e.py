import json
from dataclasses import asdict, dataclass
from pathlib import Path

import numpy as np
from PIL import Image

ANDROID_DENSITIES = {
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}
WEBP_QUALITY = 90
WEBP_METHOD = 6
MAX_RUNTIME_WEBP_BYTES = 35_000
MAX_MASTER_PNG_BYTES = 160_000


@dataclass(frozen=True)
class ManifestEntry:
    id: str
    category: str
    path: str
    format: str
    width: int
    height: int
    transparent: bool
    size_bytes: int
    status: str


def export_android_launcher_densities(final_dir: Path, out_dir: Path) -> list[Path]:
    layers = ("foreground", "background", "monochrome")
    written: list[Path] = []
    for density, size in ANDROID_DENSITIES.items():
        density_dir = out_dir / density
        density_dir.mkdir(parents=True, exist_ok=True)
        for layer in layers:
            source = Image.open(final_dir / f"ieum_launcher_{layer}.png")
            resized = source.resize((size, size), Image.LANCZOS)
            dest = density_dir / f"ieum_launcher_{layer}.png"
            resized.save(dest, optimize=True)
            written.append(dest)
    return written


def export_runtime_webp(png_paths: list[Path]) -> list[tuple[Path, int, int]]:
    results: list[tuple[Path, int, int]] = []
    for png_path in png_paths:
        webp_path = png_path.with_suffix(".webp")
        image = Image.open(png_path).convert("RGBA")
        image.save(webp_path, format="WEBP", quality=WEBP_QUALITY, method=WEBP_METHOD)
        results.append((webp_path, png_path.stat().st_size, webp_path.stat().st_size))
    return results


def has_clean_alpha_edges(path: Path) -> bool:
    if "monochrome" in path.name:
        return True
    image = Image.open(path)
    if "A" not in image.getbands():
        return True
    rgba = np.asarray(image.convert("RGBA"))
    alpha = rgba[:, :, 3]
    edge_band = (alpha >= 16) & (alpha <= 64)
    if not np.any(edge_band):
        return True
    edge_rgb = rgba[edge_band][:, :3]
    white_fringe = np.all(edge_rgb > 245, axis=1)
    return not bool(np.any(white_fringe))


def build_manifest_entry(
    asset_id: str, category: str, path: Path, root: Path, status: str
) -> ManifestEntry:
    image = Image.open(path)
    return ManifestEntry(
        id=asset_id,
        category=category,
        path=path.relative_to(root).as_posix(),
        format=path.suffix.lstrip("."),
        width=image.width,
        height=image.height,
        transparent="A" in image.getbands(),
        size_bytes=path.stat().st_size,
        status=status,
    )


def collect_final_entries(root: Path) -> list[ManifestEntry]:
    entries: list[ManifestEntry] = []
    brand_files = [
        ("brand.icon.master", "brand", root / "assets/brand/icon/final/ieum_app_icon_master.png"),
        ("brand.icon.fg", "brand", root / "assets/brand/icon/final/ieum_launcher_foreground.png"),
        ("brand.icon.bg", "brand", root / "assets/brand/icon/final/ieum_launcher_background.png"),
        ("brand.icon.mono", "brand", root / "assets/brand/icon/final/ieum_launcher_monochrome.png"),
        (
            "brand.icon.play_store",
            "brand",
            root / "assets/brand/icon/final/ieum_play_store_512.png",
        ),
        ("brand.wordmark.indigo", "brand", root / "assets/brand/wordmark/ieum_wordmark_indigo.png"),
        ("brand.wordmark.cream", "brand", root / "assets/brand/wordmark/ieum_wordmark_cream.png"),
    ]
    for asset_id, category, path in brand_files:
        entries.append(build_manifest_entry(asset_id, category, path, root, "Approved"))
    for density in ANDROID_DENSITIES:
        for layer in ("foreground", "background", "monochrome"):
            path = root / f"assets/brand/icon/launcher_android/{density}/ieum_launcher_{layer}.png"
            entries.append(
                build_manifest_entry(
                    f"brand.icon.android.{density}.{layer}", "brand", path, root, "Approved"
                )
            )
    for path in sorted((root / "assets/characters").rglob("*.webp")):
        is_c2 = any(
            part in path.parts
            for part in ("hair", "outfit", "accessory", "expression")
        ) or path.stem.startswith("tutor_expression_")
        status = "In Progress" if is_c2 else "Approved"
        entries.append(
            build_manifest_entry(f"characters.{path.stem}", "characters", path, root, status)
        )
    for path in sorted((root / "assets/world").rglob("*.webp")):
        entries.append(
            build_manifest_entry(
                f"world.{path.parent.name}.{path.stem}", "world", path, root, "Approved"
            )
        )
    return entries


def main() -> None:
    root = Path(".")
    export_android_launcher_densities(
        root / "assets/brand/icon/final",
        root / "assets/brand/icon/launcher_android",
    )
    runtime_pngs = [
        *sorted((root / "assets/characters/avatar/base").glob("*.png")),
        *sorted((root / "assets/characters/avatar/hair").glob("*.png")),
        *sorted((root / "assets/characters/avatar/outfit").glob("*.png")),
        *sorted((root / "assets/characters/avatar/accessory").glob("*.png")),
        *sorted((root / "assets/characters/avatar/expression").glob("*.png")),
        *sorted((root / "assets/characters/tutor").glob("*.png")),
        *sorted((root / "assets/world/hangul").glob("*.png")),
        *sorted((root / "assets/world/learning_objects").glob("*.png")),
        *sorted((root / "assets/world/topik_objects").glob("*.png")),
    ]
    webp_stats = export_runtime_webp(runtime_pngs)
    total_png = sum(p for _, p, _ in webp_stats)
    total_webp = sum(w for _, _, w in webp_stats)
    entries = collect_final_entries(root)
    halo_failures = [
        e.path for e in entries if e.transparent and not has_clean_alpha_edges(root / e.path)
    ]
    manifest_path = root / "assets/manifest.json"
    manifest_path.write_text(
        json.dumps({"version": 1, "assets": [asdict(e) for e in entries]}, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"webp_count={len(webp_stats)} png_bytes={total_png} webp_bytes={total_webp}")
    print(f"manifest_entries={len(entries)} halo_failures={len(halo_failures)}")
    if halo_failures:
        raise SystemExit(f"Halo check failed: {halo_failures}")


if __name__ == "__main__":
    main()
