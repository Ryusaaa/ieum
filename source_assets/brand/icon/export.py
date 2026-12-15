from pathlib import Path

from PIL import Image

from brand.icon.adaptive_layers import background_layer, monochrome_layer
from brand.icon.icon_render import RenderedIcon

PLAY_STORE_SIZE = 512


def icon_file_path(output_dir: Path, concept_key: str, layer_name: str) -> Path:
    return output_dir / f"ieum_icon_concept_{concept_key}_{layer_name}.png"


def save_icon_layers(output_dir: Path, icon: RenderedIcon) -> None:
    key = icon.concept.key
    icon.master.convert("RGB").save(icon_file_path(output_dir, key, "master"), optimize=True)
    icon.foreground.save(icon_file_path(output_dir, key, "foreground"), optimize=True)
    background = background_layer(icon.concept.background)
    background.save(icon_file_path(output_dir, key, "background"), optimize=True)
    monochrome = monochrome_layer(icon.object_layer)
    monochrome.save(icon_file_path(output_dir, key, "monochrome"), optimize=True)


def save_final_icon(output_dir: Path, icon: RenderedIcon) -> list[Path]:
    master_rgb = icon.master.convert("RGB")
    play_store = master_rgb.resize((PLAY_STORE_SIZE, PLAY_STORE_SIZE), Image.LANCZOS)
    outputs = {
        output_dir / "ieum_app_icon_master.png": master_rgb,
        output_dir / "ieum_launcher_foreground.png": icon.foreground,
        output_dir / "ieum_launcher_background.png": background_layer(icon.concept.background),
        output_dir / "ieum_launcher_monochrome.png": monochrome_layer(icon.object_layer),
        output_dir / "ieum_play_store_512.png": play_store,
    }
    for path, image in outputs.items():
        image.save(path, optimize=True)
    return list(outputs)
