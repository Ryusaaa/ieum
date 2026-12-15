from PIL import Image, ImageDraw

from brand.icon.contact_sheet import label_font
from characters.avatar.assembly import AvatarConfig, assemble_avatar
from characters.avatar.layers import (
    build_accessory_layer_scenes,
    build_base_layer_scene,
    build_expression_layer_scene,
    build_hair_layer_scene,
    build_outfit_layer_scene,
)
from characters.avatar.palette import BASE_CHARACTER_PALETTE
from voxel_engine.camera import CameraAngles, OrthographicCamera
from voxel_engine.rasterizer import render_masked_voxels, render_voxels
from voxel_engine.render_settings import RenderSettings, ShadowSettings
from voxel_engine.scene import VoxelScene
from voxel_engine.shadow import render_cast_shadow

CHARACTER_ANGLES = CameraAngles(yaw_degrees=18, pitch_degrees=14)
CHARACTER_EXPORT_SIZE = 512
CANONICAL_BOUNDS: VoxelScene = {(-1, -1, 0): "cream", (6, 6, 18): "cream"}
CHARACTER_RENDER_SETTINGS = RenderSettings(canvas_size=1200, render_extent=960)
DETAIL_SCALE = 0.5
CELL_SIZE = 220
CELL_PADDING = 20
HEADER_HEIGHT = 74
LABEL_HEIGHT = 28
SHEET_BACKGROUND = "#E9E9EC"
CARD_BACKGROUND = (244, 244, 246, 255)
PRIMARY_TEXT = "#1C1C22"
SECONDARY_TEXT = "#55555E"
TRANSPARENT_CANVAS = (0, 0, 0, 0)


def character_camera() -> OrthographicCamera:
    return OrthographicCamera(
        CANONICAL_BOUNDS,
        CHARACTER_ANGLES,
        CHARACTER_RENDER_SETTINGS.canvas_size,
        CHARACTER_RENDER_SETTINGS.render_extent,
    )


def export_sized(image: Image.Image) -> Image.Image:
    return image.resize((CHARACTER_EXPORT_SIZE, CHARACTER_EXPORT_SIZE), Image.LANCZOS)


def render_character(config: AvatarConfig) -> Image.Image:
    body_scene, detail_scene = assemble_avatar(config)
    camera = character_camera()
    shadow = render_cast_shadow(body_scene, camera, ShadowSettings())
    body = render_voxels(body_scene, BASE_CHARACTER_PALETTE, camera, CHARACTER_RENDER_SETTINGS)
    details = render_voxels(
        detail_scene, BASE_CHARACTER_PALETTE, camera, CHARACTER_RENDER_SETTINGS, DETAIL_SCALE
    )
    combined = Image.new("RGBA", body.size, TRANSPARENT_CANVAS)
    combined.alpha_composite(shadow)
    combined.alpha_composite(body)
    combined.alpha_composite(details)
    return export_sized(combined)


def render_base_layer(skin: str = "skin_warm") -> Image.Image:
    base_scene = build_base_layer_scene(skin)
    camera = character_camera()
    shadow = render_cast_shadow(base_scene, camera, ShadowSettings())
    body = render_voxels(base_scene, BASE_CHARACTER_PALETTE, camera, CHARACTER_RENDER_SETTINGS)
    combined = Image.new("RGBA", body.size, TRANSPARENT_CANVAS)
    combined.alpha_composite(shadow)
    combined.alpha_composite(body)
    return export_sized(combined)


def render_outfit_layer(outfit: str) -> Image.Image:
    base_scene = build_base_layer_scene()
    outfit_scene = build_outfit_layer_scene(outfit)
    camera = character_camera()
    layer = render_masked_voxels(
        outfit_scene, base_scene, BASE_CHARACTER_PALETTE, camera, CHARACTER_RENDER_SETTINGS
    )
    return export_sized(layer)


