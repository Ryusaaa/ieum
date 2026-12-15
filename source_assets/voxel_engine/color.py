RGB = tuple[int, int, int]


def hex_to_rgb(hex_color: str) -> RGB:
    digits = hex_color.lstrip("#")
    red, green, blue = (int(digits[start : start + 2], 16) for start in (0, 2, 4))
    return red, green, blue


def darken(rgb: RGB, factor: float) -> RGB:
    red, green, blue = (max(0, int(channel * factor)) for channel in rgb)
    return red, green, blue
