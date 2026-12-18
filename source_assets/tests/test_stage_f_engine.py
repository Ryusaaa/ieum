import sys
from pathlib import Path

import numpy as np
from PIL import Image

SOURCE_ROOT = Path(__file__).resolve().parents[1]
if str(SOURCE_ROOT) not in sys.path:
    sys.path.insert(0, str(SOURCE_ROOT))

from stage_f_assets.character_scenes import (
    avatar_cheer_frames,
    avatar_idle_frames,
    avatar_walk_frames,
    tutor_cheer_frames,
    tutor_idle_frames,
    tutor_talk_frames,
)
from stage_f_assets.icon_scenes import streak_flame_frames
from stage_f_assets.stage_backdrop_2d import render_voxel_stage_background
from stage_f_assets.static_palette_remapper import (
    expanded_anchor_arrays,
    remap_colors,
    remap_image,
)
from sync_design_tokens import DART_OUTPUT_PATH, load_design_tokens, render_dart_tokens
from stage_f_assets.world_3d_animated import build_all_animated_glb_specs
from stage_f_assets.world_3d_scenes import build_all_world_3d_scenes, build_room_floor_tile
from voxel_engine.camera import CHARACTER_CAMERA, WORLD_CAMERA, project_point
from voxel_engine.glb_animation import export_animated_glb
from voxel_engine.glb_export import export_scene_to_glb, validate_glb
from voxel_engine.palette import BrandColors, parse_hex_rgb
from voxel_engine.rasterizer import render_scene
from voxel_engine.scene import VoxelScene
from voxel_engine.sprite_sheet import compose_sprite_sheet


def test_camera_projection_is_deterministic() -> None:
    p1 = project_point(2.0, 3.0, 4.0, CHARACTER_CAMERA)
    p2 = project_point(2.0, 3.0, 4.0, CHARACTER_CAMERA)
    assert p1 == p2
    assert project_point(1.0, 0.0, 0.0, WORLD_CAMERA)[2] != 0.0


def test_adjacent_voxel_face_culling_prevents_internal_z_fighting(tmp_path: Path) -> None:
    single = VoxelScene(name="single")
    single.add_box(0, 0, 0, 1, 1, 1, BrandColors.CREAM)
    single_tris = export_scene_to_glb(single, tmp_path / "single.glb")
    assert single_tris == 12

    pair = VoxelScene(name="pair")
    pair.add_box(0, 0, 0, 1, 1, 1, BrandColors.CREAM)
    pair.add_box(1, 0, 0, 1, 1, 1, BrandColors.INDIGO_DEEP)
    pair_tris = export_scene_to_glb(pair, tmp_path / "pair.glb")
    assert pair_tris == 20


def test_glb_export_writes_valid_flutter_scene_binary(tmp_path: Path) -> None:
    tile = build_room_floor_tile()
    glb_file = tmp_path / "tile.glb"
    tris = export_scene_to_glb(tile, glb_file)
    assert tris > 0

    doc = validate_glb(glb_file)
    assert doc["asset"]["version"] == "2.0"
    pos_accessor = doc["accessors"][0]
    assert pos_accessor["min"][1] == 0.0
    assert doc["materials"][0]["doubleSided"] is False


def test_sprite_sheet_dimensions_and_transparent_background() -> None:
    tutor_frames = [
        render_scene(scene, CHARACTER_CAMERA, canvas_size=512)
        for scene in tutor_talk_frames()
    ]
    sheet = compose_sprite_sheet(tutor_frames)
    assert sheet.size == (2048, 512)
    assert sheet.getpixel((0, 0))[3] == 0

    flame_frames = [
        render_scene(scene, CHARACTER_CAMERA, canvas_size=128)
        for scene in streak_flame_frames()
    ]
    icon_sheet = compose_sprite_sheet(flame_frames)
    assert icon_sheet.size == (512, 128)
    for frame in flame_frames:
        assert frame.getpixel((0, 0))[3] == 0
        arr = np.asarray(frame)
        gold_mask = (
            (arr[:, :, 3] > 200)
            & (arr[:, :, 0] > 210)
            & (arr[:, :, 1] > 150)
            & (arr[:, :, 2] < 120)
        )
        assert int(np.count_nonzero(gold_mask)) > 30


def test_avatar_eyes_and_expression_are_not_occluded() -> None:
    avatar_3d = next(
        scene for scene in build_all_world_3d_scenes() if scene.name == "voxel_avatar_learner"
    )
    img_3d = render_scene(avatar_3d, WORLD_CAMERA, canvas_size=256)
    arr = np.asarray(img_3d)
    face_band = arr[65:125, :, :]
    dark_eyes = (
        (face_band[:, :, 3] > 220)
        & (face_band[:, :, 0] < 55)
        & (face_band[:, :, 1] < 55)
        & (face_band[:, :, 2] < 80)
    )
    assert int(np.count_nonzero(dark_eyes[:, :128])) > 25
    assert int(np.count_nonzero(dark_eyes[:, 128:])) > 25

    for frame in avatar_idle_frames():
        rendered = render_scene(frame, CHARACTER_CAMERA, canvas_size=128)
        f_arr = np.asarray(rendered)
        smile_band = f_arr[40:64, :, :]
        ink = (
            (smile_band[:, :, 3] > 220)
            & (smile_band[:, :, 0] < 55)
            & (smile_band[:, :, 1] < 55)
            & (smile_band[:, :, 2] < 80)
        )
        assert int(np.count_nonzero(ink)) > 20


