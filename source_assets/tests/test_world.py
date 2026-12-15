from world.hangul import HANGUL_OBJECTS, TILE_SIZE
from world.learning_objects import LEARNING_OBJECTS
from world.topik_objects import TOPIK_OBJECTS


def test_hangul_tiles_fit_8x8_footprint() -> None:
    assert len(HANGUL_OBJECTS) == 3
    for item in HANGUL_OBJECTS:
        xs = [x for x, _, _ in item.scene]
        ys = [y for _, y, _ in item.scene]
        assert min(xs) >= 0 and max(xs) < TILE_SIZE
        assert min(ys) >= 0 and max(ys) < TILE_SIZE


def test_learning_and_topik_objects_within_10_voxel_limit() -> None:
    assert len(LEARNING_OBJECTS) == 5
    assert len(TOPIK_OBJECTS) == 4
    for item in (*LEARNING_OBJECTS, *TOPIK_OBJECTS):
        xs = [x for x, _, _ in item.scene]
        ys = [y for _, y, _ in item.scene]
        zs = [z for _, _, z in item.scene]
        assert max(xs) - min(xs) + 1 <= 10
        assert max(ys) - min(ys) + 1 <= 10
        assert max(zs) - min(zs) + 1 <= 10
