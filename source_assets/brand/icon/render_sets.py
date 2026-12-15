from dataclasses import dataclass

from brand.icon.concepts import EXPLORATION_CONCEPTS, PROPORTION_CONCEPTS, IconConcept
from brand.icon.sheet_cells import EXPLORATION_COLUMNS, PROPORTION_COLUMNS, SheetColumn


@dataclass(frozen=True)
class RenderSet:
    concepts: list[IconConcept]
    columns: list[SheetColumn]
    sheet_file_name: str
    title: str
    subtitle: str


RENDER_SETS = {
    "exploration": RenderSet(
        EXPLORATION_CONCEPTS,
        EXPLORATION_COLUMNS,
        "ieum_icon_stageB_contact_sheet.png",
        "Ieum - Tahap B: tiga eksplorasi ikon (palet A + kontras B)",
        "Kolom 2-8 memakai area tampil adaptive icon Android (72dp dari 108dp)",
    ),
    "proportions": RenderSet(
        PROPORTION_CONCEPTS,
        PROPORTION_COLUMNS,
        "ieum_icon_stage_b_proportions_contact_sheet.png",
        "Ieum - Tahap B lanjutan: varian proporsi 이 pada konsep B (yaw 18°, pitch 16°)",
        "Kolom 2-9 memakai area tampil adaptive icon Android (72dp dari 108dp). "
        "Baris pertama = konsep B asal sebagai acuan.",
    ),
}
