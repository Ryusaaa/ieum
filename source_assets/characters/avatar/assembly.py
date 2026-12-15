from dataclasses import asdict, dataclass

from characters.avatar.base import build_base_body
from characters.avatar.expressions import EXPRESSION_NAMES, build_expression
from characters.avatar.parts import (
    ACCESSORY_BUILDERS,
    HAIR_BUILDERS,
    INCOMPATIBLE_PARTS,
    OUTFIT_BUILDERS,
)
from voxel_engine.scene import VoxelScene


@dataclass(frozen=True)
class AvatarConfig:
    name: str
    skin: str = "skin_warm"
    hair: str = "short_01"
    hair_color: str = "hair_ink"
    outfit: str = "casual_01"
    accessory: str = "none"
    expression: str = "neutral"

    def to_dict(self) -> dict[str, str]:
        return asdict(self)


def is_compatible(hair: str, accessory: str) -> bool:
    return (hair, accessory) not in INCOMPATIBLE_PARTS


def validate_avatar_config(config: AvatarConfig) -> None:
    if config.hair not in HAIR_BUILDERS:
        raise ValueError(f"Unknown hair: {config.hair}")
    if config.outfit not in OUTFIT_BUILDERS:
        raise ValueError(f"Unknown outfit: {config.outfit}")
    if config.accessory not in ACCESSORY_BUILDERS:
        raise ValueError(f"Unknown accessory: {config.accessory}")
    if config.expression not in EXPRESSION_NAMES:
        raise ValueError(f"Unknown expression: {config.expression}")
    if not is_compatible(config.hair, config.accessory):
        raise ValueError(f"Incompatible combination: {config.hair} + {config.accessory}")


def assemble_avatar(config: AvatarConfig) -> tuple[VoxelScene, VoxelScene]:
    validate_avatar_config(config)
    body_scene: VoxelScene = {}
    detail_scene: VoxelScene = {}
    build_base_body(body_scene, skin=config.skin)
    OUTFIT_BUILDERS[config.outfit](body_scene, config.outfit)
    HAIR_BUILDERS[config.hair](body_scene, config.hair_color)
    build_expression(detail_scene, config.expression)
    ACCESSORY_BUILDERS[config.accessory](body_scene, detail_scene)
    return body_scene, detail_scene
