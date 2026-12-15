import math
from dataclasses import dataclass

from voxel_engine.scene import Voxel, VoxelScene

Point3 = tuple[float, float, float]
ScreenPoint = tuple[float, float]

CUBE_CORNER_OFFSETS = [(dx, dy, dz) for dx in (0, 1) for dy in (0, 1) for dz in (0, 1)]


@dataclass(frozen=True)
class CameraAngles:
    yaw_degrees: float
    pitch_degrees: float


def scene_center(scene: VoxelScene) -> Point3:
    xs, ys, zs = zip(*scene, strict=True)
    return (
        (min(xs) + max(xs) + 1) / 2,
        (min(ys) + max(ys) + 1) / 2,
        (min(zs) + max(zs) + 1) / 2,
    )


class OrthographicCamera:
    def __init__(
        self,
        scene: VoxelScene,
        angles: CameraAngles,
        canvas_size: int,
        render_extent: int,
    ) -> None:
        self.yaw = math.radians(angles.yaw_degrees)
        self.pitch = math.radians(angles.pitch_degrees)
        self.canvas_size = canvas_size
        self.center = scene_center(scene)
        self.floor_z = min(z for _, _, z in scene)
        self._fit_to_extent(scene, render_extent)

    def _fit_to_extent(self, scene: VoxelScene, render_extent: int) -> None:
        corners = [
            self.project((x + dx, y + dy, z + dz))
            for (x, y, z) in scene
            for dx, dy, dz in CUBE_CORNER_OFFSETS
        ]
        screen_x = [corner[0] for corner in corners]
        screen_up = [corner[1] for corner in corners]
        width = max(screen_x) - min(screen_x)
        height = max(screen_up) - min(screen_up)
        self.scale = render_extent / max(width, height)
        self.middle_x = (max(screen_x) + min(screen_x)) / 2
        self.middle_up = (max(screen_up) + min(screen_up)) / 2

    def project(self, point: Point3) -> Point3:
        x = point[0] - self.center[0]
        y = point[1] - self.center[1]
        z = point[2] - self.center[2]
        cos_yaw, sin_yaw = math.cos(self.yaw), math.sin(self.yaw)
        cos_pitch, sin_pitch = math.cos(self.pitch), math.sin(self.pitch)
        rotated_x = x * cos_yaw - y * sin_yaw
        rotated_y = x * sin_yaw + y * cos_yaw
        screen_up = z * cos_pitch + rotated_y * sin_pitch
        depth = rotated_y * cos_pitch - z * sin_pitch
        return rotated_x, screen_up, depth

    def to_pixel(self, point: Point3) -> ScreenPoint:
        screen_x, screen_up, _ = self.project(point)
        half_canvas = self.canvas_size / 2
        return (
            half_canvas + (screen_x - self.middle_x) * self.scale,
            half_canvas - (screen_up - self.middle_up) * self.scale,
        )

    def rotate_normal(self, normal: Voxel) -> Point3:
        cos_yaw, sin_yaw = math.cos(self.yaw), math.sin(self.yaw)
        return (
            normal[0] * cos_yaw - normal[1] * sin_yaw,
            normal[0] * sin_yaw + normal[1] * cos_yaw,
            normal[2],
        )

    def faces_viewer(self, normal: Voxel, tolerance: float) -> bool:
        _, rotated_y, z = self.rotate_normal(normal)
        return rotated_y * math.cos(self.pitch) - z * math.sin(self.pitch) < -tolerance
