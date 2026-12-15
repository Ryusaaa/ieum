import pytest

from characters.avatar.assembly import AvatarConfig, assemble_avatar, is_compatible
from characters.avatar.base import CHARACTER_HEIGHT, build_base_body
from characters.avatar.expressions import EXPRESSION_NAMES
from characters.avatar.parts import ACCESSORY_BUILDERS, HAIR_BUILDERS, OUTFIT_BUILDERS
from characters.avatar.presets import AVATAR_PRESETS, BASE_DEFAULT, TUTOR_IEUM
from voxel_engine.scene import VoxelScene


def test_base_body_has_16_voxel_height() -> None:
    scene: VoxelScene = {}
    build_base_body(scene)
    zs = [z for _, _, z in scene]
    assert min(zs) == 0
    assert max(zs) + 1 == CHARACTER_HEIGHT


def test_incompatible_bun_combinations_are_rejected() -> None:
    assert not is_compatible("bun_01", "beanie_01")
    assert not is_compatible("bun_01", "headphones_01")
    with pytest.raises(ValueError, match="Incompatible"):
        assemble_avatar(AvatarConfig(name="bad", hair="bun_01", accessory="beanie_01"))


def test_all_presets_and_tutor_assemble_cleanly() -> None:
    for config in (BASE_DEFAULT, *AVATAR_PRESETS, TUTOR_IEUM):
        body, details = assemble_avatar(config)
        assert len(body) > 0
        assert len(details) > 0


def test_required_part_counts_match_stage_c_spec() -> None:
    assert len(HAIR_BUILDERS) == 4
    assert len([k for k in OUTFIT_BUILDERS if k != "tutor_01"]) == 4
    assert len([k for k in ACCESSORY_BUILDERS if k != "none"]) == 4
    assert len(EXPRESSION_NAMES) == 5
    assert len(AVATAR_PRESETS) == 3
