from typing import List

from stage_f_assets.avatar_rig import AvatarRigConfig, build_animated_avatar_spec
from voxel_engine.glb_animation import (
    AnimatedGlbSpec,
    GlbClip,
    GlbPart,
    GlbTrack,
    axis_angle_quat,
    part_local_translation,
)
from voxel_engine.palette import BrandColors
from voxel_engine.scene import VoxelScene


def _flame_spec() -> AnimatedGlbSpec:
    base = VoxelScene("flame_base")
    base.add_box(1, 0, 1, 6, 2, 5, BrandColors.TERRACOTTA_DARK)
    base.add_box(0, 2, 2, 8, 2, 3, BrandColors.TERRACOTTA)
    base.add_box(1, 4, 2, 6, 2, 3, BrandColors.TERRACOTTA)
    base.add_box(2, 6, 2, 4, 2, 2, BrandColors.TERRACOTTA)
    base.add_box(2, 1, 5, 4, 3, 1, BrandColors.GOLD)
    base.add_box(3, 4, 4, 2, 3, 1, BrandColors.GOLD)

    tip = VoxelScene("flame_tip")
    tip.add_box(3, 8, 2, 2, 2, 2, BrandColors.GOLD)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 6.0), parent=None),
        GlbPart("flame_base", base, (8.0, 0.0, 6.0), parent="rig_root"),
        GlbPart("flame_tip", tip, (8.0, 16.0, 6.0), parent="rig_root"),
    )
    tx, ty, tz = part_local_translation(parts, "flame_tip")
    clip = GlbClip(
        "pulse",
        (
            GlbTrack("flame_tip", "translation", (0.0, 0.35, 0.7), ((tx, ty, tz), (tx, ty + 0.09, tz), (tx, ty, tz))),
            GlbTrack("flame_tip", "scale", (0.0, 0.35, 0.7), ((1.0, 1.0, 1.0), (1.15, 1.25, 1.15), (1.0, 1.0, 1.0))),
        ),
    )
    return AnimatedGlbSpec("voxel_streak_flame", parts, (clip,))


def _mic_spec() -> AnimatedGlbSpec:
    body = VoxelScene("mic_body")
    body.add_box(2, 0, 2, 4, 1, 4, BrandColors.INDIGO_DEEP)
    body.add_box(3, 1, 3, 2, 3, 2, BrandColors.INDIGO_LEFT)
    body.add_box(2, 4, 2, 4, 5, 4, BrandColors.CREAM)
    body.add_box(3, 5, 5, 2, 3, 1, BrandColors.TERRACOTTA)

    left_bar = VoxelScene("bars_left")
    left_bar.add_box(0, 5, 3, 1, 3, 2, BrandColors.GOLD)
    right_bar = VoxelScene("bars_right")
    right_bar.add_box(7, 5, 3, 1, 3, 2, BrandColors.GOLD)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 8.0), parent=None),
        GlbPart("mic_body", body, (8.0, 0.0, 8.0), parent="rig_root"),
        GlbPart("bars_left", left_bar, (1.0, 13.0, 8.0), parent="rig_root"),
        GlbPart("bars_right", right_bar, (15.0, 13.0, 8.0), parent="rig_root"),
    )
    clip = GlbClip(
        "pulse",
        (
            GlbTrack("bars_left", "scale", (0.0, 0.3, 0.6), ((1.0, 0.7, 1.0), (1.0, 1.35, 1.0), (1.0, 0.7, 1.0))),
            GlbTrack("bars_right", "scale", (0.0, 0.3, 0.6), ((1.0, 1.3, 1.0), (1.0, 0.7, 1.0), (1.0, 1.3, 1.0))),
        ),
    )
    return AnimatedGlbSpec("voxel_mic_voice", parts, (clip,))


