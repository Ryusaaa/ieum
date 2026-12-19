from typing import Dict

from voxel_engine.palette import BrandColors
from voxel_engine.scene import VoxelScene


def nav_home_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_nav_home")
    scene.add_box(1, 0, 1, 8, 1, 8, BrandColors.SAND)
    scene.add_box(2, 1, 2, 6, 4, 6, BrandColors.CREAM_LIGHT)
    scene.add_box(4, 1, 7, 2, 3, 1, BrandColors.WOOD_WARM)
    scene.add_box(1, 5, 1, 8, 1, 8, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 6, 2, 6, 1, 6, BrandColors.INDIGO_TOP)
    scene.add_box(3, 7, 3, 4, 1, 4, BrandColors.TERRACOTTA)
    return scene


def nav_study_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_nav_study")
    scene.add_box(1, 0, 2, 7, 2, 6, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 2, 1, 6, 5, 6, BrandColors.CREAM_LIGHT)
    scene.add_box(3, 3, 7, 4, 3, 1, BrandColors.TERRACOTTA)
    scene.add_box(3, 7, 2, 5, 1, 4, BrandColors.GOLD)
    return scene


def nav_topik_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_nav_topik")
    scene.add_box(1, 1, 3, 8, 8, 3, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 2, 4, 6, 6, 3, BrandColors.CREAM_LIGHT)
    scene.add_box(3, 3, 5, 4, 4, 3, BrandColors.TERRACOTTA)
    scene.add_box(4, 4, 6, 2, 2, 3, BrandColors.GOLD)
    return scene


def nav_tutor_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_nav_tutor")
    scene.add_box(1, 2, 2, 8, 6, 5, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 3, 3, 6, 4, 5, BrandColors.CREAM_LIGHT)
    scene.add_box(2, 0, 3, 2, 2, 2, BrandColors.INDIGO_DEEP)
    scene.add_box(3, 4, 7, 1, 1, 1, BrandColors.TERRACOTTA)
    scene.add_box(5, 4, 7, 1, 1, 1, BrandColors.SAGE)
    scene.add_box(7, 4, 7, 1, 1, 1, BrandColors.GOLD)
    return scene


def nav_profile_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_nav_profile")
    scene.add_box(1, 0, 2, 8, 1, 6, BrandColors.SAND)
    scene.add_box(2, 1, 3, 6, 3, 4, BrandColors.INDIGO_DEEP)
    scene.add_box(3, 4, 3, 4, 4, 4, BrandColors.SKIN_WARM)
    scene.add_box(3, 7, 3, 4, 2, 4, BrandColors.HAIR_NAVY)
    scene.add_box(4, 5, 7, 2, 1, 1, BrandColors.EYE_INK)
    return scene


def menu_library_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_menu_library")
    scene.add_box(0, 0, 1, 10, 1, 7, BrandColors.WOOD_DARK)
    scene.add_box(1, 1, 2, 2, 6, 5, BrandColors.TERRACOTTA)
    scene.add_box(4, 1, 2, 2, 7, 5, BrandColors.INDIGO_DEEP)
    scene.add_box(7, 1, 2, 2, 5, 5, BrandColors.SAGE_DARK)
    scene.add_box(4, 6, 7, 2, 1, 1, BrandColors.GOLD)
    return scene


def menu_hangul_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_menu_hangul")
    scene.add_box(1, 1, 2, 8, 8, 4, BrandColors.CREAM_LIGHT)
    scene.add_box(2, 6, 6, 5, 1, 1, BrandColors.INDIGO_DEEP)
    scene.add_box(6, 3, 6, 1, 4, 1, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 2, 6, 4, 2, 1, BrandColors.TERRACOTTA)
    return scene


def menu_grammar_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_menu_grammar")
    scene.add_box(1, 0, 2, 7, 8, 5, BrandColors.INDIGO_DEEP)
    scene.add_box(2, 1, 3, 6, 6, 5, BrandColors.CREAM_LIGHT)
    scene.add_box(3, 5, 8, 4, 1, 1, BrandColors.TERRACOTTA)
    scene.add_box(3, 3, 8, 4, 1, 1, BrandColors.SAGE_DARK)
    scene.add_box(7, 6, 4, 2, 2, 2, BrandColors.GOLD)
    return scene


def menu_room_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_menu_room")
    scene.add_box(1, 0, 1, 8, 1, 8, BrandColors.WOOD_WARM)
    scene.add_box(1, 1, 1, 8, 6, 1, BrandColors.CREAM)
    scene.add_box(1, 1, 1, 1, 6, 8, BrandColors.SAND)
    scene.add_box(3, 1, 4, 4, 2, 3, BrandColors.TERRACOTTA)
    scene.add_box(6, 3, 4, 1, 2, 1, BrandColors.GOLD)
    return scene


def menu_translate_scene() -> VoxelScene:
    scene = VoxelScene(name="ui_icon_menu_translate")
    scene.add_box(0, 3, 2, 6, 5, 4, BrandColors.INDIGO_DEEP)
    scene.add_box(1, 5, 6, 4, 1, 1, BrandColors.CREAM_LIGHT)
    scene.add_box(4, 0, 4, 6, 5, 4, BrandColors.TERRACOTTA)
    scene.add_box(5, 2, 8, 4, 1, 1, BrandColors.GOLD)
    return scene


def build_r3_menu_icon_scenes() -> Dict[str, VoxelScene]:
    return {
        "ui_icon_nav_home": nav_home_scene(),
        "ui_icon_nav_study": nav_study_scene(),
        "ui_icon_nav_topik": nav_topik_scene(),
        "ui_icon_nav_tutor": nav_tutor_scene(),
        "ui_icon_nav_profile": nav_profile_scene(),
        "ui_icon_menu_library": menu_library_scene(),
        "ui_icon_menu_hangul": menu_hangul_scene(),
        "ui_icon_menu_grammar": menu_grammar_scene(),
        "ui_icon_menu_room": menu_room_scene(),
        "ui_icon_menu_translate": menu_translate_scene(),
    }
