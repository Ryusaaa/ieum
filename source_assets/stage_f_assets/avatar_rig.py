from dataclasses import dataclass
from typing import Dict, List, Tuple

from voxel_engine.glb_animation import (
    AnimatedGlbSpec,
    GlbClip,
    GlbPart,
    GlbTrack,
    axis_angle_quat,
    part_local_translation,
)
from voxel_engine.palette import BrandColors, RgbColor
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


def _sleeve_color(outfit: str) -> RgbColor:
    if outfit == "hoodie_01":
        return BrandColors.TERRACOTTA
    if outfit == "casual_01":
        return BrandColors.CREAM
    return BrandColors.INDIGO_DEEP


def _add_legs(
    left_scene: VoxelScene,
    right_scene: VoxelScene,
    cfg: AvatarRigConfig,
) -> None:
    dy = cfg.body_dy
    lz = 1 + cfg.leg_stride
    rz = 1 - cfg.leg_stride
    left_scene.add_box(1, dy, lz, 2, 1, 2, BrandColors.SHOE_DARK)
    left_scene.add_box(1, 1 + dy, lz, 2, 3, 2, BrandColors.INDIGO_DEEP)
    right_scene.add_box(3, dy, rz, 2, 1, 2, BrandColors.SHOE_DARK)
    right_scene.add_box(3, 1 + dy, rz, 2, 3, 2, BrandColors.INDIGO_DEEP)


