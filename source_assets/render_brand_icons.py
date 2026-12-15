import argparse
from pathlib import Path

from brand.icon.concepts import FINAL_ICON_CONCEPT
from brand.icon.contact_sheet import build_contact_sheet
from brand.icon.export import save_final_icon, save_icon_layers
from brand.icon.icon_render import render_icon
from brand.icon.render_sets import RENDER_SETS

RENDER_MODES = [*sorted(RENDER_SETS), "final"]


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Render Ieum voxel icon concepts.")
    parser.add_argument("render_set", choices=RENDER_MODES)
    parser.add_argument("output_dir", type=Path)
    return parser.parse_args()


def main() -> None:
    arguments = parse_arguments()
    output_dir: Path = arguments.output_dir
    output_dir.mkdir(parents=True, exist_ok=True)
    if arguments.render_set == "final":
        for path in save_final_icon(output_dir, render_icon(FINAL_ICON_CONCEPT)):
            print(path)
        return
    render_set = RENDER_SETS[arguments.render_set]
    icons = [render_icon(concept) for concept in render_set.concepts]
    for icon in icons:
        save_icon_layers(output_dir, icon)
    sheet = build_contact_sheet(icons, render_set.columns, render_set.title, render_set.subtitle)
    sheet_path = output_dir / render_set.sheet_file_name
    sheet.save(sheet_path, optimize=True)
    print(sheet_path)


if __name__ == "__main__":
    main()
