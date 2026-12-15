from dataclasses import dataclass

from voxel_engine.color import RGB


@dataclass(frozen=True)
class RenderSettings:
    canvas_size: int = 3200
    render_extent: int = 2800
    edge_width_ratio: float = 0.028
    min_edge_width: int = 2
    edge_darkening: float = 0.80


@dataclass(frozen=True)
class ShadowSettings:
    screen_direction: tuple[float, float] = (0.8, -0.5)
    length_per_height: float = 0.35
    sample_steps: int = 8
    blur_ratio: float = 0.5
    opacity: float = 0.20
    rgb: RGB = (20, 20, 40)
