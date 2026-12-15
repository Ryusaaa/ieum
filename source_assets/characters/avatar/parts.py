import json
from collections.abc import Callable
from pathlib import Path

from characters.avatar.base import (
    ARM_Y,
    CHARACTER_HEIGHT,
    HEAD_DEPTH,
    HEAD_WIDTH,
    HEAD_Z,
    LEFT_ARM_X,
    LEFT_LEG_X,
    LEG_Y,
    PANTS_Z,
    RIGHT_ARM_X,
    RIGHT_LEG_X,
    TORSO_X,
    TORSO_Y,
    TORSO_Z,
)
from voxel_engine.scene import VoxelScene, fill_box

PartBuilder = Callable[[VoxelScene, str], None]
AccessoryBuilder = Callable[[VoxelScene, VoxelScene], None]
SCHEMA_PATH = Path("assets/characters/avatar/avatar_parts_schema.json")


def load_incompatible_parts(schema_path: Path = SCHEMA_PATH) -> set[tuple[str, str]]:
    payload = json.loads(schema_path.read_text(encoding="utf-8"))
    pairs = payload["compatibility_rules"]["incompatible_pairs"]
    return {(item["part_a"], item["part_b"]) for item in pairs}


INCOMPATIBLE_PARTS: set[tuple[str, str]] = load_incompatible_parts()


def hair_cap(scene: VoxelScene, mat: str) -> None:
    fill_box(
        scene,
        mat,
        range(HEAD_WIDTH),
        range(HEAD_DEPTH),
        range(CHARACTER_HEIGHT, CHARACTER_HEIGHT + 1),
    )
    fill_box(
        scene,
        mat,
        range(HEAD_WIDTH),
        range(HEAD_DEPTH - 1, HEAD_DEPTH + 1),
        range(HEAD_Z + 1, CHARACTER_HEIGHT),
    )
    fill_box(scene, mat, range(-1, 0), range(1, HEAD_DEPTH), range(HEAD_Z + 2, CHARACTER_HEIGHT))
    fill_box(
        scene,
        mat,
        range(HEAD_WIDTH, HEAD_WIDTH + 1),
        range(1, HEAD_DEPTH),
        range(HEAD_Z + 2, CHARACTER_HEIGHT),
    )


def build_hair_short(scene: VoxelScene, mat: str) -> None:
    hair_cap(scene, mat)
    fill_box(
        scene, mat, range(0, HEAD_WIDTH), range(0, 1), range(CHARACTER_HEIGHT - 1, CHARACTER_HEIGHT)
    )


def build_hair_bob(scene: VoxelScene, mat: str) -> None:
    hair_cap(scene, mat)
    fill_box(
        scene, mat, range(-1, 0), range(1, HEAD_DEPTH + 1), range(HEAD_Z - 1, CHARACTER_HEIGHT)
    )
    fill_box(
        scene,
        mat,
        range(HEAD_WIDTH, HEAD_WIDTH + 1),
        range(1, HEAD_DEPTH + 1),
        range(HEAD_Z - 1, CHARACTER_HEIGHT),
    )
    fill_box(
        scene,
        mat,
        range(0, HEAD_WIDTH),
        range(HEAD_DEPTH, HEAD_DEPTH + 1),
        range(HEAD_Z - 1, CHARACTER_HEIGHT),
    )
    fill_box(scene, mat, range(0, 2), range(0, 1), range(CHARACTER_HEIGHT - 1, CHARACTER_HEIGHT))
    fill_box(scene, mat, range(4, 6), range(0, 1), range(CHARACTER_HEIGHT - 1, CHARACTER_HEIGHT))


def build_hair_bun(scene: VoxelScene, mat: str) -> None:
    hair_cap(scene, mat)
    fill_box(
        scene, mat, range(2, 4), range(2, 4), range(CHARACTER_HEIGHT + 1, CHARACTER_HEIGHT + 3)
    )
    fill_box(scene, mat, range(1, 5), range(0, 1), range(CHARACTER_HEIGHT - 1, CHARACTER_HEIGHT))


def build_hair_parted(scene: VoxelScene, mat: str) -> None:
    hair_cap(scene, mat)
    fill_box(
        scene, mat, range(0, 4), range(-1, 1), range(CHARACTER_HEIGHT - 1, CHARACTER_HEIGHT + 1)
    )
    fill_box(scene, mat, range(4, 6), range(0, 1), range(CHARACTER_HEIGHT - 1, CHARACTER_HEIGHT))


HAIR_BUILDERS: dict[str, PartBuilder] = {
    "short_01": build_hair_short,
    "bob_01": build_hair_bob,
    "bun_01": build_hair_bun,
    "parted_01": build_hair_parted,
}


def build_outfit_casual(scene: VoxelScene, _: str) -> None:
    fill_box(scene, "cream", TORSO_X, TORSO_Y, range(TORSO_Z, HEAD_Z))
    fill_box(scene, "indigo", range(2, 4), range(1, 2), range(TORSO_Z + 2, HEAD_Z - 1))
    for arm_x in (LEFT_ARM_X, RIGHT_ARM_X):
        fill_box(scene, "cream", arm_x, ARM_Y, range(TORSO_Z + 2, HEAD_Z))


def build_outfit_hoodie(scene: VoxelScene, _: str) -> None:
    fill_box(scene, "terra", TORSO_X, TORSO_Y, range(TORSO_Z, HEAD_Z))
    fill_box(scene, "cream", range(2, 4), range(1, 2), range(TORSO_Z + 1, TORSO_Z + 3))
    fill_box(scene, "terra", range(1, 5), range(4, 6), range(HEAD_Z - 1, HEAD_Z + 1))
    for arm_x in (LEFT_ARM_X, RIGHT_ARM_X):
        fill_box(scene, "terra", arm_x, ARM_Y, range(TORSO_Z + 2, HEAD_Z))


