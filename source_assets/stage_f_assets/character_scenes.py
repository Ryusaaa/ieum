from typing import List

from stage_f_assets.avatar_rig import AvatarRigConfig, build_avatar_scene
from voxel_engine.scene import VoxelScene


def tutor_idle_frames() -> List[VoxelScene]:
    configs = [
        AvatarRigConfig(expression="happy", body_dy=0),
        AvatarRigConfig(expression="happy", body_dy=0),
        AvatarRigConfig(expression="blink_happy", body_dy=0),
        AvatarRigConfig(expression="happy", body_dy=1),
    ]
    return [build_avatar_scene(f"tutor_idle_{i}", cfg) for i, cfg in enumerate(configs)]


def tutor_talk_frames() -> List[VoxelScene]:
    configs = [
        AvatarRigConfig(expression="happy", right_arm_forward=False),
        AvatarRigConfig(expression="talking", right_arm_forward=True),
        AvatarRigConfig(expression="happy", body_dy=1, right_arm_forward=True),
        AvatarRigConfig(expression="talking", right_arm_forward=False),
    ]
    return [build_avatar_scene(f"tutor_talk_{i}", cfg) for i, cfg in enumerate(configs)]


def tutor_cheer_frames() -> List[VoxelScene]:
    configs = [
        AvatarRigConfig(expression="happy", arms_up=False, body_dy=0),
        AvatarRigConfig(expression="happy", arms_up=True, body_dy=1),
        AvatarRigConfig(expression="happy", arms_up=True, body_dy=1),
        AvatarRigConfig(expression="happy", arms_up=False, body_dy=0),
    ]
    return [build_avatar_scene(f"tutor_cheer_{i}", cfg) for i, cfg in enumerate(configs)]


def tutor_think_frames() -> List[VoxelScene]:
    configs = [
        AvatarRigConfig(expression="thinking", thought_orb=1),
        AvatarRigConfig(expression="thinking", thought_orb=2),
        AvatarRigConfig(expression="thinking", thought_orb=3),
        AvatarRigConfig(expression="thinking", thought_orb=2),
    ]
    return [build_avatar_scene(f"tutor_think_{i}", cfg) for i, cfg in enumerate(configs)]


def avatar_idle_frames() -> List[VoxelScene]:
    configs = [
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            body_dy=0,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            body_dy=1,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="blink_happy",
            accessory="headphones_01",
            body_dy=0,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            body_dy=0,
        ),
    ]
    return [build_avatar_scene(f"avatar_idle_{i}", cfg) for i, cfg in enumerate(configs)]


def avatar_walk_frames() -> List[VoxelScene]:
    configs = [
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            leg_stride=1,
            right_arm_forward=True,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            leg_stride=0,
            body_dy=1,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            leg_stride=-1,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            leg_stride=0,
            body_dy=1,
        ),
    ]
    return [build_avatar_scene(f"avatar_walk_{i}", cfg) for i, cfg in enumerate(configs)]


def avatar_cheer_frames() -> List[VoxelScene]:
    configs = [
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            arms_up=False,
            body_dy=0,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            arms_up=True,
            body_dy=1,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            arms_up=True,
            body_dy=1,
        ),
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
            arms_up=False,
            body_dy=0,
        ),
    ]
    return [build_avatar_scene(f"avatar_cheer_{i}", cfg) for i, cfg in enumerate(configs)]
