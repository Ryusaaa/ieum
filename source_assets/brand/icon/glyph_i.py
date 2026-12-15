from dataclasses import dataclass

from voxel_engine.scene import VoxelScene, fill_box

RING_PATTERN = [
    "...XXXX...",
    ".XXXXXXXX.",
    "XXX....XXX",
    "XX......XX",
    "XX......XX",
    "XX......XX",
    "XX......XX",
    "XXX....XXX",
    ".XXXXXXXX.",
    "...XXXX...",
]
RING_CELL = "X"
RING_WIDTH = len(RING_PATTERN[0])
RING_HEIGHT = len(RING_PATTERN)
BAR_WIDTH = 2
PLATE_Z = -1


@dataclass(frozen=True)
class GlyphProportions:
    depth: int
    gap: int
    bar_height: int = 12
    ring_lift: int = 1
    plate_margin: int = 1


@dataclass(frozen=True)
class GlyphMaterials:
    ring: str
    bar: str
    plate: str


def add_ring(scene: VoxelScene, proportions: GlyphProportions, material: str) -> None:
    for row_index, row in enumerate(RING_PATTERN):
        z = proportions.ring_lift + (RING_HEIGHT - 1 - row_index)
        for x, cell in enumerate(row):
            if cell == RING_CELL:
                fill_box(
                    scene, material, range(x, x + 1), range(proportions.depth), range(z, z + 1)
                )


def add_plate(scene: VoxelScene, proportions: GlyphProportions, material: str, right: int) -> None:
    margin = proportions.plate_margin
    fill_box(
        scene,
        material,
        range(-margin, right + margin),
        range(-margin, proportions.depth + margin),
        range(PLATE_Z, PLATE_Z + 1),
    )


def build_glyph_i(
    scene: VoxelScene, proportions: GlyphProportions, materials: GlyphMaterials
) -> int:
    add_ring(scene, proportions, materials.ring)
    bar_x = RING_WIDTH + proportions.gap
    bar_columns = range(bar_x, bar_x + BAR_WIDTH)
    fill_box(
        scene, materials.bar, bar_columns, range(proportions.depth), range(proportions.bar_height)
    )
    add_plate(scene, proportions, materials.plate, bar_x + BAR_WIDTH)
    return bar_x
