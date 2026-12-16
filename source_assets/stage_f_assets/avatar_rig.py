from dataclasses import dataclass

from voxel_engine.palette import BrandColors
from voxel_engine.scene import VoxelScene


@dataclass(frozen=True)
class AvatarRigConfig:
    hair_style: str = "parted_01"
    outfit: str = "tutor_blazer"
    expression: str = "happy"
    accessory: str = "glasses_01"
    body_dy: int = 0
    leg_stride: int = 0
    arms_up: bool = False
    right_arm_forward: bool = False
    thought_orb: int = 0


def _add_legs_and_body(scene: VoxelScene, cfg: AvatarRigConfig) -> None:
    dy = cfg.body_dy
    lz = 1 + cfg.leg_stride
    rz = 1 - cfg.leg_stride
    scene.add_box(1, dy, lz, 2, 1, 2, BrandColors.SHOE_DARK)
    scene.add_box(3, dy, rz, 2, 1, 2, BrandColors.SHOE_DARK)
    scene.add_box(1, 1 + dy, lz, 2, 3, 2, BrandColors.INDIGO_DEEP)
    scene.add_box(3, 1 + dy, rz, 2, 3, 2, BrandColors.INDIGO_DEEP)


def _add_arms(scene: VoxelScene, cfg: AvatarRigConfig) -> None:
    dy = cfg.body_dy
    sleeve = BrandColors.INDIGO_DEEP
    if cfg.outfit == "hoodie_01":
        sleeve = BrandColors.TERRACOTTA
    elif cfg.outfit == "casual_01":
        sleeve = BrandColors.CREAM

    if cfg.arms_up:
        scene.add_box(0, 7 + dy, 1, 1, 2, 2, sleeve)
        scene.add_box(-1, 8 + dy, 1, 1, 2, 2, sleeve)
        scene.add_box(-2, 9 + dy, 1, 1, 1, 2, sleeve)
        scene.add_box(-2, 10 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
        scene.add_box(5, 7 + dy, 1, 1, 2, 2, sleeve)
        scene.add_box(6, 8 + dy, 1, 1, 2, 2, sleeve)
        scene.add_box(7, 9 + dy, 1, 1, 1, 2, sleeve)
        scene.add_box(7, 10 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
        return

    scene.add_box(0, 4 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
    scene.add_box(0, 6 + dy, 1, 1, 3, 2, sleeve)
    if cfg.right_arm_forward:
        scene.add_box(5, 5 + dy, 2, 1, 2, 2, BrandColors.SKIN_WARM)
        scene.add_box(5, 7 + dy, 1, 1, 2, 2, sleeve)
    else:
        scene.add_box(5, 4 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
        scene.add_box(5, 6 + dy, 1, 1, 3, 2, sleeve)


def _add_outfit(scene: VoxelScene, cfg: AvatarRigConfig) -> None:
    dy = cfg.body_dy
    if cfg.outfit == "tutor_blazer":
        scene.add_box(1, 4 + dy, 1, 4, 5, 2, BrandColors.INDIGO_DEEP)
        scene.add_box(2, 4 + dy, 2, 2, 5, 1, BrandColors.CREAM)
        scene.add_box(2, 6 + dy, 2, 1, 2, 1, BrandColors.GOLD_DARK)
    elif cfg.outfit == "hoodie_01":
        scene.add_box(1, 4 + dy, 1, 4, 5, 2, BrandColors.TERRACOTTA)
        scene.add_box(2, 5 + dy, 2, 2, 2, 1, BrandColors.GOLD)
        scene.add_box(1, 8 + dy, 0, 4, 1, 1, BrandColors.TERRACOTTA_DARK)
    else:
        scene.add_box(1, 4 + dy, 1, 4, 5, 2, BrandColors.CREAM)
        scene.add_box(2, 6 + dy, 2, 2, 2, 1, BrandColors.INDIGO_DEEP)


def _add_head_and_hair(scene: VoxelScene, cfg: AvatarRigConfig) -> None:
    dy = cfg.body_dy
    scene.add_box(0, 9 + dy, 0, 6, 6, 4, BrandColors.SKIN_WARM)
    scene.add_box(0, 11 + dy, -1, 6, 4, 1, BrandColors.HAIR_NAVY)
    scene.add_box(0, 15 + dy, -1, 6, 1, 5, BrandColors.HAIR_NAVY)
    scene.add_box(-1, 11 + dy, 0, 1, 4, 3, BrandColors.HAIR_NAVY)
    scene.add_box(6, 11 + dy, 0, 1, 4, 3, BrandColors.HAIR_NAVY)
    if cfg.hair_style == "parted_01":
        scene.add_box(0, 14 + dy, 3, 3, 1, 1, BrandColors.HAIR_NAVY)
        scene.add_box(4, 14 + dy, 3, 2, 1, 1, BrandColors.HAIR_NAVY)
    else:
        scene.add_box(0, 14 + dy, 3, 6, 1, 1, BrandColors.HAIR_NAVY)


def _add_eyes_half(scene: VoxelScene, hy: int, expression: str) -> None:
    if expression == "happy_arch":
        for hx in (2, 4, 7, 9):
            scene.add_half_box(hx, hy + 4, 7, 1, 1, 1, BrandColors.EYE_INK)
        scene.add_half_box(3, hy + 5, 7, 1, 1, 1, BrandColors.EYE_INK)
        scene.add_half_box(8, hy + 5, 7, 1, 1, 1, BrandColors.EYE_INK)
        return
    if expression in ("blink", "blink_happy"):
        scene.add_half_box(2, hy + 4, 7, 2, 1, 1, BrandColors.EYE_INK)
        scene.add_half_box(8, hy + 4, 7, 2, 1, 1, BrandColors.EYE_INK)
        return
    eye_y = hy + 4
    scene.add_half_box(2, eye_y, 7, 2, 1, 1, BrandColors.EYE_INK)
    scene.add_half_box(8, eye_y, 7, 2, 1, 1, BrandColors.EYE_INK)
    if expression == "thinking":
        scene.add_half_box(2, hy + 6, 7, 2, 1, 1, BrandColors.EYE_INK)
        scene.add_half_box(8, hy + 7, 7, 2, 1, 1, BrandColors.EYE_INK)


def _add_expression_and_accessory(scene: VoxelScene, cfg: AvatarRigConfig) -> None:
    hy = (9 + cfg.body_dy) * 2
    _add_eyes_half(scene, hy, cfg.expression)
    scene.add_half_box(1, hy + 2, 7, 1, 1, 1, BrandColors.BLUSH_CORAL)
    scene.add_half_box(10, hy + 2, 7, 1, 1, 1, BrandColors.BLUSH_CORAL)

    if cfg.expression in ("happy", "happy_arch", "blink_happy"):
        scene.add_half_box(5, hy + 1, 7, 2, 1, 1, BrandColors.EYE_INK)
        scene.add_half_box(4, hy + 2, 7, 1, 1, 1, BrandColors.EYE_INK)
        scene.add_half_box(7, hy + 2, 7, 1, 1, 1, BrandColors.EYE_INK)
    elif cfg.expression == "talking":
        scene.add_half_box(5, hy + 1, 7, 2, 2, 1, BrandColors.TERRACOTTA)
    else:
        scene.add_half_box(5, hy + 1, 7, 2, 1, 1, BrandColors.EYE_INK)

    if cfg.accessory == "glasses_01":
        scene.add_half_box(1, hy + 3, 8, 4, 1, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(1, hy + 6, 8, 4, 1, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(1, hy + 4, 8, 1, 2, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(4, hy + 4, 8, 1, 2, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(5, hy + 5, 8, 2, 1, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(7, hy + 3, 8, 4, 1, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(7, hy + 6, 8, 4, 1, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(7, hy + 4, 8, 1, 2, 1, BrandColors.GOLD_DARK)
        scene.add_half_box(10, hy + 4, 8, 1, 2, 1, BrandColors.GOLD_DARK)
    elif cfg.accessory == "headphones_01":
        dy = cfg.body_dy
        scene.add_box(0, 16 + dy, 1, 6, 1, 1, BrandColors.GOLD)
        scene.add_box(-1, 11 + dy, 1, 1, 4, 2, BrandColors.INDIGO_LEFT)
        scene.add_box(6, 11 + dy, 1, 1, 4, 2, BrandColors.INDIGO_LEFT)


def _add_thought_orb(scene: VoxelScene, cfg: AvatarRigConfig) -> None:
    if cfg.thought_orb == 1:
        scene.add_box(7, 14, 1, 1, 1, 1, BrandColors.GOLD)
    elif cfg.thought_orb == 2:
        scene.add_box(7, 15, 1, 2, 2, 2, BrandColors.CREAM_LIGHT)
    elif cfg.thought_orb == 3:
        scene.add_box(7, 16, 1, 2, 2, 2, BrandColors.GOLD)


def build_avatar_scene(name: str, cfg: AvatarRigConfig) -> VoxelScene:
    scene = VoxelScene(name=name)
    _add_legs_and_body(scene, cfg)
    _add_arms(scene, cfg)
    _add_outfit(scene, cfg)
    _add_head_and_hair(scene, cfg)
    _add_expression_and_accessory(scene, cfg)
    _add_thought_orb(scene, cfg)
    return scene