def _speaker_spec() -> AnimatedGlbSpec:
    body = VoxelScene("speaker_body")
    body.add_box(0, 2, 2, 2, 4, 4, BrandColors.INDIGO_DEEP)
    body.add_box(2, 1, 1, 2, 6, 6, BrandColors.INDIGO_LEFT)
    w_near = VoxelScene("wave_near")
    w_near.add_box(5, 2, 3, 1, 4, 2, BrandColors.GOLD)
    w_far = VoxelScene("wave_far")
    w_far.add_box(7, 1, 3, 1, 6, 2, BrandColors.TERRACOTTA)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 8.0), parent=None),
        GlbPart("speaker_body", body, (8.0, 0.0, 8.0), parent="rig_root"),
        GlbPart("wave_near", w_near, (11.0, 8.0, 8.0), parent="rig_root"),
        GlbPart("wave_far", w_far, (15.0, 8.0, 8.0), parent="rig_root"),
    )
    nx, ny, nz = part_local_translation(parts, "wave_near")
    fx, fy, fz = part_local_translation(parts, "wave_far")
    clip = GlbClip(
        "pulse",
        (
            GlbTrack("wave_near", "translation", (0.0, 0.4, 0.8), ((nx, ny, nz), (nx + 0.05, ny, nz), (nx, ny, nz))),
            GlbTrack("wave_far", "translation", (0.0, 0.4, 0.8), ((fx, fy, fz), (fx + 0.09, fy, fz), (fx, fy, fz))),
        ),
    )
    return AnimatedGlbSpec("voxel_speaker_sound", parts, (clip,))


def _chest_spec() -> AnimatedGlbSpec:
    base = VoxelScene("chest_base")
    base.add_box(0, 0, 0, 8, 4, 6, BrandColors.WOOD_WARM)
    base.add_box(3, 2, 6, 2, 2, 1, BrandColors.GOLD)
    lid = VoxelScene("chest_lid")
    lid.add_box(0, 4, 0, 8, 2, 6, BrandColors.WOOD_DARK)
    lid.add_box(1, 6, 1, 6, 1, 4, BrandColors.GOLD_DARK)
    lid.add_box(3, 4, 6, 2, 1, 1, BrandColors.GOLD)
    gem = VoxelScene("chest_gem")
    gem.add_box(3, 2, 2, 2, 2, 2, BrandColors.GOLD)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 6.0), parent=None),
        GlbPart("chest_base", base, (8.0, 0.0, 6.0), parent="rig_root"),
        GlbPart("chest_lid", lid, (8.0, 8.0, 0.0), parent="rig_root"),
        GlbPart("chest_gem", gem, (8.0, 6.0, 6.0), parent="rig_root"),
    )
    gx, gy, gz = part_local_translation(parts, "chest_gem")
    q0 = axis_angle_quat(1.0, 0.0, 0.0, 0.0)
    q_open = axis_angle_quat(1.0, 0.0, 0.0, -58.0)
    clip = GlbClip(
        "open",
        (
            GlbTrack("chest_lid", "rotation", (0.0, 0.5, 1.0, 1.4), (q0, q_open, q_open, q0)),
            GlbTrack("chest_gem", "translation", (0.0, 0.5, 1.0, 1.4), ((gx, gy, gz), (gx, gy + 0.25, gz), (gx, gy + 0.28, gz), (gx, gy, gz))),
        ),
    )
    return AnimatedGlbSpec("voxel_reward_chest", parts, (clip,))


