"""Generates KeySense tray and application icons.

These are drawn programmatically rather than generated as images because a
tray icon has to stay legible at 16x16 on both light and dark Windows
taskbars, which requires pixel-level control that image generation cannot
give. Illustration work belongs elsewhere.

Design constraints from the brief: the mark must not read as surveillance
software — no eye, no magnifying glass, no crosshair, no lock-and-key cliche.
The chosen mark is a key cap, with the tracking state shown by the glyph inside
it so the three states differ by shape and not only by colour.

    python tool/generate_icons.py
"""

from __future__ import annotations

import os
from PIL import Image, ImageDraw

OUT_TRAY = os.path.join("windows", "runner", "resources")
OUT_ASSETS = os.path.join("assets", "icons")

ACCENT = (124, 140, 248, 255)   # #7C8CF8
SUCCESS = (74, 222, 128, 255)   # #4ADE80
WARNING = (251, 191, 36, 255)   # #FBBF24
DANGER = (248, 113, 113, 255)   # #F87171
DARK = (15, 17, 21, 255)        # #0F1115

SIZES = [16, 20, 24, 32, 48, 64, 256]


def _keycap(draw: ImageDraw.ImageDraw, s: int, fill, outline=None) -> None:
    """Rounded square occupying most of the canvas."""
    pad = max(1, round(s * 0.09))
    radius = max(2, round(s * 0.22))
    draw.rounded_rectangle(
        [pad, pad, s - pad - 1, s - pad - 1],
        radius=radius,
        fill=fill,
        outline=outline,
        width=max(1, round(s / 16)),
    )


def _glyph_tracking(draw: ImageDraw.ImageDraw, s: int, color) -> None:
    """Filled centre dot — 'recording'."""
    r = max(1, round(s * 0.16))
    c = s / 2
    draw.ellipse([c - r, c - r, c + r, c + r], fill=color)


def _glyph_paused(draw: ImageDraw.ImageDraw, s: int, color) -> None:
    """Two vertical bars."""
    w = max(1, round(s * 0.09))
    h = round(s * 0.30)
    c = s / 2
    gap = max(1, round(s * 0.09))
    draw.rectangle([c - gap - w, c - h / 2, c - gap, c + h / 2], fill=color)
    draw.rectangle([c + gap, c - h / 2, c + gap + w, c + h / 2], fill=color)


def _glyph_error(draw: ImageDraw.ImageDraw, s: int, color) -> None:
    """Exclamation stroke plus dot."""
    w = max(1, round(s * 0.09))
    c = s / 2
    top = round(s * 0.32)
    bottom = round(s * 0.58)
    draw.rectangle([c - w / 2, top, c + w / 2, bottom], fill=color)
    r = max(1, round(w * 0.6))
    dy = round(s * 0.68)
    draw.ellipse([c - r, dy - r, c + r, dy + r], fill=color)


GLYPHS = {
    "tracking": (_glyph_tracking, ACCENT, DARK),
    "paused": (_glyph_paused, WARNING, DARK),
    "error": (_glyph_error, DANGER, DARK),
}


def render_tray(state: str, size: int) -> Image.Image:
    glyph, cap_color, glyph_color = GLYPHS[state]
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    _keycap(draw, size, cap_color)
    glyph(draw, size, glyph_color)
    return img


def render_app(size: int) -> Image.Image:
    """Application mark: a key cap whose face carries three ascending bars —
    a keyboard row read as a bar chart, which is what the product is."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    _keycap(draw, size, ACCENT)

    bar_w = max(1, round(size * 0.10))
    gap = max(1, round(size * 0.07))
    base = round(size * 0.68)
    heights = [0.16, 0.26, 0.36]
    total = bar_w * 3 + gap * 2
    x = (size - total) / 2

    for h in heights:
        top = base - round(size * h)
        draw.rounded_rectangle(
            [x, top, x + bar_w, base],
            radius=max(1, bar_w // 2),
            fill=DARK,
        )
        x += bar_w + gap
    return img


def save_ico(frames: list[Image.Image], path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    largest = max(frames, key=lambda f: f.size[0])
    largest.save(path, format="ICO",
                 sizes=[(f.size[0], f.size[1]) for f in frames])


def main() -> None:
    for state in GLYPHS:
        frames = [render_tray(state, s) for s in [16, 20, 24, 32, 48]]
        path = os.path.join(OUT_TRAY, f"tray_{state}.ico")
        save_ico(frames, path)
        print("wrote", path)

    app_frames = [render_app(s) for s in SIZES]
    app_path = os.path.join(OUT_TRAY, "app_icon.ico")
    save_ico(app_frames, app_path)
    print("wrote", app_path)

    os.makedirs(OUT_ASSETS, exist_ok=True)
    png = os.path.join(OUT_ASSETS, "keysense_mark.png")
    render_app(256).save(png)
    print("wrote", png)


if __name__ == "__main__":
    main()
