from typing import List

from voxel_engine.palette import BrandColors
from voxel_engine.scene import VoxelScene


def streak_flame_frames() -> List[VoxelScene]:
    heights = [7, 8, 9, 8]
    tip_shifts = [3, 4, 3, 2]
    frames: List[VoxelScene] = []
    for i, top_h in enumerate(heights):
        scene = VoxelScene(name=f"streak_flame_{i}")
        scene.add_box(1, 0, 1, 6, 2, 5, BrandColors.TERRACOTTA_DARK)
        scene.add_box(0, 2, 2, 8, 2, 3, BrandColors.TERRACOTTA)
        scene.add_box(1, 4, 2, 6, 2, 3, BrandColors.TERRACOTTA)
        scene.add_box(2, 6, 2, 4, max(1, top_h - 6), 2, BrandColors.TERRACOTTA)
        scene.add_box(2, 1, 5, 4, 3, 1, BrandColors.GOLD)
        scene.add_box(3, 4, 4, 2, max(2, top_h - 5), 1, BrandColors.GOLD)
        scene.add_box(tip_shifts[i], top_h, 2, 2, 2, 2, BrandColors.GOLD)
        if i % 2 == 1:
            scene.add_box(0 if i == 1 else 7, 5, 3, 1, 2, 1, BrandColors.GOLD)
            scene.add_box(tip_shifts[i], top_h + 3, 3, 1, 1, 1, BrandColors.TERRACOTTA)
        frames.append(scene)
    return frames


def mic_voice_frames() -> List[VoxelScene]:
    frames: List[VoxelScene] = []
    for i in range(4):
        scene = VoxelScene(name=f"mic_voice_{i}")
        scene.add_box(2, 0, 2, 4, 1, 4, BrandColors.INDIGO_DEEP)
        scene.add_box(3, 1, 3, 2, 3, 2, BrandColors.INDIGO_LEFT)
        scene.add_box(2, 4, 2, 4, 5, 4, BrandColors.CREAM)
        scene.add_box(3, 5, 5, 2, 3, 1, BrandColors.TERRACOTTA)
        if i >= 1:
            scene.add_box(0, 5, 3, 1, 2 + (i % 2), 2, BrandColors.GOLD)
            scene.add_box(7, 5, 3, 1, 2 + (i % 2), 2, BrandColors.GOLD)
        if i >= 2:
            scene.add_box(-1, 6, 3, 1, 2, 2, BrandColors.SAGE)
            scene.add_box(8, 6, 3, 1, 2, 2, BrandColors.SAGE)
        frames.append(scene)
    return frames


def speaker_sound_frames() -> List[VoxelScene]:
    frames: List[VoxelScene] = []
    for i in range(4):
        scene = VoxelScene(name=f"speaker_sound_{i}")
        scene.add_box(0, 2, 2, 3, 4, 4, BrandColors.INDIGO_DEEP)
        scene.add_box(3, 1, 1, 2, 6, 6, BrandColors.INDIGO_TOP)
        if i >= 1:
            scene.add_box(6, 3, 3, 1, 2, 2, BrandColors.GOLD)
        if i >= 2:
            scene.add_box(8, 2, 3, 1, 4, 2, BrandColors.TERRACOTTA)
        if i == 3:
            scene.add_box(10, 1, 3, 1, 6, 2, BrandColors.SAGE)
        frames.append(scene)
    return frames


def trophy_sparkle_frames() -> List[VoxelScene]:
    lifts = [0, 1, 2, 1]
    frames: List[VoxelScene] = []
    for i, dy in enumerate(lifts):
        scene = VoxelScene(name=f"trophy_sparkle_{i}")
        scene.add_box(2, 0, 2, 4, 2, 4, BrandColors.INDIGO_DEEP)
        scene.add_box(3, 2 + dy, 3, 2, 2, 2, BrandColors.GOLD_DARK)
        scene.add_box(1, 4 + dy, 2, 6, 4, 4, BrandColors.GOLD)
        scene.add_box(0, 5 + dy, 3, 1, 2, 2, BrandColors.GOLD_DARK)
        scene.add_box(7, 5 + dy, 3, 1, 2, 2, BrandColors.GOLD_DARK)
        if i in (1, 2):
            scene.add_box(3, 9 + dy, 3, 2, 2, 2, BrandColors.CREAM_LIGHT)
        frames.append(scene)
    return frames


def reward_chest_frames() -> List[VoxelScene]:
    lid_offsets = [0, 1, 2, 2]
    frames: List[VoxelScene] = []
    for i, lift in enumerate(lid_offsets):
        scene = VoxelScene(name=f"reward_chest_{i}")
        scene.add_box(1, 0, 1, 6, 3, 5, BrandColors.WOOD_WARM)
        scene.add_box(3, 1, 6, 2, 2, 1, BrandColors.GOLD)
        scene.add_box(1, 3 + lift, 1, 6, 2, 5, BrandColors.WOOD_DARK)
        scene.add_box(2, 4 + lift, 1, 4, 1, 5, BrandColors.GOLD_DARK)
        if i >= 2:
            scene.add_box(3, 4 + i - 2, 3, 2, 2, 2, BrandColors.GOLD)
        frames.append(scene)
    return frames
