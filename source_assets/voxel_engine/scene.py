from dataclasses import dataclass

Voxel = tuple[int, int, int]
VoxelScene = dict[Voxel, str]


@dataclass(frozen=True)
class Material:
    top: str
    left: str
    right: str


Palette = dict[str, Material]


def fill_box(
    scene: VoxelScene,
    material: str,
    x_range: range,
    y_range: range,
    z_range: range,
) -> None:
    for z in z_range:
        for x in x_range:
            for y in y_range:
                scene[(x, y, z)] = material
