from dataclasses import dataclass
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from brand.icon.palette import BACKGROUND_CREAM, BACKGROUND_INDIGO
from voxel_engine.color import hex_to_rgb

WORDMARK_TEXT = "이음"
DEFAULT_FONT_PATH = Path("source_assets/fonts/do_hyeon/DoHyeon-Regular.ttf")
WORDMARK_FONT_SIZE = 320
WORDMARK_PADDING_X = 64
WORDMARK_PADDING_Y = 48
TRANSPARENT = (0, 0, 0, 0)
OPAQUE = 255


@dataclass(frozen=True)
class WordmarkVariant:
    key: str
    ink_hex: str
    preview_background_hex: str


WORDMARK_VARIANTS = [
    WordmarkVariant("indigo", BACKGROUND_INDIGO, BACKGROUND_CREAM),
    WordmarkVariant("cream", BACKGROUND_CREAM, BACKGROUND_INDIGO),
]


def measure_text_bbox(text: str, font: ImageFont.FreeTypeFont) -> tuple[int, int, int, int]:
    probe = Image.new("RGBA", (1, 1), TRANSPARENT)
    draw = ImageDraw.Draw(probe)
    left, top, right, bottom = draw.textbbox((0, 0), text, font=font)
    return int(left), int(top), int(right), int(bottom)


def render_wordmark(
    text: str,
    ink_hex: str,
    font_path: Path = DEFAULT_FONT_PATH,
    font_size: int = WORDMARK_FONT_SIZE,
) -> Image.Image:
    font = ImageFont.truetype(font_path, font_size)
    left, top, right, bottom = measure_text_bbox(text, font)
    width = (right - left) + WORDMARK_PADDING_X * 2
    height = (bottom - top) + WORDMARK_PADDING_Y * 2
    image = Image.new("RGBA", (width, height), TRANSPARENT)
    draw = ImageDraw.Draw(image)
    draw.text(
        (WORDMARK_PADDING_X - left, WORDMARK_PADDING_Y - top),
        text,
        font=font,
        fill=(*hex_to_rgb(ink_hex), OPAQUE),
    )
    return image


def build_wordmark_preview(rendered: list[tuple[WordmarkVariant, Image.Image]]) -> Image.Image:
    gap = 24
    max_width = max(image.width for _, image in rendered)
    total_height = sum(image.height for _, image in rendered) + gap * (len(rendered) + 1)
    sheet = Image.new("RGB", (max_width + gap * 2, total_height), (233, 233, 236))
    y = gap
    for variant, wordmark in rendered:
        panel = Image.new(
            "RGBA", wordmark.size, (*hex_to_rgb(variant.preview_background_hex), OPAQUE)
        )
        panel.alpha_composite(wordmark)
        sheet.paste(panel.convert("RGB"), (gap, y))
        y += wordmark.height + gap
    return sheet
