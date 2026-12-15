from dataclasses import dataclass

from PIL import Image

from brand.icon.adaptive_layers import composite_master, foreground_layer
from brand.icon.concepts import IconConcept
from brand.icon.palette import ICON_PALETTE
from brand.icon.safe_zone import fit_layers_to_safe_zone
from voxel_engine.render_settings import RenderSettings, ShadowSettings
from voxel_engine.scene_render import render_scene_layers


@dataclass(frozen=True)
class RenderedIcon:
    concept: IconConcept
    master: Image.Image
    foreground: Image.Image
    object_layer: Image.Image


def render_icon(concept: IconConcept) -> RenderedIcon:
    object_layer, shadow_layer = render_scene_layers(
        concept.scene, ICON_PALETTE, concept.angles, RenderSettings(), ShadowSettings()
    )
    object_layer, shadow_layer = fit_layers_to_safe_zone(object_layer, shadow_layer)
    return RenderedIcon(
        concept=concept,
        master=composite_master(concept.background, shadow_layer, object_layer),
        foreground=foreground_layer(shadow_layer, object_layer),
        object_layer=object_layer,
    )
