from pathlib import Path

from PIL import Image, ImageDraw

from brand.icon.contact_sheet import label_font
from characters.render import build_grid_sheet
from voxel_engine.camera import OrthographicCamera
from voxel_engine.rasterizer import render_voxels
from voxel_engine.render_settings import RenderSettings, ShadowSettings
from voxel_engine.scene import VoxelScene
from voxel_engine.shadow import render_cast_shadow
from world.palette import WORLD_ANGLES, WORLD_EXPORT_SIZE, WORLD_PALETTE, WorldObject

WORLD_CANONICAL_BOUNDS: VoxelScene = {(0, 0, 0): "cream", (8, 8, 8): "cream"}
WORLD_RENDER_SETTINGS = RenderSettings(canvas_size=1200, render_extent=920)
MOCKUP_CARD_W = 280
MOCKUP_CARD_H = 190
MOCKUP_GAP = 20
SCREEN_BG = (251, 241, 216, 255)
SCREEN_HEADER = (38, 52, 110, 255)
TEXT_LIGHT = "#FBF1D8"
TEXT_DARK = "#26346E"
TEXT_MUTED = "#55555E"


def render_world_object(item: WorldObject) -> Image.Image:
    camera = OrthographicCamera(
        WORLD_CANONICAL_BOUNDS,
        WORLD_ANGLES,
        WORLD_RENDER_SETTINGS.canvas_size,
        WORLD_RENDER_SETTINGS.render_extent,
    )
    shadow = render_cast_shadow(item.scene, camera, ShadowSettings())
    body = render_voxels(item.scene, WORLD_PALETTE, camera, WORLD_RENDER_SETTINGS)
    combined = Image.new("RGBA", body.size, (0, 0, 0, 0))
    combined.alpha_composite(shadow)
    combined.alpha_composite(body)
    return combined.resize((WORLD_EXPORT_SIZE, WORLD_EXPORT_SIZE), Image.LANCZOS)


def build_world_contact_sheet(
    groups: list[tuple[str, list[tuple[str, Image.Image]]]],
) -> Image.Image:
    return build_grid_sheet(
        "Ieum - Tahap D: aset dunia belajar (isometrik ortografik yaw 45°, pitch 32°)",
        "Tile Hangul 8x8, objek belajar 6-10 voxel, dan objek persiapan TOPIK",
        groups,
    )


def build_screen_mockup(
    screens: list[tuple[str, str, list[Path]]],
) -> Image.Image:
    cols = 4
    rows = 2
    width = MOCKUP_GAP + cols * (MOCKUP_CARD_W + MOCKUP_GAP)
    height = 80 + rows * (MOCKUP_CARD_H + MOCKUP_GAP)
    sheet = Image.new("RGB", (width, height), "#E9E9EC")
    draw = ImageDraw.Draw(sheet)
    draw.text(
        (MOCKUP_GAP, 14),
        "Ieum - Tahap D: peta penggunaan aset pada 8 layar",
        font=label_font(22, True),
        fill="#1C1C22",
    )
    draw.text(
        (MOCKUP_GAP, 44),
        "Mockup sederhana penempatan aset wajib per layar sebelum implementasi Flutter",
        font=label_font(14),
        fill=TEXT_MUTED,
    )
    for idx, (title, subtitle, asset_paths) in enumerate(screens):
        col, row = idx % cols, idx // cols
        x0 = MOCKUP_GAP + col * (MOCKUP_CARD_W + MOCKUP_GAP)
        y0 = 80 + row * (MOCKUP_CARD_H + MOCKUP_GAP)
        card = Image.new("RGBA", (MOCKUP_CARD_W, MOCKUP_CARD_H), SCREEN_BG)
        cd = ImageDraw.Draw(card)
        cd.rectangle((0, 0, MOCKUP_CARD_W, 38), fill=SCREEN_HEADER)
        cd.text((12, 10), title, font=label_font(14, True), fill=TEXT_LIGHT)
        cd.text((12, 46), subtitle, font=label_font(11), fill=TEXT_DARK)
        thumb_size = 76
        for a_idx, path in enumerate(asset_paths[:3]):
            sprite = (
                Image.open(path).convert("RGBA").resize((thumb_size, thumb_size), Image.LANCZOS)
            )
            tx = 14 + a_idx * (thumb_size + 12)
            card.alpha_composite(sprite, (tx, 86))
        sheet.paste(card.convert("RGB"), (x0, y0))
    return sheet
