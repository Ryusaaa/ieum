from collections.abc import Callable
from dataclasses import dataclass

from PIL import Image

from brand.icon.icon_render import RenderedIcon
from brand.icon.launcher_preview import masked_preview, monochrome_preview

LIGHT_SURFACE = (244, 244, 246, 255)
DARK_SURFACE = (27, 27, 31, 255)
MONO_INK_ON_LIGHT = (20, 20, 28, 255)
MONO_INK_ON_DARK = (245, 245, 247, 255)
PREVIEW_SIZE = 96
LAUNCHER_SIZE = 48
ZOOM_FACTOR = 3

CellRenderer = Callable[[RenderedIcon, int], Image.Image]


@dataclass(frozen=True)
class SheetColumn:
    label: str
    width: int
    render: CellRenderer


def framed(item: Image.Image, width: int, surface: tuple[int, int, int, int]) -> Image.Image:
    cell = Image.new("RGBA", (width, width), surface)
    cell.alpha_composite(item, ((width - item.width) // 2, (width - item.height) // 2))
    return cell.convert("RGB")


def master_cell(icon: RenderedIcon, width: int) -> Image.Image:
    return icon.master.resize((width, width), Image.LANCZOS).convert("RGB")


def circle_cell(icon: RenderedIcon, width: int) -> Image.Image:
    return framed(masked_preview(icon.master, PREVIEW_SIZE, "circle"), width, LIGHT_SURFACE)


def squircle_cell(icon: RenderedIcon, width: int) -> Image.Image:
    return framed(masked_preview(icon.master, PREVIEW_SIZE, "squircle"), width, LIGHT_SURFACE)


def launcher_light_cell(icon: RenderedIcon, width: int) -> Image.Image:
    return framed(masked_preview(icon.master, LAUNCHER_SIZE, "squircle"), width, LIGHT_SURFACE)


def launcher_dark_cell(icon: RenderedIcon, width: int) -> Image.Image:
    return framed(masked_preview(icon.master, LAUNCHER_SIZE, "squircle"), width, DARK_SURFACE)


def launcher_zoom_cell(icon: RenderedIcon, width: int) -> Image.Image:
    small = masked_preview(icon.master, LAUNCHER_SIZE, "squircle")
    zoomed_size = LAUNCHER_SIZE * ZOOM_FACTOR
    zoomed = small.resize((zoomed_size, zoomed_size), Image.NEAREST)
    return framed(zoomed, width, LIGHT_SURFACE)


def mono_light_cell(icon: RenderedIcon, width: int) -> Image.Image:
    preview = monochrome_preview(icon.object_layer, PREVIEW_SIZE, MONO_INK_ON_LIGHT, LIGHT_SURFACE)
    return framed(preview, width, LIGHT_SURFACE)


def launcher_circle_light_cell(icon: RenderedIcon, width: int) -> Image.Image:
    return framed(masked_preview(icon.master, LAUNCHER_SIZE, "circle"), width, LIGHT_SURFACE)


def mono_dark_cell(icon: RenderedIcon, width: int) -> Image.Image:
    preview = monochrome_preview(icon.object_layer, LAUNCHER_SIZE, MONO_INK_ON_DARK, DARK_SURFACE)
    return framed(preview, width, DARK_SURFACE)


EXPLORATION_COLUMNS = [
    SheetColumn("Master 1024", 260, master_cell),
    SheetColumn("Mask bulat 96", 130, circle_cell),
    SheetColumn("Mask squircle 96", 130, squircle_cell),
    SheetColumn("48 px terang", 100, launcher_light_cell),
    SheetColumn("48 px gelap", 100, launcher_dark_cell),
    SheetColumn("48 px x3", 170, launcher_zoom_cell),
    SheetColumn("Mono 96", 130, mono_light_cell),
    SheetColumn("Mono 48 gelap", 110, mono_dark_cell),
]

PROPORTION_COLUMNS = [
    SheetColumn("Master 1024", 260, master_cell),
    SheetColumn("Bulat 96", 130, circle_cell),
    SheetColumn("Squircle 96", 130, squircle_cell),
    SheetColumn("48 squircle terang", 110, launcher_light_cell),
    SheetColumn("48 squircle gelap", 110, launcher_dark_cell),
    SheetColumn("48 bulat terang", 110, launcher_circle_light_cell),
    SheetColumn("48 px x3", 170, launcher_zoom_cell),
    SheetColumn("Mono 96", 130, mono_light_cell),
    SheetColumn("Mono 48 gelap", 110, mono_dark_cell),
]