def _trophy_spec() -> AnimatedGlbSpec:
    base = VoxelScene("trophy_base")
    base.add_box(1, 0, 1, 6, 1, 6, BrandColors.INDIGO_DEEP)
    base.add_box(2, 1, 2, 4, 1, 4, BrandColors.INDIGO_TOP)
    cup = VoxelScene("trophy_cup")
    cup.add_box(3, 2, 3, 2, 2, 2, BrandColors.GOLD_DARK)
    cup.add_box(1, 4, 2, 6, 4, 4, BrandColors.GOLD)
    cup.add_box(0, 5, 3, 1, 2, 2, BrandColors.GOLD_DARK)
    cup.add_box(7, 5, 3, 1, 2, 2, BrandColors.GOLD_DARK)
    spark = VoxelScene("trophy_spark")
    spark.add_box(3, 9, 3, 2, 2, 2, BrandColors.CREAM_LIGHT)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 8.0), parent=None),
        GlbPart("trophy_base", base, (8.0, 0.0, 8.0), parent="rig_root"),
        GlbPart("trophy_cup", cup, (8.0, 4.0, 8.0), parent="rig_root"),
        GlbPart("trophy_spark", spark, (8.0, 20.0, 8.0), parent="rig_root"),
    )
    cx, cy, cz = part_local_translation(parts, "trophy_cup")
    sx, sy, sz = part_local_translation(parts, "trophy_spark")
    q0 = axis_angle_quat(0.0, 1.0, 0.0, 0.0)
    clip = GlbClip(
        "celebrate",
        (
            GlbTrack("trophy_cup", "translation", (0.0, 0.6, 1.2), ((cx, cy, cz), (cx, cy + 0.05, cz), (cx, cy, cz))),
            GlbTrack("trophy_spark", "translation", (0.0, 0.6, 1.2), ((sx, sy, sz), (sx, sy + 0.12, sz), (sx, sy, sz))),
            GlbTrack("trophy_spark", "rotation", (0.0, 0.6, 1.2), (q0, axis_angle_quat(0.0, 1.0, 0.0, 180.0), axis_angle_quat(0.0, 1.0, 0.0, 360.0))),
        ),
    )
    return AnimatedGlbSpec("voxel_progress_trophy", parts, (clip,))


def _path_node_spec() -> AnimatedGlbSpec:
    podium = VoxelScene("node_podium")
    podium.add_box(0, 0, 0, 8, 1, 8, BrandColors.INDIGO_DEEP)
    podium.add_box(1, 1, 1, 6, 1, 6, BrandColors.SAGE)
    podium.add_box(2, 2, 2, 4, 1, 4, BrandColors.CREAM)
    crown = VoxelScene("node_crown")
    crown.add_box(3, 4, 3, 2, 2, 2, BrandColors.GOLD)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 8.0), parent=None),
        GlbPart("node_podium", podium, (8.0, 0.0, 8.0), parent="rig_root"),
        GlbPart("node_crown", crown, (8.0, 10.0, 8.0), parent="rig_root"),
    )
    kx, ky, kz = part_local_translation(parts, "node_crown")
    q0 = axis_angle_quat(0.0, 1.0, 0.0, 0.0)
    clip = GlbClip(
        "hover",
        (
            GlbTrack("node_crown", "translation", (0.0, 0.7, 1.4), ((kx, ky, kz), (kx, ky + 0.08, kz), (kx, ky, kz))),
            GlbTrack("node_crown", "rotation", (0.0, 0.7, 1.4), (q0, axis_angle_quat(0.0, 1.0, 0.0, 180.0), axis_angle_quat(0.0, 1.0, 0.0, 360.0))),
        ),
    )
    return AnimatedGlbSpec("voxel_learning_path_node", parts, (clip,))


def _chat_bubble_spec() -> AnimatedGlbSpec:
    bubble = VoxelScene("bubble_body")
    bubble.add_box(1, 0, 3, 2, 2, 2, BrandColors.CREAM)
    bubble.add_box(0, 2, 2, 8, 5, 4, BrandColors.CREAM_LIGHT)
    dot1 = VoxelScene("dot_1")
    dot1.add_box(1, 4, 6, 1, 1, 1, BrandColors.INDIGO_DEEP)
    dot2 = VoxelScene("dot_2")
    dot2.add_box(3, 4, 6, 1, 1, 1, BrandColors.TERRACOTTA)
    dot3 = VoxelScene("dot_3")
    dot3.add_box(5, 4, 6, 1, 1, 1, BrandColors.GOLD_DARK)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 8.0), parent=None),
        GlbPart("bubble_body", bubble, (8.0, 0.0, 8.0), parent="rig_root"),
        GlbPart("dot_1", dot1, (3.0, 9.0, 13.0), parent="rig_root"),
        GlbPart("dot_2", dot2, (7.0, 9.0, 13.0), parent="rig_root"),
        GlbPart("dot_3", dot3, (11.0, 9.0, 13.0), parent="rig_root"),
    )
    d1 = part_local_translation(parts, "dot_1")
    d2 = part_local_translation(parts, "dot_2")
    d3 = part_local_translation(parts, "dot_3")
    clip = GlbClip(
        "typing",
        (
            GlbTrack("dot_1", "translation", (0.0, 0.25, 0.5, 1.0), (d1, (d1[0], d1[1] + 0.07, d1[2]), d1, d1)),
            GlbTrack("dot_2", "translation", (0.0, 0.25, 0.5, 0.75, 1.0), (d2, d2, (d2[0], d2[1] + 0.07, d2[2]), d2, d2)),
            GlbTrack("dot_3", "translation", (0.0, 0.5, 0.75, 1.0), (d3, d3, (d3[0], d3[1] + 0.07, d3[2]), d3)),
        ),
    )
    return AnimatedGlbSpec("voxel_tutor_chat_bubble", parts, (clip,))


