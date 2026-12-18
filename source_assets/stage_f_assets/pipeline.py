import json
import shutil
from pathlib import Path
from typing import Dict, List, Tuple

from PIL import Image

from stage_f_assets.asset_manifest import refresh_manifest_sizes
from stage_f_assets.character_scenes import (
    avatar_cheer_frames,
    avatar_idle_frames,
    avatar_walk_frames,
    tutor_cheer_frames,
    tutor_idle_frames,
    tutor_talk_frames,
    tutor_think_frames,
)
from stage_f_assets.icon_scenes import (
    mic_voice_frames,
    reward_chest_frames,
    speaker_sound_frames,
    streak_flame_frames,
    trophy_sparkle_frames,
)
from stage_f_assets.stage_backdrop_2d import render_voxel_stage_background
from stage_f_assets.static_palette_remapper import remap_static_sprites
from stage_f_assets.world_3d_animated import build_all_animated_glb_specs
from stage_f_assets.world_3d_scenes import build_all_world_3d_scenes
from voxel_engine.camera import CHARACTER_CAMERA, ICON_CAMERA, WORLD_CAMERA, CameraConfig
from voxel_engine.glb_animation import export_animated_glb
from voxel_engine.glb_export import export_scene_to_glb, validate_glb
from voxel_engine.rasterizer import compute_shared_bounds, render_scene
from voxel_engine.scene import VoxelScene
from voxel_engine.sprite_sheet import (
    build_contact_sheet,
    compose_sprite_sheet,
    save_png_and_webp,
)

CHARACTER_FRAME_SIZE = 512
ICON_FRAME_SIZE = 128
PREVIEW_SMALL_SIZE = 48


def _render_sequence_sheet(
    scenes: List[VoxelScene],
    camera: CameraConfig,
    frame_size: int,
    png_path: Path,
    webp_path: Path,
) -> tuple[Image.Image, List[Image.Image], int, int]:
    bounds = compute_shared_bounds(scenes, camera)
    frames = [
        render_scene(scene, camera, canvas_size=frame_size, fixed_bounds=bounds)
        for scene in scenes
    ]
    sheet = compose_sprite_sheet(frames)
    png_size, webp_size = save_png_and_webp(sheet, png_path, webp_path)
    return sheet, frames, png_size, webp_size


