from pathlib import Path

from stage_f_assets.menu_icon_scenes import build_r3_menu_icon_scenes
from voxel_engine.camera import ICON_CAMERA
from voxel_engine.rasterizer import render_scene


def test_r3_menu_icon_scenes_are_non_empty() -> None:
    scenes = build_r3_menu_icon_scenes()
    assert len(scenes) == 10
    for name, scene in scenes.items():
        assert len(scene.boxes) >= 4, name


def test_r3_menu_icons_render_128_rgba_with_alpha_content() -> None:
    scenes = build_r3_menu_icon_scenes()
    for name, scene in scenes.items():
        img = render_scene(scene, ICON_CAMERA, canvas_size=128)
        assert img.size == (128, 128)
        assert img.mode == "RGBA"
        alpha_extrema = img.getchannel("A").getextrema()
        assert alpha_extrema[1] > 200, name
