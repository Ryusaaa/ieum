import json
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
TOKENS_JSON_PATH = ROOT_DIR / "assets" / "design_tokens.json"
DART_OUTPUT_PATH = ROOT_DIR / "app" / "lib" / "core" / "theme" / "generated_tokens.dart"
DART_HEADER = (
    "import 'package:flutter/material.dart';",
    "",
    "class GeneratedDesignTokens {",
    "  GeneratedDesignTokens._();",
)
NUMERIC_SECTIONS = (
    ("radius", "radius_{}", "double"),
    ("space", "space_{}", "double"),
    ("elevation", "elevation_{}", "double"),
    ("motion_ms", "motion_{}_ms", "int"),
)


def snake_to_camel(name: str) -> str:
    parts = name.split("_")
    return parts[0] + "".join(part.capitalize() for part in parts[1:])


def hex_to_dart_color(hex_value: str) -> str:
    return f"Color(0xFF{hex_value.strip().lstrip('#').upper()})"


def load_design_tokens(tokens_path: Path = TOKENS_JSON_PATH) -> dict[str, dict[str, object]]:
    return json.loads(tokens_path.read_text(encoding="utf-8"))


def dart_number(value: object, dart_type: str) -> str:
    return str(int(value)) if dart_type == "int" else str(float(value))


def color_lines(colors: dict[str, object]) -> list[str]:
    return [
        f"  static const Color {snake_to_camel(key)} = {hex_to_dart_color(str(value))};"
        for key, value in colors.items()
    ]


def numeric_lines(values: dict[str, object], name_pattern: str, dart_type: str) -> list[str]:
    return [
        f"  static const {dart_type} {snake_to_camel(name_pattern.format(key))} = "
        f"{dart_number(value, dart_type)};"
        for key, value in values.items()
    ]


def typography_lines(typography: dict[str, object]) -> list[str]:
    lines = []
    for key, value in typography.items():
        if isinstance(value, str):
            lines.append(f"  static const String {snake_to_camel(key)} = '{value}';")
        else:
            lines.append(f"  static const double {snake_to_camel('font_' + key)} = {float(value)};")
    return lines


def render_dart_tokens(tokens: dict[str, dict[str, object]]) -> str:
    sections = [color_lines(tokens["colors"])]
    sections.extend(
        numeric_lines(tokens[section], pattern, dart_type)
        for section, pattern, dart_type in NUMERIC_SECTIONS[:2]
    )
    sections.append(typography_lines(tokens["typography"]))
    sections.extend(
        numeric_lines(tokens[section], pattern, dart_type)
        for section, pattern, dart_type in NUMERIC_SECTIONS[2:]
    )
    lines = list(DART_HEADER)
    for section_lines in sections:
        lines.append("")
        lines.extend(section_lines)
    lines.extend(["}", ""])
    return "\n".join(lines)


def sync_design_tokens(
    tokens_path: Path = TOKENS_JSON_PATH,
    dart_output_path: Path = DART_OUTPUT_PATH,
) -> Path:
    dart_output_path.parent.mkdir(parents=True, exist_ok=True)
    dart_source = render_dart_tokens(load_design_tokens(tokens_path))
    dart_output_path.write_bytes(dart_source.encode("utf-8"))
    return dart_output_path


if __name__ == "__main__":
    sync_design_tokens()
