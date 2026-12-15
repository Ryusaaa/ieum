from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from brand.icon.icon_render import RenderedIcon
from brand.icon.sheet_cells import SheetColumn

SHEET_PADDING = 20
ROW_HEIGHT = 350
HEADER_HEIGHT = 90
TITLE_TOP = 18
SUBTITLE_TOP = 54
ROW_TITLE_OFFSET = -2
COLUMN_LABEL_OFFSET = 34
CELL_OFFSET_BELOW_LABEL = 24
SHEET_BACKGROUND = "#E9E9EC"
PRIMARY_TEXT = "#1C1C22"
SECONDARY_TEXT = "#55555E"
TITLE_FONT_SIZE = 26
SUBTITLE_FONT_SIZE = 16
ROW_TITLE_FONT_SIZE = 20
COLUMN_LABEL_FONT_SIZE = 13
LABEL_FONT_CANDIDATES = {
    False: (
        Path("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"),
        Path("C:/Windows/Fonts/malgun.ttf"),
    ),
    True: (
        Path("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"),
        Path("C:/Windows/Fonts/malgunbd.ttf"),
    ),
}

Font = ImageFont.FreeTypeFont | ImageFont.ImageFont


def label_font(size: int, bold: bool = False) -> Font:
    installed = [path for path in LABEL_FONT_CANDIDATES[bold] if path.exists()]
    if installed:
        return ImageFont.truetype(installed[0], size)
    return ImageFont.load_default(size)


def sheet_size(columns: list[SheetColumn], row_count: int) -> tuple[int, int]:
    width = sum(column.width for column in columns) + SHEET_PADDING * (len(columns) + 1)
    height = HEADER_HEIGHT + ROW_HEIGHT * row_count + SHEET_PADDING
    return width, height


def draw_row(
    sheet: Image.Image,
    draw: ImageDraw.ImageDraw,
    icon: RenderedIcon,
    columns: list[SheetColumn],
    top: int,
) -> None:
    draw.text(
        (SHEET_PADDING, top + ROW_TITLE_OFFSET),
        icon.concept.title,
        font=label_font(ROW_TITLE_FONT_SIZE, True),
        fill=PRIMARY_TEXT,
    )
    left = SHEET_PADDING
    label_top = top + COLUMN_LABEL_OFFSET
    cell_top = label_top + CELL_OFFSET_BELOW_LABEL
    for column in columns:
        draw.text(
            (left, label_top),
            column.label,
            font=label_font(COLUMN_LABEL_FONT_SIZE),
            fill=SECONDARY_TEXT,
        )
        cell = column.render(icon, column.width)
        sheet.paste(cell, (left + (column.width - cell.width) // 2, cell_top))
        left += column.width + SHEET_PADDING


def build_contact_sheet(
    icons: list[RenderedIcon], columns: list[SheetColumn], title: str, subtitle: str
) -> Image.Image:
    sheet = Image.new("RGB", sheet_size(columns, len(icons)), SHEET_BACKGROUND)
    draw = ImageDraw.Draw(sheet)
    draw.text(
        (SHEET_PADDING, TITLE_TOP), title, font=label_font(TITLE_FONT_SIZE, True), fill=PRIMARY_TEXT
    )
    draw.text(
        (SHEET_PADDING, SUBTITLE_TOP),
        subtitle,
        font=label_font(SUBTITLE_FONT_SIZE),
        fill=SECONDARY_TEXT,
    )
    for row_index, icon in enumerate(icons):
        draw_row(sheet, draw, icon, columns, HEADER_HEIGHT + row_index * ROW_HEIGHT)
    return sheet