def _topik_listening_spec() -> AnimatedGlbSpec:
    stand = VoxelScene("listening_stand")
    stand.add_box(1, 0, 1, 6, 1, 6, BrandColors.INDIGO_DEEP)
    stand.add_box(1, 1, 3, 1, 5, 2, BrandColors.INDIGO_LEFT)
    stand.add_box(6, 1, 3, 1, 5, 2, BrandColors.INDIGO_LEFT)
    stand.add_box(1, 6, 3, 6, 1, 2, BrandColors.GOLD)
    cups = VoxelScene("listening_cups")
    cups.add_box(0, 2, 2, 1, 3, 4, BrandColors.TERRACOTTA)
    cups.add_box(7, 2, 2, 1, 3, 4, BrandColors.TERRACOTTA)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 8.0), parent=None),
        GlbPart("listening_stand", stand, (8.0, 0.0, 8.0), parent="rig_root"),
        GlbPart("listening_cups", cups, (8.0, 7.0, 8.0), parent="rig_root"),
    )
    clip = GlbClip(
        "pulse",
        (
            GlbTrack("listening_cups", "scale", (0.0, 0.4, 0.8), ((1.0, 1.0, 1.0), (1.06, 1.06, 1.06), (1.0, 1.0, 1.0))),
        ),
    )
    return AnimatedGlbSpec("voxel_topik_listening", parts, (clip,))


def _srs_flashcard_spec() -> AnimatedGlbSpec:
    base = VoxelScene("card_stack")
    base.add_box(0, 0, 0, 8, 1, 7, BrandColors.SAND)
    top = VoxelScene("card_top")
    top.add_box(0, 1, 1, 8, 1, 6, BrandColors.CREAM_LIGHT)
    top.add_box(1, 2, 2, 2, 1, 2, BrandColors.INDIGO_DEEP)
    top.add_box(3, 2, 4, 2, 1, 2, BrandColors.SAGE)
    top.add_box(5, 2, 2, 2, 1, 2, BrandColors.TERRACOTTA)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 7.0), parent=None),
        GlbPart("card_stack", base, (8.0, 0.0, 7.0), parent="rig_root"),
        GlbPart("card_top", top, (8.0, 2.0, 8.0), parent="rig_root"),
    )
    cx, cy, cz = part_local_translation(parts, "card_top")
    clip = GlbClip(
        "hover",
        (
            GlbTrack("card_top", "translation", (0.0, 0.6, 1.2), ((cx, cy, cz), (cx, cy + 0.06, cz), (cx, cy, cz))),
        ),
    )
    return AnimatedGlbSpec("voxel_srs_flashcard", parts, (clip,))


def _topik_target_spec() -> AnimatedGlbSpec:
    base = VoxelScene("target_base")
    base.add_box(1, 0, 1, 6, 1, 6, BrandColors.INDIGO_DEEP)
    base.add_box(1, 1, 2, 5, 5, 4, BrandColors.TERRACOTTA)
    base.add_box(2, 2, 6, 3, 3, 1, BrandColors.CREAM_LIGHT)
    base.add_box(3, 3, 7, 1, 1, 1, BrandColors.INDIGO_DEEP)
    crown = VoxelScene("target_crown")
    crown.add_box(3, 6, 3, 1, 1, 2, BrandColors.GOLD)

    parts = (
        GlbPart("rig_root", None, (8.0, 0.0, 8.0), parent=None),
        GlbPart("target_base", base, (8.0, 0.0, 8.0), parent="rig_root"),
        GlbPart("target_crown", crown, (7.0, 12.0, 8.0), parent="rig_root"),
    )
    cx, cy, cz = part_local_translation(parts, "target_crown")
    clip = GlbClip(
        "pulse",
        (
            GlbTrack("target_crown", "translation", (0.0, 0.4, 0.8), ((cx, cy, cz), (cx, cy - 0.03, cz), (cx, cy, cz))),
        ),
    )
    return AnimatedGlbSpec("voxel_topik_target", parts, (clip,))


