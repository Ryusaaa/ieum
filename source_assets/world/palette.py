from dataclasses import dataclass

from voxel_engine.camera import CameraAngles
from voxel_engine.scene import Material, Palette, VoxelScene

WORLD_ANGLES = CameraAngles(yaw_degrees=45, pitch_degrees=32)
WORLD_EXPORT_SIZE = 512

WORLD_PALETTE: Palette = {
    "cream": Material("#FBF1D8", "#F2DDB4", "#D8B47E"),
    "sand": Material("#E6C98F", "#D8B47E", "#B88C58"),
    "indigo": Material("#4C5EA8", "#33438A", "#222F66"),
    "indigo_dark": Material("#33438A", "#26346E", "#1A2450"),
    "gold": Material("#F7D46E", "#D9A52F", "#A97B18"),
    "terra": Material("#E4694A", "#C24E32", "#9A3A24"),
    "sage": Material("#9CC08F", "#7FA37A", "#5F8259"),
    "slate": Material("#64708A", "#4B556B", "#353D4F"),
    "white": Material("#FFFFFF", "#EEF0F6", "#D9DCE6"),
}


@dataclass(frozen=True)
class WorldObject:
    key: str
    category: str
    title: str
    scene: VoxelScene