def run_stage_f_pipeline(repo_root: Path) -> Dict[str, object]:
    assets_root = repo_root / "assets"
    app_assets_root = repo_root / "app" / "assets"
    sprites_dir = assets_root / "sprites"
    models_dir = assets_root / "models_3d"

    char_specs: List[Tuple[str, List[VoxelScene], int, bool]] = [
        ("tutor_idle_sheet", tutor_idle_frames(), 4, True),
        ("tutor_talk_sheet", tutor_talk_frames(), 8, True),
        ("tutor_cheer_sheet", tutor_cheer_frames(), 8, False),
        ("tutor_think_sheet", tutor_think_frames(), 4, True),
        ("avatar_idle_sheet", avatar_idle_frames(), 4, True),
        ("avatar_walk_sheet", avatar_walk_frames(), 6, True),
        ("avatar_cheer_sheet", avatar_cheer_frames(), 8, False),
    ]

    icon_specs: List[Tuple[str, List[VoxelScene], int, bool]] = [
        ("ui_icon_streak_flame_sheet", streak_flame_frames(), 6, True),
        ("ui_icon_mic_voice_sheet", mic_voice_frames(), 6, True),
        ("ui_icon_speaker_sound_sheet", speaker_sound_frames(), 6, True),
        ("ui_icon_trophy_sparkle_sheet", trophy_sparkle_frames(), 5, True),
        ("ui_icon_voxel_chest_sheet", reward_chest_frames(), 6, False),
    ]

    manifest_entries: List[Dict[str, object]] = []
    sprite_cells: List[Tuple[str, Image.Image]] = []

    for name, scenes, fps, loop in char_specs:
        png_path = sprites_dir / "characters" / f"{name}.png"
        webp_path = sprites_dir / "characters" / f"{name}.webp"
        sheet, frames, png_b, webp_b = _render_sequence_sheet(
            scenes,
            CHARACTER_CAMERA,
            CHARACTER_FRAME_SIZE,
            png_path,
            webp_path,
        )
        runtime_copy = app_assets_root / "sprites" / "characters" / f"{name}.webp"
        runtime_copy.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(webp_path, runtime_copy)

        sprite_cells.append((f"{name} (frame 0)", frames[0]))
        sprite_cells.append((f"{name} (frame 2)", frames[2]))
        manifest_entries.append(
            {
                "id": f"sprite.character.{name}",
                "frame_count": len(frames),
                "frame_width": CHARACTER_FRAME_SIZE,
                "frame_height": CHARACTER_FRAME_SIZE,
                "sheet_width": sheet.width,
                "sheet_height": sheet.height,
                "fps": fps,
                "loop": loop,
                "runtime_webp": f"assets/sprites/characters/{name}.webp",
                "master_png": f"assets/sprites/characters/{name}.png",
                "png_bytes": png_b,
                "webp_bytes": webp_b,
            }
        )

    for name, scenes, fps, loop in icon_specs:
        png_path = sprites_dir / "icons" / f"{name}.png"
        webp_path = sprites_dir / "icons" / f"{name}.webp"
        sheet, frames, png_b, webp_b = _render_sequence_sheet(
            scenes,
            ICON_CAMERA,
            ICON_FRAME_SIZE,
            png_path,
            webp_path,
        )
        runtime_copy = app_assets_root / "sprites" / "icons" / f"{name}.webp"
        runtime_copy.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(webp_path, runtime_copy)

        small = frames[2].resize(
            (PREVIEW_SMALL_SIZE, PREVIEW_SMALL_SIZE),
            Image.Resampling.LANCZOS,
        )
        sprite_cells.append((f"{name} (f2)", frames[2]))
        sprite_cells.append((f"{name} ({PREVIEW_SMALL_SIZE}px)", small))
        manifest_entries.append(
            {
                "id": f"sprite.icon.{name}",
                "frame_count": len(frames),
                "frame_width": ICON_FRAME_SIZE,
                "frame_height": ICON_FRAME_SIZE,
                "sheet_width": sheet.width,
                "sheet_height": sheet.height,
                "fps": fps,
                "loop": loop,
                "runtime_webp": f"assets/sprites/icons/{name}.webp",
                "master_png": f"assets/sprites/icons/{name}.png",
                "png_bytes": png_b,
                "webp_bytes": webp_b,
            }
        )

    sprite_sheet_preview = sprites_dir / "stage_f_sprites_contact_sheet.png"
    build_contact_sheet(sprite_cells, sprite_sheet_preview, columns=4, thumb_size=180)

    anim_manifest = {"version": 1, "sprites": manifest_entries}
    anim_manifest_path = sprites_dir / "sprite_animation_manifest.json"
    anim_manifest_path.write_text(json.dumps(anim_manifest, indent=2), encoding="utf-8")
    shutil.copy2(
        anim_manifest_path,
        app_assets_root / "sprites" / "sprite_animation_manifest.json",
    )

    animated_specs = {spec.name: spec for spec in build_all_animated_glb_specs()}
    world_scenes = build_all_world_3d_scenes()
    model_cells: List[Tuple[str, Image.Image]] = []
    model_entries: List[Dict[str, object]] = []

    for scene in world_scenes:
        glb_path = models_dir / f"{scene.name}.glb"
        if scene.name in animated_specs:
            spec = animated_specs[scene.name]
            tris, clip_names = export_animated_glb(spec, glb_path)
            node_count = len(spec.parts)
        else:
            tris = export_scene_to_glb(scene, glb_path)
            clip_names = []
            node_count = 1
        validate_glb(glb_path)

        app_glb = app_assets_root / "models_3d" / f"{scene.name}.glb"
        app_glb.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(glb_path, app_glb)

        preview_img = render_scene(scene, WORLD_CAMERA, canvas_size=256)
        label_suffix = f"{tris}t, {len(clip_names)}a" if clip_names else f"{tris}t"
        model_cells.append((f"{scene.name} ({label_suffix})", preview_img))
        model_entries.append(
            {
                "id": f"model3d.{scene.name}",
                "path": f"assets/models_3d/{scene.name}.glb",
                "triangles": tris,
                "nodes": node_count,
                "animations": clip_names,
                "size_bytes": glb_path.stat().st_size,
            }
        )

    world_sheet_path = models_dir / "voxel_3d_assets_contact_sheet.png"
    build_contact_sheet(model_cells, world_sheet_path, columns=4, thumb_size=210)

    models_manifest = {"version": 1, "engine": "flutter_scene", "models": model_entries}
    models_manifest_path = models_dir / "models_3d_manifest.json"
    models_manifest_path.write_text(json.dumps(models_manifest, indent=2), encoding="utf-8")
    shutil.copy2(models_manifest_path, app_assets_root / "models_3d" / "models_3d_manifest.json")

    bg_png = assets_root / "world" / "backgrounds" / "voxel_stage_bg.png"
    bg_webp = assets_root / "world" / "backgrounds" / "voxel_stage_bg.webp"
    render_voxel_stage_background(bg_png, bg_webp)
    app_bg_webp = app_assets_root / "world" / "backgrounds" / "voxel_stage_bg.webp"
    app_bg_webp.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(bg_webp, app_bg_webp)

    remapped_static = remap_static_sprites(repo_root)
    refreshed_entries = refresh_manifest_sizes(repo_root)

    return {
        "sprite_sheets": len(manifest_entries),
        "models_3d": len(model_entries),
        "remapped_static_sprites": len(remapped_static),
        "manifest_entries_refreshed": refreshed_entries,
        "stage_background": str(bg_webp),
        "sprite_contact_sheet": str(sprite_sheet_preview),
        "models_contact_sheet": str(world_sheet_path),
    }