def _sky_clouds_spec() -> AnimatedGlbSpec:
    cloud_l = VoxelScene("cloud_left")
    cloud_l.add_box(0, 2, 1, 6, 2, 3, BrandColors.CREAM_LIGHT)
    cloud_l.add_box(1, 4, 1, 4, 1, 2, BrandColors.CREAM)

    cloud_r = VoxelScene("cloud_right")
    cloud_r.add_box(15, 3, 2, 7, 2, 3, BrandColors.CREAM_LIGHT)
    cloud_r.add_box(17, 5, 2, 4, 1, 2, BrandColors.CREAM)

    orb = VoxelScene("sky_lantern_star")
    orb.add_box(10, 5, 2, 2, 2, 2, BrandColors.GOLD)

    parts = (
        GlbPart("rig_root", None, (22.0, 0.0, 5.0), parent=None),
        GlbPart("cloud_left", cloud_l, (6.0, 6.0, 5.0), parent="rig_root"),
        GlbPart("cloud_right", cloud_r, (37.0, 8.0, 7.0), parent="rig_root"),
        GlbPart("sky_lantern_star", orb, (22.0, 12.0, 6.0), parent="rig_root"),
    )
    lx, ly, lz = part_local_translation(parts, "cloud_left")
    rx, ry, rz = part_local_translation(parts, "cloud_right")
    sx, sy, sz = part_local_translation(parts, "sky_lantern_star")
    q0 = axis_angle_quat(0.0, 1.0, 0.0, 0.0)
    clip = GlbClip(
        "drift",
        (
            GlbTrack(
                "cloud_left",
                "translation",
                (0.0, 1.8, 3.6),
                ((lx, ly, lz), (lx + 0.22, ly + 0.07, lz), (lx, ly, lz)),
            ),
            GlbTrack(
                "cloud_right",
                "translation",
                (0.0, 1.8, 3.6),
                ((rx, ry, rz), (rx - 0.24, ry - 0.06, rz), (rx, ry, rz)),
            ),
            GlbTrack(
                "sky_lantern_star",
                "translation",
                (0.0, 1.8, 3.6),
                ((sx, sy, sz), (sx, sy + 0.14, sz), (sx, sy, sz)),
            ),
            GlbTrack(
                "sky_lantern_star",
                "rotation",
                (0.0, 1.8, 3.6),
                (
                    q0,
                    axis_angle_quat(0.0, 1.0, 0.0, 180.0),
                    axis_angle_quat(0.0, 1.0, 0.0, 360.0),
                ),
            ),
        ),
    )
    return AnimatedGlbSpec("voxel_sky_clouds", parts, (clip,))


def build_all_animated_glb_specs() -> List[AnimatedGlbSpec]:
    avatar_spec = build_animated_avatar_spec(
        "voxel_avatar_learner",
        AvatarRigConfig(
            hair_style="short_01",
            outfit="hoodie_01",
            expression="happy_arch",
            accessory="headphones_01",
        ),
        include_tutor_clips=False,
    )
    tutor_spec = build_animated_avatar_spec(
        "voxel_tutor_ieum",
        AvatarRigConfig(
            hair_style="parted_01",
            outfit="tutor_blazer",
            expression="happy",
            accessory="glasses_01",
        ),
        include_tutor_clips=True,
    )
    return [
        avatar_spec,
        tutor_spec,
        _streak_spec_alias(),
        _mic_spec(),
        _speaker_spec(),
        _trophy_spec(),
        _chest_spec(),
        _path_node_spec(),
        _chat_bubble_spec(),
        _topik_listening_spec(),
        _srs_flashcard_spec(),
        _topik_target_spec(),
        _sky_clouds_spec(),
    ]


def _streak_spec_alias() -> AnimatedGlbSpec:
    return _flame_spec()