def render_expression_layer(expression: str) -> Image.Image:
    detail_scene = build_expression_layer_scene(expression)
    camera = character_camera()
    layer = render_voxels(
        detail_scene, BASE_CHARACTER_PALETTE, camera, CHARACTER_RENDER_SETTINGS, DETAIL_SCALE
    )
    return export_sized(layer)


def render_hair_layer(hair: str, hair_color: str = "hair_ink") -> Image.Image:
    base_scene = build_base_layer_scene()
    hair_scene = build_hair_layer_scene(hair, hair_color)
    camera = character_camera()
    layer = render_masked_voxels(
        hair_scene, base_scene, BASE_CHARACTER_PALETTE, camera, CHARACTER_RENDER_SETTINGS
    )
    return export_sized(layer)


def render_accessory_layer(accessory: str) -> Image.Image:
    base_scene = build_base_layer_scene()
    body_scene, detail_scene = build_accessory_layer_scenes(accessory)
    camera = character_camera()
    combined = Image.new(
        "RGBA",
        (CHARACTER_RENDER_SETTINGS.canvas_size, CHARACTER_RENDER_SETTINGS.canvas_size),
        TRANSPARENT_CANVAS,
    )
    if body_scene:
        combined.alpha_composite(
            render_masked_voxels(
                body_scene, base_scene, BASE_CHARACTER_PALETTE, camera, CHARACTER_RENDER_SETTINGS
            )
        )
    if detail_scene:
        combined.alpha_composite(
            render_voxels(
                detail_scene,
                BASE_CHARACTER_PALETTE,
                camera,
                CHARACTER_RENDER_SETTINGS,
                DETAIL_SCALE,
            )
        )
    return export_sized(combined)


def composite_layers(layers: list[Image.Image]) -> Image.Image:
    canvas = Image.new("RGBA", (CHARACTER_EXPORT_SIZE, CHARACTER_EXPORT_SIZE), TRANSPARENT_CANVAS)
    for layer in layers:
        canvas.alpha_composite(layer)
    return canvas


def build_grid_sheet(
    title: str,
    subtitle: str,
    rows: list[tuple[str, list[tuple[str, Image.Image]]]],
) -> Image.Image:
    max_cols = max(len(items) for _, items in rows)
    width = CELL_PADDING + max_cols * (CELL_SIZE + CELL_PADDING)
    row_height = LABEL_HEIGHT + CELL_SIZE + CELL_PADDING + 30
    height = HEADER_HEIGHT + len(rows) * row_height + CELL_PADDING
    sheet = Image.new("RGB", (width, height), SHEET_BACKGROUND)
    draw = ImageDraw.Draw(sheet)
    draw.text((CELL_PADDING, 14), title, font=label_font(22, True), fill=PRIMARY_TEXT)
    draw.text((CELL_PADDING, 44), subtitle, font=label_font(14), fill=SECONDARY_TEXT)
    for row_index, (row_title, items) in enumerate(rows):
        y0 = HEADER_HEIGHT + row_index * row_height
        draw.text((CELL_PADDING, y0), row_title, font=label_font(16, True), fill=PRIMARY_TEXT)
        for col_index, (item_label, sprite) in enumerate(items):
            x = CELL_PADDING + col_index * (CELL_SIZE + CELL_PADDING)
            y_label = y0 + 24
            draw.text((x, y_label), item_label, font=label_font(12), fill=SECONDARY_TEXT)
            card = Image.new("RGBA", (CELL_SIZE, CELL_SIZE), CARD_BACKGROUND)
            if sprite.width < CELL_SIZE and sprite.height < CELL_SIZE:
                offset = ((CELL_SIZE - sprite.width) // 2, (CELL_SIZE - sprite.height) // 2)
                card.alpha_composite(sprite, offset)
            else:
                fitted = sprite.resize((CELL_SIZE, CELL_SIZE), Image.LANCZOS)
                card.alpha_composite(fitted)
            sheet.paste(card.convert("RGB"), (x, y_label + LABEL_HEIGHT))
    return sheet
