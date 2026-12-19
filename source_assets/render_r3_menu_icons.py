import shutil
import sys
from pathlib import Path
from typing import Dict, List, Tuple

from PIL import Image

from stage_f_assets.menu_icon_scenes import build_r3_menu_icon_scenes
from voxel_engine.camera import ICON_CAMERA
from voxel_engine.rasterizer import render_scene
from voxel_engine.sprite_sheet import build_contact_sheet, save_png_and_webp

R3_ICON_SIZE = 128


def render_r3_menu_icons(repo_root: Path) -> Dict[str, Dict[str, int]]:
    assets_icons_dir = repo_root / "assets" / "ui" / "icons"
    app_icons_dir = repo_root / "app" / "assets" / "ui" / "icons"
    app_icons_dir.mkdir(parents=True, exist_ok=True)

    scenes = build_r3_menu_icon_scenes()
    report: Dict[str, Dict[str, int]] = {}
    cells: List[Tuple[str, Image.Image]] = []

    for name, scene in scenes.items():
        rendered = render_scene(scene, ICON_CAMERA, canvas_size=R3_ICON_SIZE)
        png_path = assets_icons_dir / f"{name}.png"
        webp_path = assets_icons_dir / f"{name}.webp"
        png_bytes, webp_bytes = save_png_and_webp(rendered, png_path, webp_path)
        shutil.copy2(webp_path, app_icons_dir / f"{name}.webp")
        report[name] = {"png_bytes": png_bytes, "webp_bytes": webp_bytes}
        cells.append((name, rendered))

    build_contact_sheet(
        cells,
        assets_icons_dir / "r3_menu_icons_contact_sheet.png",
        columns=5,
        thumb_size=128,
    )
    return report


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    report = render_r3_menu_icons(repo_root)
    total_webp = sum(entry["webp_bytes"] for entry in report.values())
    print(f"Rendered {len(report)} R3 2D voxel menu icons (total WebP: {total_webp} bytes)")
    for name, sizes in report.items():
        print(f"  {name}: webp={sizes['webp_bytes']}B png={sizes['png_bytes']}B")
    return 0


if __name__ == "__main__":
    sys.exit(main())
