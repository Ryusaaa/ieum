from characters.avatar.assembly import AvatarConfig

BASE_DEFAULT = AvatarConfig(
    name="base_default",
    skin="skin_warm",
    hair="short_01",
    hair_color="hair_ink",
    outfit="casual_01",
    accessory="none",
    expression="neutral",
)

AVATAR_PRESETS = [
    AvatarConfig(
        name="preset_01",
        skin="skin_warm",
        hair="parted_01",
        hair_color="hair_ink",
        outfit="hoodie_01",
        accessory="headphones_01",
        expression="happy",
    ),
    AvatarConfig(
        name="preset_02",
        skin="skin_light",
        hair="bob_01",
        hair_color="hair_chestnut",
        outfit="cardigan_01",
        accessory="glasses_01",
        expression="proud",
    ),
    AvatarConfig(
        name="preset_03",
        skin="skin_tan",
        hair="bun_01",
        hair_color="hair_caramel",
        outfit="hanbok_01",
        accessory="scarf_01",
        expression="neutral",
    ),
]

TUTOR_IEUM = AvatarConfig(
    name="tutor_ieum",
    skin="skin_warm",
    hair="parted_01",
    hair_color="hair_ink",
    outfit="tutor_01",
    accessory="glasses_01",
    expression="happy",
)
