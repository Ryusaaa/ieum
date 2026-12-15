from dataclasses import dataclass

from brand.icon.glyph_i import RING_WIDTH, GlyphMaterials, GlyphProportions, build_glyph_i
from brand.icon.palette import BACKGROUND_CREAM, BACKGROUND_INDIGO
from voxel_engine.camera import CameraAngles
from voxel_engine.scene import VoxelScene, fill_box

ISOMETRIC = CameraAngles(yaw_degrees=45, pitch_degrees=35.264)
THREE_QUARTER_FRONT = CameraAngles(yaw_degrees=18, pitch_degrees=16)
BRIDGE_VIEW = CameraAngles(yaw_degrees=35, pitch_degrees=30)
BRIDGE_DEPTH = 2
BRIDGE_DECK_Z = 0
BRIDGE_POST_Z = 1

INK_ON_GOLD = GlyphMaterials(ring="ink", bar="ink", plate="gold")
CREAM_ON_GOLD = GlyphMaterials(ring="cream", bar="cream", plate="gold")
INK_ON_SAND = GlyphMaterials(ring="ink", bar="ink", plate="sand")

CONCEPT_B_DEPTH = 3
SEATED_RING = 0
TRIMMED_PLATE = 0


@dataclass(frozen=True)
class IconConcept:
    key: str
    title: str
    scene: VoxelScene
    angles: CameraAngles
    background: str


def glyph_scene(proportions: GlyphProportions, materials: GlyphMaterials) -> VoxelScene:
    scene: VoxelScene = {}
    build_glyph_i(scene, proportions, materials)
    return scene


def bridge_scene() -> VoxelScene:
    scene: VoxelScene = {}
    bar_x = build_glyph_i(scene, GlyphProportions(depth=BRIDGE_DEPTH, gap=3), INK_ON_SAND)
    depth = range(BRIDGE_DEPTH)
    deck_layer = range(BRIDGE_DECK_Z, BRIDGE_DECK_Z + 1)
    fill_box(scene, "terra", range(RING_WIDTH, bar_x), depth, deck_layer)
    for post_x in (RING_WIDTH, bar_x - 1):
        post_layer = range(BRIDGE_POST_Z, BRIDGE_POST_Z + 1)
        fill_box(scene, "terra", range(post_x, post_x + 1), depth, post_layer)
    return scene


def concept_b_variant(key: str, title: str, bar_height: int, gap: int) -> IconConcept:
    proportions = GlyphProportions(
        depth=CONCEPT_B_DEPTH,
        gap=gap,
        bar_height=bar_height,
        ring_lift=SEATED_RING,
        plate_margin=TRIMMED_PLATE,
    )
    scene = glyph_scene(proportions, CREAM_ON_GOLD)
    return IconConcept(key, title, scene, THREE_QUARTER_FRONT, BACKGROUND_INDIGO)


CONCEPT_A = IconConcept(
    "a",
    "A  Huruf tegak isometrik",
    glyph_scene(GlyphProportions(depth=2, gap=1), INK_ON_GOLD),
    ISOMETRIC,
    BACKGROUND_CREAM,
)
CONCEPT_B = IconConcept(
    "b",
    "B  Huruf tebal 3/4 depan",
    glyph_scene(GlyphProportions(depth=CONCEPT_B_DEPTH, gap=1), CREAM_ON_GOLD),
    THREE_QUARTER_FRONT,
    BACKGROUND_INDIGO,
)
CONCEPT_C = IconConcept("c", "C  Huruf + jembatan", bridge_scene(), BRIDGE_VIEW, BACKGROUND_CREAM)

EXPLORATION_CONCEPTS = [CONCEPT_A, CONCEPT_B, CONCEPT_C]

CONCEPT_B2 = concept_b_variant(
    "b2", "B2  batang 11 (+1 atas), jarak 2, alas pas", bar_height=11, gap=2
)
FINAL_ICON_CONCEPT = CONCEPT_B2

PROPORTION_CONCEPTS = [
    IconConcept(
        "b",
        "B  acuan: batang 12, jarak 1, alas bertepi",
        CONCEPT_B.scene,
        THREE_QUARTER_FRONT,
        BACKGROUND_INDIGO,
    ),
    concept_b_variant("b1", "B1  batang 10 = cincin, jarak 2, alas pas", bar_height=10, gap=2),
    CONCEPT_B2,
    concept_b_variant("b3", "B3  batang 10 = cincin, jarak 3, alas pas", bar_height=10, gap=3),
]
