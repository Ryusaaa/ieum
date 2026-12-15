from voxel_engine.scene import VoxelScene, fill_box

CHARACTER_HEIGHT = 16
HEAD_WIDTH = 6
HEAD_DEPTH = 6
HEAD_HEIGHT = 6
HEAD_Z = 10
TORSO_Z = 4
TORSO_HEIGHT = 6
LEGS_Z = 0
LEGS_HEIGHT = 4

TORSO_X = range(1, 5)
TORSO_Y = range(1, 5)
LEFT_ARM_X = range(0, 1)
RIGHT_ARM_X = range(5, 6)
ARM_Y = range(1, 4)
ARM_Z = range(TORSO_Z, HEAD_Z)
HAND_Z = range(TORSO_Z, TORSO_Z + 2)
LEFT_LEG_X = range(1, 3)
RIGHT_LEG_X = range(3, 5)
LEG_Y = range(1, 4)
SHOE_Z = range(0, 1)
PANTS_Z = range(1, TORSO_Z)


def build_base_body(
    scene: VoxelScene,
    skin: str = "skin_warm",
    shirt: str = "cream",
    pants: str = "indigo_dark",
    shoes: str = "shoe",
) -> None:
    fill_box(scene, skin, range(HEAD_WIDTH), range(HEAD_DEPTH), range(HEAD_Z, CHARACTER_HEIGHT))
    fill_box(scene, shirt, TORSO_X, TORSO_Y, range(TORSO_Z, HEAD_Z))
    for arm_x in (LEFT_ARM_X, RIGHT_ARM_X):
        fill_box(scene, shirt, arm_x, ARM_Y, range(TORSO_Z + 2, HEAD_Z))
        fill_box(scene, skin, arm_x, ARM_Y, HAND_Z)
    for leg_x in (LEFT_LEG_X, RIGHT_LEG_X):
        fill_box(scene, pants, leg_x, LEG_Y, PANTS_Z)
        fill_box(scene, shoes, leg_x, LEG_Y, SHOE_Z)
