from dataclasses import dataclass, field
from typing import Dict, List, Tuple

from voxel_engine.palette import RgbColor

GridCoord = Tuple[int, int, int]


@dataclass(frozen=True)
class VoxelBox:
    x: int
    y: int
    z: int
    w: int
    h: int
    d: int
    color: RgbColor


@dataclass
class VoxelScene:
    name: str
    boxes: List[VoxelBox] = field(default_factory=list)
    half_boxes: List[VoxelBox] = field(default_factory=list)

    def add_box(
        self,
        x: int,
        y: int,
        z: int,
        w: int,
        h: int,
        d: int,
        color: RgbColor,
    ) -> None:
        self.boxes.append(VoxelBox(x=x, y=y, z=z, w=w, h=h, d=d, color=color))

    def add_half_box(
        self,
        x: int,
        y: int,
        z: int,
        w: int,
        h: int,
        d: int,
        color: RgbColor,
    ) -> None:
        self.half_boxes.append(VoxelBox(x=x, y=y, z=z, w=w, h=h, d=d, color=color))

    def expand_voxels(self) -> Dict[GridCoord, RgbColor]:
        cells: Dict[GridCoord, RgbColor] = {}
        for box in self.boxes:
            for dx in range(box.w):
                for dy in range(box.h):
                    for dz in range(box.d):
                        cells[(box.x + dx, box.y + dy, box.z + dz)] = box.color
        return cells

    def expand_half_only(self) -> Dict[GridCoord, RgbColor]:
        cells: Dict[GridCoord, RgbColor] = {}
        for box in self.half_boxes:
            for dx in range(box.w):
                for dy in range(box.h):
                    for dz in range(box.d):
                        cells[(box.x + dx, box.y + dy, box.z + dz)] = box.color
        return cells

    def expand_half_voxels(self) -> Dict[GridCoord, RgbColor]:
        cells: Dict[GridCoord, RgbColor] = {}
        for (x, y, z), color in self.expand_voxels().items():
            for dx in (0, 1):
                for dy in (0, 1):
                    for dz in (0, 1):
                        cells[(x * 2 + dx, y * 2 + dy, z * 2 + dz)] = color
        for coord, color in self.expand_half_only().items():
            cells[coord] = color
        return cells
