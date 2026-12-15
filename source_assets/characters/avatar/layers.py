from characters.avatar.base import build_base_body
from characters.avatar.expressions import EXPRESSION_NAMES, build_expression
from characters.avatar.parts import (
    ACCESSORY_BUILDERS,
    HAIR_BUILDERS,
    OUTFIT_BUILDERS,
)
from voxel_engine.scene import VoxelScene

LAYER_ORDER = ("base", "outfit", "expression", "hair", "accessory")


def build_base_layer_scene(skin: str = "skin_warm") -> VoxelScene:
    scene: VoxelScene = {}
    build_base_body(scene, skin=skin)
    return scene


def build_outfit_layer_scene(outfit: str) -> VoxelScene:
    if outfit not in OUTFIT_BUILDERS:
        raise ValueError(f"Unknown outfit: {outfit}")
    scene: VoxelScene = {}
    OUTFIT_BUILDERS[outfit](scene, outfit)
    return scene


def build_expression_layer_scene(expression: str) -> VoxelScene:
    if expression not in EXPRESSION_NAMES:
        raise ValueError(f"Unknown expression: {expression}")
    scene: VoxelScene = {}
    build_expression(scene, expression)
    return scene


def build_hair_layer_scene(hair: str, hair_color: str = "hair_ink") -> VoxelScene:
    if hair not in HAIR_BUILDERS:
        raise ValueError(f"Unknown hair: {hair}")
    scene: VoxelScene = {}
    HAIR_BUILDERS[hair](scene, hair_color)
    return scene


def build_accessory_layer_scenes(accessory: str) -> tuple[VoxelScene, VoxelScene]:
    if accessory not in ACCESSORY_BUILDERS:
        raise ValueError(f"Unknown accessory: {accessory}")
    body_scene: VoxelScene = {}
    detail_scene: VoxelScene = {}
    ACCESSORY_BUILDERS[accessory](body_scene, detail_scene)
    return body_scene, detail_scene
