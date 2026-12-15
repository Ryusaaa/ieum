from voxel_engine.scene import VoxelScene, fill_box
from world.palette import WorldObject


def vocab_book() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "indigo", range(0, 7), range(0, 8), range(0, 1))
    fill_box(scene, "cream", range(1, 7), range(1, 7), range(1, 3))
    fill_box(scene, "indigo", range(0, 1), range(0, 8), range(0, 4))
    fill_box(scene, "indigo", range(0, 7), range(0, 8), range(3, 4))
    fill_box(scene, "gold", range(2, 5), range(2, 6), range(4, 5))
    fill_box(scene, "terra", range(4, 6), range(0, 1), range(1, 3))
    return scene


def srs_flashcard() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "sand", range(0, 8), range(1, 7), range(0, 1))
    fill_box(scene, "cream", range(1, 9), range(0, 6), range(1, 2))
    fill_box(scene, "white", range(0, 8), range(0, 6), range(2, 3))
    fill_box(scene, "sage", range(1, 3), range(0, 2), range(3, 4))
    fill_box(scene, "terra", range(5, 7), range(0, 2), range(3, 4))
    fill_box(scene, "indigo", range(2, 6), range(3, 5), range(3, 4))
    return scene


def learning_path_node() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "indigo_dark", range(0, 8), range(0, 8), range(0, 1))
    fill_box(scene, "sage", range(1, 7), range(1, 7), range(1, 2))
    fill_box(scene, "cream", range(2, 6), range(2, 6), range(2, 3))
    fill_box(scene, "gold", range(3, 5), range(3, 5), range(3, 5))
    return scene


def progress_trophy() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "indigo_dark", range(1, 7), range(1, 7), range(0, 2))
    fill_box(scene, "gold", range(3, 5), range(3, 5), range(2, 4))
    fill_box(scene, "gold", range(2, 6), range(2, 6), range(4, 7))
    fill_box(scene, "gold", range(1, 2), range(3, 5), range(5, 7))
    fill_box(scene, "gold", range(6, 7), range(3, 5), range(5, 7))
    return scene


def tutor_chat_bubble() -> VoxelScene:
    scene: VoxelScene = {}
    fill_box(scene, "cream", range(1, 9), range(2, 5), range(2, 7))
    fill_box(scene, "cream", range(2, 4), range(2, 4), range(0, 2))
    fill_box(scene, "indigo", range(2, 4), range(1, 2), range(4, 5))
    fill_box(scene, "gold", range(4, 6), range(1, 2), range(4, 5))
    fill_box(scene, "terra", range(6, 8), range(1, 2), range(4, 5))
    return scene


LEARNING_OBJECTS = [
    WorldObject("vocab_book", "learning_objects", "Buku Kosakata", vocab_book()),
    WorldObject("srs_flashcard", "learning_objects", "Kartu Flashcard SRS", srs_flashcard()),
    WorldObject(
        "learning_path_node", "learning_objects", "Node Jalur Belajar", learning_path_node()
    ),
    WorldObject("progress_trophy", "learning_objects", "Piala Progres", progress_trophy()),
    WorldObject("tutor_chat_bubble", "learning_objects", "Balon AI Tutor", tutor_chat_bubble()),
]
