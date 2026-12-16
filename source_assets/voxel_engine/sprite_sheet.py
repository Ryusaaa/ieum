from pathlib import Path
from typing import List, Tuple

from PIL import Image, ImageDraw

from voxel_engine.palette import BrandColors


def compose_sprite_sheet(frames: List[Image.Image]) -> Image.Image:
    if not frames:
        raise ValueError("frames cannot be empty")
    w, h = frames[0].size
    sheet = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for idx, frame in enumerate(frames):
        sheet.paste(frame, (idx * w, 0))
    return sheet


def save_png_and_webp(
    image: Image.Image,
    png_path: Path,
    webp_path: Path,
    quality: int = 86,
) -> Tuple[int, int]:
    png_path.parent.mkdir(parents=True, exist_ok=True)
    webp_path.parent.mkdir(parents=True, exist_ok=True)
    image.save(png_path, format="PNG", optimize=True)
    image.save(webp_path, format="WEBP", quality=quality, method=6)
    return png_path.stat().st_size, webp_path.stat().st_size


def build_contact_sheet(
    cells: List[Tuple[str, Image.Image]],
    output_path: Path,
    columns: int = 4,
    thumb_size: int = 240,
) -> None:
    padding = 20
    label_height = 34
    cell_w = thumb_size + padding * 2
    cell_h = thumb_size + label_height + padding * 2
    rows = max(1, (len(cells) + columns - 1) // columns)
    canvas = Image.new(
        "RGBA",
        (columns * cell_w + padding, rows * cell_h + padding),
        (*BrandColors.CREAM_LIGHT, 255),
    )
    draw = ImageDraw.Draw(canvas)

    for idx, (label, img) in enumerate(cells):
        col = idx % columns
        row = idx // columns
        x0 = padding + col * cell_w
        y0 = padding + row * cell_h
        draw.rounded_rectangle(
            [x0, y0, x0 + cell_w - padding, y0 + cell_h - padding],
            radius=16,
            fill=(*BrandColors.WHITE, 255),
            outline=(*BrandColors.SAND, 255),
            width=2,
        )
        preview = img.copy()
        preview.thumbnail((thumb_size, thumb_size), Image.Resampling.LANCZOS)
        px = x0 + (cell_w - padding - preview.width) // 2
        py = y0 + 10 + (thumb_size - preview.height) // 2
        canvas.alpha_composite(preview, dest=(px, py))
        draw.text(
            (x0 + 12, y0 + thumb_size + 14),
            label,
            fill=(*BrandColors.INDIGO_DEEP, 255),
        )

    output_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(output_path, format="PNG", optimize=True)
