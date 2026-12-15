from voxel_engine.scene import VoxelScene, fill_box
from world.palette import WorldObject

TILE_SIZE = 8
TILE_BASE_HEIGHT = 2
LETTER_Z = 2


def base_tile(base_mat: str, trim_mat: str) -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, base_mat, range(TILE_SIZE), range(TILE_SIZE), range(TILE_BASE_HEIGHT))
    for x in range(TILE_SIZE):
        scene[(x, 0, TILE_BASE_HEIGHT - 1)] = trim_mat
        scene[(x, TILE_SIZE - 1, TILE_BASE_HEIGHT - 1)] = trim_mat
    return scene


def stamp_pattern(scene: VoxelScene, pattern: list[str], mat: str, z: int = LETTER_Z) -> None:
    height = len(pattern)
    for row_index, row in enumerate(pattern):
        y = height - 1 - row_index
        for x, cell in enumerate(row):
            if cell == "X":
                scene[(x, y, z)] = mat


def consonant_tile() -> VoxelScene:
    scene = base_tile("cream", "sand")
    stamp_pattern(
        scene,
        [
            "........",
            ".XXXXXX.",
            ".XXXXXX.",
            ".....XX.",
            ".....XX.",
            ".....XX.",
            ".....XX.",
            "........",
        ],
        "indigo",
    )
    return scene


def vowel_tile() -> VoxelScene:
    scene = base_tile("cream", "sand")
    stamp_pattern(
        scene,
        [
            "........",
            "...XX...",
            "...XX...",
            "...XXXX.",
            "...XXXX.",
            "...XX...",
            "...XX...",
            "........",
        ],
        "terra",
    )
    return scene


def syllable_tile() -> VoxelScene:
    scene = base_tile("indigo", "indigo_dark")
    stamp_pattern(
        scene,
        [
            "........",
            ".XXX.X..",
            "...X.XX.",
            "...X.X..",
            ".XXXXX..",
            "..X..X..",
            ".XXX.X..",
            "........",
        ],
        "gold",
    )
    return scene


HANGUL_OBJECTS = [
    WorldObject("hangul_tile_consonant", "hangul", "Tile Konsonan (ㄱ)", consonant_tile()),
    WorldObject("hangul_tile_vowel", "hangul", "Tile Vokal (ㅏ)", vowel_tile()),
    WorldObject("hangul_tile_syllable", "hangul", "Tile Suku Kata (가)", syllable_tile()),
]
