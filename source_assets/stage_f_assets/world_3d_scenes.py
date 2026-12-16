from typing import List

from stage_f_assets.avatar_rig import AvatarRigConfig, build_avatar_scene
from voxel_engine.palette import BrandColors
from voxel_engine.scene import VoxelScene


def build_room_floor_tile() -> VoxelScene:
    scene = VoxelScene(name="voxel_room_floor_tile")
    scene.add_box(0, 0, 0, 8, 1, 8, BrandColors.SAND)
    scene.add_box(0, 1, 0, 4, 1, 4, BrandColors.CREAM)
    scene.add_box(4, 1, 0, 4, 1, 4, BrandColors.CREAM_LIGHT)
    scene.add_box(0, 1, 4, 4, 1, 4, BrandColors.CREAM_LIGHT)
    scene.add_box(4, 1, 4, 4, 1, 4, BrandColors.CREAM)
    return scene


def build_study_desk() -> VoxelScene:
    scene = VoxelScene(name="voxel_study_desk")
    scene.add_box(0, 0, 0, 1, 4, 1, BrandColors.WOOD_DARK)
    scene.add_box(7, 0, 0, 1, 4, 1, BrandColors.WOOD_DARK)
    scene.add_box(0, 0, 4, 1, 4, 1, BrandColors.WOOD_DARK)
    scene.add_box(7, 0, 4, 1, 4, 1, BrandColors.WOOD_DARK)
    scene.add_box(0, 4, 0, 8, 1, 5, BrandColors.CREAM)
    scene.add_box(1, 5, 1, 3, 1, 3, BrandColors.INDIGO_DEEP)
    scene.add_box(5, 5, 1, 2, 3, 2, BrandColors.CREAM_LIGHT)
    scene.add_box(5, 8, 1, 2, 1, 2, BrandColors.GOLD)
    return scene


def build_vocab_book() -> VoxelScene:
    scene = VoxelScene(name="voxel_vocab_book")
    scene.add_box(0, 0, 0, 7, 1, 7, BrandColors.INDIGO_DEEP)
    scene.add_box(1, 1, 0, 6, 2, 6, BrandColors.CREAM_LIGHT)
    scene.add_box(0, 3, 0, 7, 1, 7, BrandColors.INDIGO_TOP)
    scene.add_box(0, 0, 0, 1, 4, 7, BrandColors.INDIGO_DEEP)
    scene.add_box(5, 1, 6, 1, 1, 2, BrandColors.TERRACOTTA)
    scene.add_box(2, 4, 2, 3, 1, 3, BrandColors.GOLD)
    return scene


def build_srs_flashcard() -> VoxelScene:
    scene = VoxelScene(name="voxel_srs_flashcard")
    scene.add_box(0, 0, 0, 8, 1, 7, BrandColors.SAND)
    scene.add_box(0, 1, 1, 8, 1, 6, BrandColors.CREAM_LIGHT)
    scene.add_box(1, 2, 2, 2, 1, 2, BrandColors.INDIGO_DEEP)
    scene.add_box(3, 2, 4, 2, 1, 2, BrandColors.SAGE)
    scene.add_box(5, 2, 2, 2, 1, 2, BrandColors.TERRACOTTA)
    return scene


def build_progress_trophy() -> VoxelScene:
    scene = VoxelScene(name="voxel_progress_trophy")
    scene.add_box(1, 0, 1, 6, 1, 6, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 1, 2, 4, 1, 4, BrandColors.INDIGO_TOP)
    scene.add_box(3, 2, 3, 2, 2, 2, BrandColors.GOLD_DARK)
    scene.add_box(1, 4, 2, 6, 4, 4, BrandColors.GOLD)
    scene.add_box(0, 5, 3, 1, 2, 2, BrandColors.GOLD_DARK)
    scene.add_box(7, 5, 3, 1, 2, 2, BrandColors.GOLD_DARK)
    return scene


def build_hangul_tile_block() -> VoxelScene:
    scene = VoxelScene(name="voxel_hangul_tile_block")
    scene.add_box(0, 0, 0, 8, 1, 8, BrandColors.SAND)
    scene.add_box(0, 1, 0, 8, 1, 8, BrandColors.CREAM)
    scene.add_box(2, 2, 2, 4, 1, 1, BrandColors.INDIGO_DEEP)
    scene.add_box(5, 2, 3, 1, 1, 3, BrandColors.INDIGO_DEEP)
    return scene


def build_topik_target() -> VoxelScene:
    scene = VoxelScene(name="voxel_topik_target")
    scene.add_box(1, 0, 1, 6, 1, 6, BrandColors.INDIGO_DEEP)
    scene.add_box(1, 1, 2, 5, 5, 4, BrandColors.TERRACOTTA)
    scene.add_box(2, 2, 6, 3, 3, 1, BrandColors.CREAM_LIGHT)
    scene.add_box(3, 3, 7, 1, 1, 1, BrandColors.INDIGO_DEEP)
    scene.add_box(3, 6, 3, 1, 1, 2, BrandColors.GOLD)
    return scene


def build_reward_chest() -> VoxelScene:
    scene = VoxelScene(name="voxel_reward_chest")
    scene.add_box(0, 0, 0, 8, 4, 6, BrandColors.WOOD_WARM)
    scene.add_box(0, 4, 0, 8, 2, 6, BrandColors.WOOD_DARK)
    scene.add_box(3, 2, 6, 2, 3, 1, BrandColors.GOLD)
    scene.add_box(1, 6, 1, 6, 1, 4, BrandColors.GOLD_DARK)
    return scene


def build_all_world_3d_scenes() -> List[VoxelScene]:
    avatar = build_avatar_scene(
        "voxel_avatar_learner",
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
        ),
    )
    tutor = build_avatar_scene(
        "voxel_tutor_ieum",
        AvatarRigConfig(
            hair_style="parted_01",
            outfit="tutor_blazer",
            expression="happy",
            accessory="glasses_01",
        ),
    )
    return [
        build_room_floor_tile(),
        avatar,
        tutor,
        build_study_desk(),
        build_vocab_book(),
        build_srs_flashcard(),
        build_progress_trophy(),
        build_hangul_tile_block(),
        build_topik_target(),
        build_reward_chest(),
    ]