def test_character_poses_have_single_connected_body_component() -> None:
    sequences = (
        avatar_idle_frames()
        + avatar_walk_frames()
        + avatar_cheer_frames()
        + tutor_idle_frames()
        + tutor_talk_frames()
        + tutor_cheer_frames()
    )
    neighbors = ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))
    for scene in sequences:
        cells = set(scene.expand_voxels().keys())
        start = next(iter(cells))
        visited = {start}
        stack = [start]
        while stack:
            cx, cy, cz = stack.pop()
            for dx, dy, dz in neighbors:
                nxt = (cx + dx, cy + dy, cz + dz)
                if nxt in cells and nxt not in visited:
                    visited.add(nxt)
                    stack.append(nxt)
        assert visited == cells, f"Disconnected voxels in {scene.name}"


def test_animated_glb_models_have_valid_nodes_and_keyframes(tmp_path: Path) -> None:
    specs = build_all_animated_glb_specs()
    assert len(specs) == 13
    clips_by_name = {}
    for spec in specs:
        glb_path = tmp_path / f"{spec.name}.glb"
        tris, clip_names = export_animated_glb(spec, glb_path)
        assert tris > 0
        assert len(clip_names) >= 1
        clips_by_name[spec.name] = clip_names

        doc = validate_glb(glb_path)
        assert len(doc["nodes"]) == len(spec.parts)
        assert all(node["name"] != "root" for node in doc["nodes"])
        accessors = doc["accessors"]
        for anim in doc["animations"]:
            assert len(anim["channels"]) > 0
            for sampler in anim["samplers"]:
                time_acc = accessors[sampler["input"]]
                assert time_acc["type"] == "SCALAR"
                assert "min" in time_acc and "max" in time_acc
                assert time_acc["min"][0] == 0.0
                out_acc = accessors[sampler["output"]]
                assert out_acc["count"] == time_acc["count"]
                assert out_acc["type"] in ("VEC3", "VEC4")

    assert clips_by_name["voxel_avatar_learner"] == ["idle", "walk", "cheer"]
    assert clips_by_name["voxel_tutor_ieum"] == ["idle", "walk", "cheer", "talk", "think"]
    assert clips_by_name["voxel_sky_clouds"] == ["drift"]


def test_voxel_stage_background_exports_png_and_webp(tmp_path: Path) -> None:
    png_out = tmp_path / "voxel_stage_bg.png"
    webp_out = tmp_path / "voxel_stage_bg.webp"
    png_b, webp_b = render_voxel_stage_background(png_out, webp_out)
    assert png_b > 1000
    assert webp_b > 500


def test_brand_colors_follow_design_tokens_json() -> None:
    tokens = load_design_tokens()
    materials = tokens["voxel_materials"]
    assert BrandColors.CREAM == parse_hex_rgb(materials["cream"])
    assert BrandColors.INDIGO_DEEP == parse_hex_rgb(materials["indigo_deep"])
    assert BrandColors.TERRACOTTA == parse_hex_rgb(materials["terracotta"])
    assert BrandColors.GOLD == parse_hex_rgb(materials["gold"])
    assert BrandColors.SAGE_DARK == parse_hex_rgb(materials["sage_dark"])
    assert BrandColors.INK == parse_hex_rgb(tokens["colors"]["ink"])
    assert BrandColors.NIGHT == parse_hex_rgb(tokens["colors"]["night"])


def test_generated_dart_tokens_match_design_tokens_json() -> None:
    expected = render_dart_tokens(load_design_tokens())
    actual = DART_OUTPUT_PATH.read_text(encoding="utf-8").replace("\r\n", "\n")
    assert actual == expected


def test_static_remapper_moves_legacy_anchor_onto_muted_token() -> None:
    legacy, muted = expanded_anchor_arrays()
    remapped = remap_colors(legacy, legacy, muted)
    assert np.abs(remapped.astype(int) - np.rint(muted).astype(int)).max() <= 1


def test_static_remapper_preserves_alpha_channel() -> None:
    legacy, muted = expanded_anchor_arrays()
    pixels = np.zeros((4, 4, 4), dtype=np.uint8)
    pixels[:2, :, :3] = (233, 196, 106)
    pixels[:, :, 3] = np.arange(16, dtype=np.uint8).reshape(4, 4) * 16
    remapped = np.array(remap_image(Image.fromarray(pixels, mode="RGBA"), legacy, muted))
    assert np.array_equal(remapped[:, :, 3], pixels[:, :, 3])
    assert tuple(remapped[0, 0, :3]) == BrandColors.GOLD
