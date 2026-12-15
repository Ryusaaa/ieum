from PIL import Image

from voxel_engine.camera import CameraAngles, OrthographicCamera
from voxel_engine.rasterizer import render_voxels
from voxel_engine.render_settings import RenderSettings, ShadowSettings
from voxel_engine.scene import Palette, VoxelScene
from voxel_engine.shadow import render_cast_shadow


def render_scene_layers(
    scene: VoxelScene,
    palette: Palette,
    angles: CameraAngles,
    render_settings: RenderSettings,
    shadow_settings: ShadowSettings,
) -> tuple[Image.Image, Image.Image]:
    camera = OrthographicCamera(
        scene, angles, render_settings.canvas_size, render_settings.render_extent
    )
    object_layer = render_voxels(scene, palette, camera, render_settings)
    shadow_layer = render_cast_shadow(scene, camera, shadow_settings)
    return object_layer, shadow_layer