def build_outfit_cardigan(scene: VoxelScene, _: str) -> None:
    fill_box(scene, "sage", TORSO_X, TORSO_Y, range(TORSO_Z, HEAD_Z))
    fill_box(scene, "cream", range(2, 4), range(1, 2), range(TORSO_Z, HEAD_Z))
    for arm_x in (LEFT_ARM_X, RIGHT_ARM_X):
        fill_box(scene, "sage", arm_x, ARM_Y, range(TORSO_Z + 2, HEAD_Z))


def build_outfit_hanbok(scene: VoxelScene, _: str) -> None:
    fill_box(scene, "indigo", TORSO_X, TORSO_Y, range(TORSO_Z, HEAD_Z))
    fill_box(scene, "white", range(2, 4), range(1, 2), range(HEAD_Z - 2, HEAD_Z))
    fill_box(scene, "gold", range(3, 4), range(1, 2), range(TORSO_Z + 1, HEAD_Z - 2))
    for arm_x in (LEFT_ARM_X, RIGHT_ARM_X):
        fill_box(scene, "indigo", arm_x, ARM_Y, range(TORSO_Z + 2, HEAD_Z))
    for leg_x in (LEFT_LEG_X, RIGHT_LEG_X):
        fill_box(scene, "sand", leg_x, LEG_Y, PANTS_Z)


def build_outfit_tutor(scene: VoxelScene, _: str) -> None:
    fill_box(scene, "indigo_dark", TORSO_X, TORSO_Y, range(TORSO_Z, HEAD_Z))
    fill_box(scene, "cream", range(2, 4), range(1, 2), range(TORSO_Z + 2, HEAD_Z))
    fill_box(scene, "gold", range(2, 3), range(1, 2), range(TORSO_Z + 3, TORSO_Z + 5))
    for arm_x in (LEFT_ARM_X, RIGHT_ARM_X):
        fill_box(scene, "indigo_dark", arm_x, ARM_Y, range(TORSO_Z + 2, HEAD_Z))


OUTFIT_BUILDERS: dict[str, PartBuilder] = {
    "casual_01": build_outfit_casual,
    "hoodie_01": build_outfit_hoodie,
    "cardigan_01": build_outfit_cardigan,
    "hanbok_01": build_outfit_hanbok,
    "tutor_01": build_outfit_tutor,
}


def build_accessory_none(_: VoxelScene, __: VoxelScene) -> None:
    return None


def build_accessory_glasses(_: VoxelScene, detail_scene: VoxelScene) -> None:
    eye_z = HEAD_Z * 2 + 5
    for hx in (1, 2, 3, 4, 7, 8, 9, 10):
        detail_scene[(hx, -1, eye_z + 2)] = "glasses"
        detail_scene[(hx, -1, eye_z - 1)] = "glasses"
    for hz in (eye_z, eye_z + 1):
        for hx in (1, 4, 7, 10):
            detail_scene[(hx, -1, hz)] = "glasses"
    for hx in (5, 6):
        detail_scene[(hx, -1, eye_z + 1)] = "glasses"


def build_accessory_beanie(body_scene: VoxelScene, _: VoxelScene) -> None:
    fill_box(
        body_scene,
        "terra",
        range(-1, HEAD_WIDTH + 1),
        range(-1, HEAD_DEPTH + 1),
        range(CHARACTER_HEIGHT - 1, CHARACTER_HEIGHT + 1),
    )
    fill_box(
        body_scene,
        "terra",
        range(0, HEAD_WIDTH),
        range(0, HEAD_DEPTH),
        range(CHARACTER_HEIGHT + 1, CHARACTER_HEIGHT + 2),
    )
    fill_box(
        body_scene,
        "gold",
        range(2, 4),
        range(2, 4),
        range(CHARACTER_HEIGHT + 2, CHARACTER_HEIGHT + 3),
    )


def build_accessory_headphones(body_scene: VoxelScene, _: VoxelScene) -> None:
    fill_box(
        body_scene,
        "gold",
        range(0, HEAD_WIDTH),
        range(2, 4),
        range(CHARACTER_HEIGHT + 1, CHARACTER_HEIGHT + 2),
    )
    fill_box(
        body_scene, "indigo", range(-1, 0), range(2, 4), range(HEAD_Z + 2, CHARACTER_HEIGHT + 1)
    )
    fill_box(
        body_scene,
        "indigo",
        range(HEAD_WIDTH, HEAD_WIDTH + 1),
        range(2, 4),
        range(HEAD_Z + 2, CHARACTER_HEIGHT + 1),
    )


def build_accessory_scarf(body_scene: VoxelScene, _: VoxelScene) -> None:
    fill_box(
        body_scene, "terra", range(0, HEAD_WIDTH), range(0, HEAD_DEPTH), range(HEAD_Z - 1, HEAD_Z)
    )
    fill_box(body_scene, "terra", range(3, 5), range(0, 1), range(TORSO_Z + 2, HEAD_Z - 1))


ACCESSORY_BUILDERS: dict[str, AccessoryBuilder] = {
    "none": build_accessory_none,
    "glasses_01": build_accessory_glasses,
    "beanie_01": build_accessory_beanie,
    "headphones_01": build_accessory_headphones,
    "scarf_01": build_accessory_scarf,
}
