from typing import List

from stage_f_assets.avatar_rig import AvatarRigConfig, build_avatar_scene
from stage_f_assets.icon_scenes import (
    mic_voice_frames,
    reward_chest_frames,
    speaker_sound_frames,
    streak_flame_frames,
)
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
    scene.add_box(3, 9, 3, 2, 2, 2, BrandColors.CREAM_LIGHT)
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


def build_learning_path_node() -> VoxelScene:
    scene = VoxelScene(name="voxel_learning_path_node")
    scene.add_box(0, 0, 0, 8, 1, 8, BrandColors.INDIGO_DEEP)
    scene.add_box(1, 1, 1, 6, 1, 6, BrandColors.SAGE)
    scene.add_box(2, 2, 2, 4, 1, 4, BrandColors.CREAM)
    scene.add_box(3, 4, 3, 2, 2, 2, BrandColors.GOLD)
    return scene


def build_tutor_chat_bubble() -> VoxelScene:
    scene = VoxelScene(name="voxel_tutor_chat_bubble")
    scene.add_box(1, 0, 3, 2, 2, 2, BrandColors.CREAM)
    scene.add_box(0, 2, 2, 8, 5, 4, BrandColors.CREAM_LIGHT)
    scene.add_box(1, 4, 6, 1, 1, 1, BrandColors.INDIGO_DEEP)
    scene.add_box(3, 4, 6, 1, 1, 1, BrandColors.TERRACOTTA)
    scene.add_box(5, 4, 6, 1, 1, 1, BrandColors.GOLD_DARK)
    return scene


def build_topik_listening() -> VoxelScene:
    scene = VoxelScene(name="voxel_topik_listening")
    scene.add_box(1, 0, 1, 6, 1, 6, BrandColors.INDIGO_DEEP)
    scene.add_box(1, 1, 3, 1, 5, 2, BrandColors.INDIGO_LEFT)
    scene.add_box(6, 1, 3, 1, 5, 2, BrandColors.INDIGO_LEFT)
    scene.add_box(1, 6, 3, 6, 1, 2, BrandColors.GOLD)
    scene.add_box(0, 2, 2, 1, 3, 4, BrandColors.TERRACOTTA)
    scene.add_box(7, 2, 2, 1, 3, 4, BrandColors.TERRACOTTA)
    return scene


def build_topik_reading() -> VoxelScene:
    scene = VoxelScene(name="voxel_topik_reading")
    scene.add_box(0, 0, 0, 8, 1, 8, BrandColors.CREAM)
    scene.add_box(1, 1, 1, 6, 1, 6, BrandColors.CREAM_LIGHT)
    scene.add_box(2, 2, 2, 4, 1, 1, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 2, 4, 3, 1, 1, BrandColors.INDIGO_LEFT)
    scene.add_box(5, 2, 5, 2, 1, 1, BrandColors.GOLD)
    return scene


def build_topik_writing() -> VoxelScene:
    scene = VoxelScene(name="voxel_topik_writing")
    scene.add_box(0, 0, 0, 8, 1, 8, BrandColors.CREAM)
    scene.add_box(1, 1, 1, 4, 1, 6, BrandColors.SAND)
    scene.add_box(5, 1, 2, 2, 5, 2, BrandColors.TERRACOTTA)
    scene.add_box(5, 6, 2, 2, 1, 2, BrandColors.GOLD)
    return scene


def build_stage_backdrop() -> VoxelScene:
    scene = VoxelScene(name="voxel_stage_backdrop")
    scene.add_box(0, 0, 0, 26, 1, 4, BrandColors.SAND)
    scene.add_box(1, 1, 1, 24, 9, 1, BrandColors.CREAM)
    for col_x in (0, 7, 18, 25):
        scene.add_box(col_x, 1, 1, 1, 10, 2, BrandColors.WOOD_DARK)
    scene.add_box(0, 1, 2, 26, 1, 1, BrandColors.WOOD_WARM)
    scene.add_box(0, 10, 1, 26, 1, 2, BrandColors.WOOD_DARK)

    scene.add_box(9, 4, 1, 8, 5, 1, BrandColors.GOLD)
    scene.add_box(10, 5, 2, 6, 3, 1, BrandColors.CREAM_LIGHT)
    scene.add_box(8, 3, 2, 10, 1, 1, BrandColors.WOOD_DARK)
    scene.add_box(8, 9, 2, 10, 1, 1, BrandColors.WOOD_DARK)
    scene.add_box(8, 4, 2, 1, 5, 1, BrandColors.WOOD_DARK)
    scene.add_box(17, 4, 2, 1, 5, 1, BrandColors.WOOD_DARK)
    scene.add_box(12, 4, 2, 2, 5, 1, BrandColors.WOOD_DARK)
    scene.add_box(9, 6, 2, 8, 1, 1, BrandColors.WOOD_DARK)

    scene.add_box(0, 11, 0, 26, 1, 4, BrandColors.INDIGO_DEEP)
    scene.add_box(1, 12, 0, 24, 1, 3, BrandColors.INDIGO_TOP)
    scene.add_box(0, 12, 1, 2, 1, 3, BrandColors.TERRACOTTA)
    scene.add_box(24, 12, 1, 2, 1, 3, BrandColors.TERRACOTTA)

    scene.add_box(2, 2, 2, 3, 2, 2, BrandColors.TERRACOTTA)
    scene.add_box(2, 4, 2, 3, 2, 2, BrandColors.SAGE)
    scene.add_box(3, 6, 2, 1, 1, 2, BrandColors.SAGE_DARK)

    scene.add_box(20, 2, 2, 4, 1, 2, BrandColors.WOOD_WARM)
    scene.add_box(20, 3, 2, 2, 2, 2, BrandColors.INDIGO_LEFT)
    scene.add_box(22, 3, 2, 2, 3, 2, BrandColors.GOLD)
    return scene


def build_sky_clouds() -> VoxelScene:
    scene = VoxelScene(name="voxel_sky_clouds")
    scene.add_box(0, 2, 1, 6, 2, 3, BrandColors.CREAM_LIGHT)
    scene.add_box(1, 4, 1, 4, 1, 2, BrandColors.CREAM)
    scene.add_box(15, 3, 2, 7, 2, 3, BrandColors.CREAM_LIGHT)
    scene.add_box(17, 5, 2, 4, 1, 2, BrandColors.CREAM)
    scene.add_box(10, 5, 2, 2, 2, 2, BrandColors.GOLD)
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
    flame = streak_flame_frames()[0]
    flame.name = "voxel_streak_flame"
    mic = mic_voice_frames()[2]
    mic.name = "voxel_mic_voice"
    speaker = speaker_sound_frames()[2]
    speaker.name = "voxel_speaker_sound"
    chest = reward_chest_frames()[0]
    chest.name = "voxel_reward_chest"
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
        chest,
        flame,
        mic,
        speaker,
        build_learning_path_node(),
        build_tutor_chat_bubble(),
        build_topik_listening(),
        build_topik_reading(),
        build_topik_writing(),
        build_stage_backdrop(),
        build_sky_clouds(),
    ]