def _add_arms(
    left_scene: VoxelScene,
    right_scene: VoxelScene,
    cfg: AvatarRigConfig,
) -> None:
    dy = cfg.body_dy
    sleeve = _sleeve_color(cfg.outfit)
    if cfg.arms_up:
        left_scene.add_box(0, 7 + dy, 1, 1, 2, 2, sleeve)
        left_scene.add_box(-1, 8 + dy, 1, 1, 2, 2, sleeve)
        left_scene.add_box(-2, 9 + dy, 1, 1, 1, 2, sleeve)
        left_scene.add_box(-2, 10 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
        right_scene.add_box(5, 7 + dy, 1, 1, 2, 2, sleeve)
        right_scene.add_box(6, 8 + dy, 1, 1, 2, 2, sleeve)
        right_scene.add_box(7, 9 + dy, 1, 1, 1, 2, sleeve)
        right_scene.add_box(7, 10 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
        return

    left_scene.add_box(0, 4 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
    left_scene.add_box(0, 6 + dy, 1, 1, 3, 2, sleeve)
    if cfg.right_arm_forward:
        right_scene.add_box(5, 5 + dy, 2, 1, 2, 2, BrandColors.SKIN_WARM)
        right_scene.add_box(5, 7 + dy, 1, 1, 2, 2, sleeve)
    else:
        right_scene.add_box(5, 4 + dy, 1, 1, 2, 2, BrandColors.SKIN_WARM)
        right_scene.add_box(5, 6 + dy, 1, 1, 3, 2, sleeve)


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
    scene.add_half_box(2, hy + 4, 7, 2, 1, 1, BrandColors.EYE_INK)
    scene.add_half_box(8, hy + 4, 7, 2, 1, 1, BrandColors.EYE_INK)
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
        for hx, hy_off, hw, hh in (
            (1, 3, 4, 1),
            (1, 6, 4, 1),
            (1, 4, 1, 2),
            (4, 4, 1, 2),
            (5, 5, 2, 1),
            (7, 3, 4, 1),
            (7, 6, 4, 1),
            (7, 4, 1, 2),
            (10, 4, 1, 2),
        ):
            scene.add_half_box(hx, hy + hy_off, 8, hw, hh, 1, BrandColors.GOLD_DARK)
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
    _add_legs(scene, scene, cfg)
    _add_arms(scene, scene, cfg)
    _add_outfit(scene, cfg)
    _add_head_and_hair(scene, cfg)
    _add_expression_and_accessory(scene, cfg)
    _add_thought_orb(scene, cfg)
    return scene


def build_avatar_part_scenes(cfg: AvatarRigConfig) -> Dict[str, VoxelScene]:
    parts = {
        key: VoxelScene(name=key)
        for key in ("torso", "head", "left_arm", "right_arm", "left_leg", "right_leg")
    }
    _add_legs(parts["left_leg"], parts["right_leg"], cfg)
    _add_arms(parts["left_arm"], parts["right_arm"], cfg)
    _add_outfit(parts["torso"], cfg)
    _add_head_and_hair(parts["head"], cfg)
    _add_expression_and_accessory(parts["head"], cfg)
    return parts


def _idle_clip(tx: float, ty: float, tz: float, q0: Tuple[float, float, float, float]) -> GlbClip:
    times = (0.0, 0.35, 0.7, 1.05, 1.4)
    up = (tx, ty + 0.055, tz)
    base = (tx, ty, tz)
    arm_f = axis_angle_quat(1.0, 0.0, 0.0, 12.0)
    arm_b = axis_angle_quat(1.0, 0.0, 0.0, -12.0)
    head_l = axis_angle_quat(0.0, 0.0, 1.0, 7.0)
    head_r = axis_angle_quat(0.0, 0.0, 1.0, -7.0)
    return GlbClip(
        name="idle",
        tracks=(
            GlbTrack("torso", "translation", times, (base, up, base, up, base)),
            GlbTrack("head", "rotation", times, (q0, head_l, q0, head_r, q0)),
            GlbTrack("left_arm", "rotation", times, (q0, arm_f, q0, arm_b, q0)),
            GlbTrack("right_arm", "rotation", times, (q0, arm_b, q0, arm_f, q0)),
        ),
    )


def _walk_clip(tx: float, ty: float, tz: float, q0: Tuple[float, float, float, float]) -> GlbClip:
    times = (0.0, 0.2, 0.4, 0.6, 0.8)
    l_fwd, l_bwd = axis_angle_quat(1.0, 0.0, 0.0, 26.0), axis_angle_quat(1.0, 0.0, 0.0, -26.0)
    a_fwd, a_bwd = axis_angle_quat(1.0, 0.0, 0.0, 22.0), axis_angle_quat(1.0, 0.0, 0.0, -22.0)
    hop = (tx, ty + 0.022, tz)
    base = (tx, ty, tz)
    return GlbClip(
        name="walk",
        tracks=(
            GlbTrack("left_leg", "rotation", times, (q0, l_fwd, q0, l_bwd, q0)),
            GlbTrack("right_leg", "rotation", times, (q0, l_bwd, q0, l_fwd, q0)),
            GlbTrack("left_arm", "rotation", times, (q0, a_bwd, q0, a_fwd, q0)),
            GlbTrack("right_arm", "rotation", times, (q0, a_fwd, q0, a_bwd, q0)),
            GlbTrack("torso", "translation", times, (base, hop, base, hop, base)),
        ),
    )


def _cheer_clip(q0: Tuple[float, float, float, float]) -> GlbClip:
    times = (0.0, 0.25, 0.5, 0.75, 1.0)
    l_hi, l_lo = axis_angle_quat(0.0, 0.0, 1.0, -135.0), axis_angle_quat(0.0, 0.0, 1.0, -122.0)
    r_hi, r_lo = axis_angle_quat(0.0, 0.0, 1.0, 135.0), axis_angle_quat(0.0, 0.0, 1.0, 122.0)
    return GlbClip(
        name="cheer",
        tracks=(
            GlbTrack(
                "rig_root",
                "translation",
                times,
                ((0.0, 0.0, 0.0), (0.0, 0.14, 0.0), (0.0, 0.0, 0.0), (0.0, 0.10, 0.0), (0.0, 0.0, 0.0)),
            ),
            GlbTrack("left_arm", "rotation", times, (q0, l_hi, l_lo, l_hi, q0)),
            GlbTrack("right_arm", "rotation", times, (q0, r_hi, r_lo, r_hi, q0)),
            GlbTrack("head", "rotation", (0.0, 0.25, 0.5, 1.0), (q0, axis_angle_quat(1.0, 0.0, 0.0, -8.0), q0, q0)),
        ),
    )


def _tutor_extra_clips(q0: Tuple[float, float, float, float]) -> List[GlbClip]:
    talk = GlbClip(
        name="talk",
        tracks=(
            GlbTrack(
                "right_arm",
                "rotation",
                (0.0, 0.25, 0.5, 0.75, 1.0),
                (
                    q0,
                    axis_angle_quat(1.0, 0.0, 0.0, -42.0),
                    axis_angle_quat(1.0, 0.0, 0.0, -24.0),
                    axis_angle_quat(1.0, 0.0, 0.0, -46.0),
                    q0,
                ),
            ),
            GlbTrack(
                "head",
                "rotation",
                (0.0, 0.25, 0.5, 0.75, 1.0),
                (q0, axis_angle_quat(1.0, 0.0, 0.0, 6.0), axis_angle_quat(1.0, 0.0, 0.0, -3.0), axis_angle_quat(1.0, 0.0, 0.0, 5.0), q0),
            ),
        ),
    )
    think = GlbClip(
        name="think",
        tracks=(
            GlbTrack(
                "head",
                "rotation",
                (0.0, 0.4, 1.2, 1.6),
                (q0, axis_angle_quat(0.0, 0.0, 1.0, 10.0), axis_angle_quat(0.0, 0.0, 1.0, 12.0), q0),
            ),
            GlbTrack(
                "right_arm",
                "rotation",
                (0.0, 0.4, 1.2, 1.6),
                (q0, axis_angle_quat(1.0, 0.0, 0.0, -55.0), axis_angle_quat(1.0, 0.0, 0.0, -58.0), q0),
            ),
        ),
    )
    return [talk, think]


def _character_clips(parts: Tuple[GlbPart, ...], include_tutor_clips: bool) -> Tuple[GlbClip, ...]:
    tx, ty, tz = part_local_translation(parts, "torso")
    q0 = axis_angle_quat(0.0, 0.0, 1.0, 0.0)
    clips: List[GlbClip] = [
        _idle_clip(tx, ty, tz, q0),
        _walk_clip(tx, ty, tz, q0),
        _cheer_clip(q0),
    ]
    if include_tutor_clips:
        clips.extend(_tutor_extra_clips(q0))
    return tuple(clips)


def build_animated_avatar_spec(
    name: str,
    cfg: AvatarRigConfig,
    include_tutor_clips: bool = False,
) -> AnimatedGlbSpec:
    part_scenes = build_avatar_part_scenes(cfg)
    parts = (
        GlbPart("rig_root", None, (6.0, 0.0, 4.0), parent=None),
        GlbPart("left_leg", part_scenes["left_leg"], (4.0, 8.0, 4.0), parent="rig_root"),
        GlbPart("right_leg", part_scenes["right_leg"], (8.0, 8.0, 4.0), parent="rig_root"),
        GlbPart("torso", part_scenes["torso"], (6.0, 8.0, 4.0), parent="rig_root"),
        GlbPart("left_arm", part_scenes["left_arm"], (2.0, 17.0, 4.0), parent="torso"),
        GlbPart("right_arm", part_scenes["right_arm"], (10.0, 17.0, 4.0), parent="torso"),
        GlbPart("head", part_scenes["head"], (6.0, 18.0, 4.0), parent="torso"),
    )
    return AnimatedGlbSpec(
        name=name,
        parts=parts,
        clips=_character_clips(parts, include_tutor_clips),
    )
