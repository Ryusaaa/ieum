from brand.icon.concepts import CONCEPT_B, PROPORTION_CONCEPTS
from brand.icon.glyph_i import (
    BAR_WIDTH,
    PLATE_Z,
    RING_HEIGHT,
    RING_WIDTH,
    GlyphMaterials,
    GlyphProportions,
    build_glyph_i,
)
from voxel_engine.scene import VoxelScene

MATERIALS = GlyphMaterials(ring="ring", bar="bar", plate="plate")


def build(proportions: GlyphProportions) -> tuple[VoxelScene, int]:
    scene: VoxelScene = {}
    bar_x = build_glyph_i(scene, proportions, MATERIALS)
    return scene, bar_x


def voxels_of(scene: VoxelScene, material: str) -> set[tuple[int, int, int]]:
    return {voxel for voxel, name in scene.items() if name == material}


def test_ring_has_an_open_counter() -> None:
    scene, _ = build(GlyphProportions(depth=1, gap=2, ring_lift=0))
    ring = voxels_of(scene, "ring")
    center_z = RING_HEIGHT // 2
    assert (RING_WIDTH // 2, 0, center_z) not in ring
    assert (0, 0, center_z) in ring
    assert (RING_WIDTH - 1, 0, center_z) in ring


def test_gap_columns_between_ring_and_bar_are_empty_above_plate() -> None:
    gap = 3
    scene, bar_x = build(GlyphProportions(depth=2, gap=gap, bar_height=10, ring_lift=0))
    assert bar_x == RING_WIDTH + gap
    occupied_columns = {x for x, _, z in scene if z > PLATE_Z}
    assert occupied_columns.isdisjoint(range(RING_WIDTH, bar_x))


def test_bar_height_and_width_follow_proportions() -> None:
    scene, bar_x = build(GlyphProportions(depth=2, gap=2, bar_height=11, ring_lift=0))
    bar = voxels_of(scene, "bar")
    assert {z for _, _, z in bar} == set(range(11))
    assert {x for x, _, _ in bar} == set(range(bar_x, bar_x + BAR_WIDTH))


def test_trimmed_plate_matches_glyph_footprint() -> None:
    scene, bar_x = build(GlyphProportions(depth=3, gap=2, ring_lift=0, plate_margin=0))
    plate = voxels_of(scene, "plate")
    assert {x for x, _, _ in plate} == set(range(bar_x + BAR_WIDTH))
    assert {y for _, y, _ in plate} == set(range(3))


def test_variants_keep_bar_no_taller_than_ring_plus_one() -> None:
    variants = [c for c in PROPORTION_CONCEPTS if c.key != CONCEPT_B.key]
    assert len(variants) >= 2
    for concept in variants:
        top_z = max(z for _, _, z in concept.scene)
        assert top_z + 1 <= RING_HEIGHT + 1
