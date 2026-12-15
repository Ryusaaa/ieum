from voxel_engine.scene import VoxelScene, fill_box
from world.palette import WorldObject


def topik_listening() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "indigo_dark", range(1, 7), range(1, 7), range(0, 1))
    fill_box(scene, "indigo", range(1, 2), range(2, 6), range(1, 5))
    fill_box(scene, "indigo", range(6, 7), range(2, 6), range(1, 5))
    fill_box(scene, "terra", range(0, 1), range(3, 5), range(1, 4))
    fill_box(scene, "terra", range(7, 8), range(3, 5), range(1, 4))
    fill_box(scene, "gold", range(1, 7), range(3, 5), range(5, 6))
    return scene


def topik_reading() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "cream", range(0, 7), range(0, 8), range(0, 2))
    fill_box(scene, "indigo", range(1, 6), range(5, 6), range(2, 3))
    fill_box(scene, "indigo", range(1, 5), range(3, 4), range(2, 3))
    fill_box(scene, "slate", range(4, 7), range(0, 3), range(2, 3))
    fill_box(scene, "gold", range(5, 6), range(1, 2), range(3, 4))
    return scene


def topik_writing() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "cream", range(0, 8), range(0, 8), range(0, 1))
    for x in (1, 3, 5):
        fill_box(scene, "sand", range(x, x + 1), range(1, 7), range(1, 2))
    fill_box(scene, "terra", range(5, 7), range(1, 3), range(2, 7))
    fill_box(scene, "gold", range(5, 7), range(1, 3), range(7, 8))
    return scene


def topik_timer_target() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "indigo_dark", range(1, 7), range(1, 7), range(0, 1))
    fill_box(scene, "terra", range(1, 7), range(2, 6), range(1, 7))
    fill_box(scene, "cream", range(2, 6), range(1, 2), range(2, 6))
    fill_box(scene, "indigo", range(3, 4), range(0, 1), range(3, 5))
    fill_box(scene, "indigo", range(3, 5), range(0, 1), range(3, 4))
    fill_box(scene, "gold", range(3, 5), range(3, 5), range(7, 8))
    return scene


TOPIK_OBJECTS = [
    WorldObject("topik_listening_object", "topik_objects", "TOPIK Listening", topik_listening()),
    WorldObject("topik_reading_object", "topik_objects", "TOPIK Reading", topik_reading()),
    WorldObject("topik_writing_object", "topik_objects", "TOPIK Writing", topik_writing()),
    WorldObject(
        "topik_timer_target", "topik_objects", "TOPIK Timer & Target", topik_timer_target()
    ),
]
