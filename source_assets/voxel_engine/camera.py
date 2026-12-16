import math
from dataclasses import dataclass
from typing import Tuple


@dataclass(frozen=True)
class CameraConfig:
    yaw_deg: float
    pitch_deg: float
    scale: float


CHARACTER_CAMERA = CameraConfig(yaw_deg=18.0, pitch_deg=14.0, scale=18.0)
ICON_CAMERA = CameraConfig(yaw_deg=18.0, pitch_deg=16.0, scale=22.0)
WORLD_CAMERA = CameraConfig(yaw_deg=45.0, pitch_deg=32.0, scale=20.0)


def project_point(
    x: float,
    y: float,
    z: float,
    camera: CameraConfig,
) -> Tuple[float, float, float]:
    yaw = math.radians(camera.yaw_deg)
    pitch = math.radians(camera.pitch_deg)
    cos_y, sin_y = math.cos(yaw), math.sin(yaw)
    cos_p, sin_p = math.cos(pitch), math.sin(pitch)

    xr = x * cos_y + z * sin_y
    zr = -x * sin_y + z * cos_y
    yr = y * cos_p - zr * sin_p
    depth = y * sin_p + zr * cos_p

    return xr * camera.scale, -yr * camera.scale, depth
