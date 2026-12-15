import json
from pathlib import Path

WCAG_AA_NORMAL = 4.5
WCAG_AA_LARGE = 3.0

CONTRAST_PAIRS = [
    ("indigo_deep on cream (primary text)", "indigo_deep", "cream"),
    ("cream on indigo_deep (dark card text)", "cream", "indigo_deep"),
    ("indigo_right on cream (secondary text)", "indigo_right", "cream"),
    ("indigo_left on cream (accent text)", "indigo_left", "cream"),
    ("indigo_top on cream (link/highlight)", "indigo_top", "cream"),
    ("indigo_deep on sand (secondary surface)", "indigo_deep", "sand"),
    ("indigo_deep on gold (badge text)", "indigo_deep", "gold"),
    ("indigo_deep on sage (progress text)", "indigo_deep", "sage"),
    ("cream on terracotta (action button)", "cream", "terracotta"),
    ("indigo_deep on terracotta (dark on action)", "indigo_deep", "terracotta"),
]


def srgb_channel(value: int) -> float:
    scaled = value / 255.0
    if scaled <= 0.03928:
        return scaled / 12.92
    return ((scaled + 0.055) / 1.055) ** 2.4


def relative_luminance(hex_color: str) -> float:
    digits = hex_color.lstrip("#")
    r, g, b = (int(digits[i : i + 2], 16) for i in (0, 2, 4))
    return 0.2126 * srgb_channel(r) + 0.7152 * srgb_channel(g) + 0.0722 * srgb_channel(b)


def contrast_ratio(fg_hex: str, bg_hex: str) -> float:
    l1 = relative_luminance(fg_hex)
    l2 = relative_luminance(bg_hex)
    lighter, darker = max(l1, l2), min(l1, l2)
    return (lighter + 0.05) / (darker + 0.05)


def dart_color_literal(hex_color: str) -> str:
    return f"Color(0xFF{hex_color.lstrip('#').upper()})"


def to_camel_case(snake: str) -> str:
    parts = snake.split("_")
    return parts[0] + "".join(p.capitalize() for p in parts[1:])


def generate_dart_tokens(tokens: dict, out_path: Path) -> None:
    colors: dict[str, str] = tokens["colors"]
    typography: dict[str, str] = tokens["typography"]
    lines = [
        "import 'package:flutter/material.dart';",
        "",
        "class IeumColors {",
        "  IeumColors._();",
        "",
    ]
    for name, hex_val in colors.items():
        lines.append(f"  static const Color {to_camel_case(name)} = {dart_color_literal(hex_val)};")
    lines.extend([
        "}",
        "",
        "class IeumTypography {",
        "  IeumTypography._();",
        "",
        f"  static const String uiFontFamily = '{typography['ui']}';",
        f"  static const String displayFontFamily = '{typography['display']}';",
        "  static const double titleSize = 24;",
        "  static const double headingSize = 18;",
        "  static const double bodySize = 15;",
        "  static const double captionSize = 12;",
        "}",
        "",
        "class IeumSpacing {",
        "  IeumSpacing._();",
        "",
        "  static const double xs = 4;",
        "  static const double sm = 8;",
        "  static const double md = 16;",
        "  static const double lg = 24;",
        "  static const double xl = 32;",
        "  static const double cardRadius = 12;",
        "}",
        "",
    ])
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text("\n".join(lines), encoding="utf-8")


def write_contrast_report(tokens: dict, report_path: Path) -> list[str]:
    colors: dict[str, str] = tokens["colors"]
    failures: list[str] = []
    lines = [
        "# Laporan Kontras WCAG (`assets/design_tokens.json`)",
        "",
        "| Pasangan | Foreground | Background | Rasio | AA Normal (>=4.5) | AA Besar (>=3.0) |",
        "|---|---|---|---|---|---|",
    ]
    for label, fg_key, bg_key in CONTRAST_PAIRS:
        fg_hex, bg_hex = colors[fg_key], colors[bg_key]
        ratio = contrast_ratio(fg_hex, bg_hex)
        aa_normal = "PASS" if ratio >= WCAG_AA_NORMAL else "FAIL"
        aa_large = "PASS" if ratio >= WCAG_AA_LARGE else "FAIL"
        if ratio < WCAG_AA_NORMAL:
            failures.append(f"{label} ({ratio:.2f}:1)")
        lines.append(
            f"| {label} | `{fg_hex}` | `{bg_hex}` | {ratio:.2f}:1 | {aa_normal} | {aa_large} |"
        )
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return failures


def main() -> None:
    root = Path(".")
    tokens = json.loads((root / "assets/design_tokens.json").read_text(encoding="utf-8"))
    generate_dart_tokens(tokens, root / "app/lib/theme/ieum_tokens.dart")
    failures = write_contrast_report(tokens, root / "docs/tech/WCAG_CONTRAST_REPORT.md")
    print(f"generated_tokens=app/lib/theme/ieum_tokens.dart wcag_aa_normal_failures={len(failures)}")
    for item in failures:
        print(f"FAIL: {item}")


if __name__ == "__main__":
    main()
