import argparse
from pathlib import Path

from brand.wordmark.render import (
    WORDMARK_TEXT,
    WORDMARK_VARIANTS,
    build_wordmark_preview,
    render_wordmark,
)


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Render Ieum Hangul wordmark using Do Hyeon.")
    parser.add_argument("output_dir", type=Path)
    return parser.parse_args()


def main() -> None:
    output_dir = parse_arguments().output_dir
    output_dir.mkdir(parents=True, exist_ok=True)
    rendered = []
    for variant in WORDMARK_VARIANTS:
        image = render_wordmark(WORDMARK_TEXT, variant.ink_hex)
        image.save(output_dir / f"ieum_wordmark_{variant.key}.png", optimize=True)
        rendered.append((variant, image))
    preview = build_wordmark_preview(rendered)
    preview_path = output_dir / "ieum_wordmark_preview.png"
    preview.save(preview_path, optimize=True)
    print(preview_path)


if __name__ == "__main__":
    main()
