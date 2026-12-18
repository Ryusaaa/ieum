import shutil
from pathlib import Path

import numpy as np
from PIL import Image

from voxel_engine.palette import BrandColors, RgbColor, face_shades, shade_rgb

LEGACY_ARCHIVE_RELATIVE = Path("assets/_archive_deprecated/v0_2_3_bright_palette")
REMAPPED_DIRECTORIES = (
    Path("characters"),
    Path("world/hangul"),
    Path("world/learning_objects"),
    Path("world/topik_objects"),
    Path("ui/icons"),
)
REMAPPED_SUFFIXES = (".png", ".webp")
WEBP_QUALITY = 90
WEBP_METHOD = 6
DISTANCE_EXPONENT = 4.0
DISTANCE_EPSILON = 1e-6
COLOR_CHUNK_SIZE = 8192
LEGACY_HIGHLIGHT_FACTORS = (1.15, 1.3)

LEGACY_TO_MUTED_ANCHORS: tuple[tuple[RgbColor, RgbColor], ...] = (
    ((242, 221, 180), BrandColors.CREAM),
    ((252, 244, 227), BrandColors.CREAM_LIGHT),
    ((216, 180, 126), BrandColors.SAND),
    ((176, 126, 82), BrandColors.WOOD_WARM),
    ((128, 86, 52), BrandColors.WOOD_DARK),
    ((76, 94, 168), BrandColors.INDIGO_TOP),
    ((51, 67, 138), BrandColors.INDIGO_LEFT),
    ((34, 47, 102), BrandColors.INDIGO_RIGHT),
    ((31, 42, 86), BrandColors.INDIGO_DEEP),
    ((201, 74, 56), BrandColors.TERRACOTTA),
    ((160, 56, 40), BrandColors.TERRACOTTA_DARK),
    ((233, 196, 106), BrandColors.GOLD),
    ((196, 152, 52), BrandColors.GOLD_DARK),
    ((138, 174, 132), BrandColors.SAGE),
    ((96, 134, 92), BrandColors.SAGE_DARK),
    ((236, 198, 158), BrandColors.SKIN_WARM),
    ((27, 35, 64), BrandColors.HAIR_NAVY),
    ((30, 34, 48), BrandColors.SHOE_DARK),
    ((26, 30, 48), BrandColors.EYE_INK),
    ((224, 122, 122), BrandColors.BLUSH_CORAL),
    ((28, 35, 68), BrandColors.INK),
    ((255, 255, 255), BrandColors.WHITE),
    ((64, 48, 42), BrandColors.HAIR_ESPRESSO),
)


def anchor_shades(color: RgbColor) -> list[RgbColor]:
    highlights = [shade_rgb(color, factor) for factor in LEGACY_HIGHLIGHT_FACTORS]
    return [*face_shades(color), *highlights]


def anchor_pairs() -> list[tuple[RgbColor, RgbColor]]:
    pairs = list(LEGACY_TO_MUTED_ANCHORS)
    for legacy, muted in LEGACY_TO_MUTED_ANCHORS:
        pairs.extend(zip(anchor_shades(legacy), anchor_shades(muted)))
    return pairs


def expanded_anchor_arrays() -> tuple[np.ndarray, np.ndarray]:
    unique_pairs: dict[RgbColor, RgbColor] = {}
    for legacy, muted in anchor_pairs():
        unique_pairs.setdefault(legacy, muted)
    return (
        np.array(list(unique_pairs.keys()), dtype=np.float64),
        np.array(list(unique_pairs.values()), dtype=np.float64),
    )


def remap_colors(colors: np.ndarray, legacy: np.ndarray, muted: np.ndarray) -> np.ndarray:
    offsets = muted - legacy
    chunks = []
    for start in range(0, len(colors), COLOR_CHUNK_SIZE):
        chunk = colors[start : start + COLOR_CHUNK_SIZE]
        distances = np.linalg.norm(chunk[:, None, :] - legacy[None, :, :], axis=2)
        weights = 1.0 / (distances**DISTANCE_EXPONENT + DISTANCE_EPSILON)
        weights /= weights.sum(axis=1, keepdims=True)
        chunks.append(chunk + weights @ offsets)
    shifted = np.concatenate(chunks) if chunks else colors
    return np.clip(np.rint(shifted), 0, 255).astype(np.uint8)


def remap_image(image: Image.Image, legacy: np.ndarray, muted: np.ndarray) -> Image.Image:
    rgba = np.array(image.convert("RGBA"))
    rgb = rgba[:, :, :3].reshape(-1, 3)
    unique_colors, inverse = np.unique(rgb, axis=0, return_inverse=True)
    remapped = remap_colors(unique_colors.astype(np.float64), legacy, muted)
    rgba[:, :, :3] = remapped[inverse.reshape(-1)].reshape(rgba.shape[0], rgba.shape[1], 3)
    return Image.fromarray(rgba, mode="RGBA")


def save_remapped(image: Image.Image, target: Path) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.suffix == ".webp":
        image.save(target, format="WEBP", quality=WEBP_QUALITY, method=WEBP_METHOD)
        return
    image.save(target, format="PNG", optimize=True)


def legacy_sources(archive_root: Path) -> list[Path]:
    sources: list[Path] = []
    for directory in REMAPPED_DIRECTORIES:
        for path in sorted((archive_root / directory).rglob("*")):
            if path.suffix in REMAPPED_SUFFIXES:
                sources.append(path)
    return sources


def remap_static_sprites(repo_root: Path) -> list[Path]:
    archive_root = repo_root / LEGACY_ARCHIVE_RELATIVE
    legacy, muted = expanded_anchor_arrays()
    written: list[Path] = []
    for source in legacy_sources(archive_root):
        relative = source.relative_to(archive_root)
        target = repo_root / "assets" / relative
        with Image.open(source) as legacy_image:
            save_remapped(remap_image(legacy_image, legacy, muted), target)
        runtime_copy = repo_root / "app" / "assets" / relative
        if target.suffix == ".webp" and runtime_copy.exists():
            shutil.copy2(target, runtime_copy)
        written.append(target)
    return written
