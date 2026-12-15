from characters.avatar.base import HEAD_Z
from voxel_engine.scene import VoxelScene

FACE_Y = -1
EYE_Z = HEAD_Z * 2 + 5
MOUTH_Z = HEAD_Z * 2 + 2
LEFT_EYE_XS = (2, 3)
RIGHT_EYE_XS = (8, 9)
EXPRESSION_NAMES = ("neutral", "happy", "thinking", "surprised", "proud")


def place_eyes(scene: VoxelScene, z: int, height: int, material: str = "eye") -> None:
    for hx in (*LEFT_EYE_XS, *RIGHT_EYE_XS):
        for dz in range(height):
            scene[(hx, FACE_Y, z + dz)] = material


def add_blush(scene: VoxelScene) -> None:
    for hx in (1, 10):
        scene[(hx, FACE_Y, MOUTH_Z + 1)] = "blush"


def expression_neutral(scene: VoxelScene) -> None:
    place_eyes(scene, EYE_Z, 2)
    for hx in (5, 6):
        scene[(hx, FACE_Y, MOUTH_Z)] = "eye"


def expression_happy(scene: VoxelScene) -> None:
    for hx in (2, 3, 8, 9):
        scene[(hx, FACE_Y, EYE_Z + 1)] = "eye"
    for hx in (1, 4, 7, 10):
        scene[(hx, FACE_Y, EYE_Z)] = "eye"
    add_blush(scene)
    for hx in (4, 7):
        scene[(hx, FACE_Y, MOUTH_Z + 1)] = "eye"
    for hx in (5, 6):
        scene[(hx, FACE_Y, MOUTH_Z)] = "eye"


def expression_thinking(scene: VoxelScene) -> None:
    place_eyes(scene, EYE_Z, 2)
    for hx in (2, 3):
        scene[(hx, FACE_Y, EYE_Z + 3)] = "eye"
    for hx in (8, 9):
        scene[(hx, FACE_Y, EYE_Z + 4)] = "eye"
    for hx in (6, 7):
        scene[(hx, FACE_Y, MOUTH_Z)] = "eye"


def expression_surprised(scene: VoxelScene) -> None:
    place_eyes(scene, EYE_Z, 2)
    for hx in (5, 6):
        scene[(hx, FACE_Y, MOUTH_Z)] = "eye"
        scene[(hx, FACE_Y, MOUTH_Z + 1)] = "eye"


def expression_proud(scene: VoxelScene) -> None:
    for hx in (*LEFT_EYE_XS, *RIGHT_EYE_XS):
        scene[(hx, FACE_Y, EYE_Z)] = "eye"
    for hx in (2, 3, 8, 9):
        scene[(hx, FACE_Y, EYE_Z + 2)] = "eye"
    add_blush(scene)
    for hx in (4, 5, 6, 7):
        scene[(hx, FACE_Y, MOUTH_Z)] = "eye"
    scene[(8, FACE_Y, MOUTH_Z + 1)] = "eye"


EXPRESSION_BUILDERS = {
    "neutral": expression_neutral,
    "happy": expression_happy,
    "thinking": expression_thinking,
    "surprised": expression_surprised,
    "proud": expression_proud,
}


def build_expression(scene: VoxelScene, expression: str) -> None:
    EXPRESSION_BUILDERS[expression](scene)
