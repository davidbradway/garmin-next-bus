"""Draws the bus launcher icon at the sizes some watches need.

The 40x40 icon in resources/drawables is the original. Watches that need a
different size or palette get a redraw in resources-<watch>/. Run from the
repo root with Python and Pillow:

    python scripts/launcher_icons.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

# Icon size each watch asks for, from the compiler's launcher icon warnings.
SIZES = {
    "epix2": 60, "epix2pro42mm": 60, "epix2pro47mm": 60, "epix2pro51mm": 60,
    "fr265": 60, "fr265s": 60, "fr965": 65,
    "instinct3amoled45mm": 60, "instinct3amoled50mm": 60,
}
MONOCHROME_SIZES = {
    "instinct2": 62, "instinct2s": 54, "instinct2x": 62,
    "instinct3solar45mm": 62, "instinctcrossover": 26,
    "instincte40mm": 52, "instincte45mm": 62,
}
ORANGE = (255, 171, 0, 255)
BLACK = (0, 0, 0, 255)
WHITE = (255, 255, 253, 255)
GREY = (170, 170, 170, 255)
SS = 8  # supersampling, for smooth edges


def draw(size, monochrome=False):
    k = size * SS / 40  # shapes are laid out on the original 40x40 grid
    im = Image.new("RGBA", (size * SS, size * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    def box(x0, y0, x1, y1):
        return [round(x0 * k), round(y0 * k), round(x1 * k) - 1, round(y1 * k) - 1]

    wheels, body, headlights = (WHITE, WHITE, BLACK) if monochrome else (GREY, ORANGE, WHITE)
    for x in (9, 26):  # wheels, behind the body
        d.rounded_rectangle(box(x, 30, x + 5, 36), radius=1 * k, fill=wheels)
    d.rounded_rectangle(box(7, 5, 33, 32), radius=3 * k, fill=body)
    d.rounded_rectangle(box(10, 9, 30, 20), radius=1.5 * k, fill=BLACK)
    for x in (10, 24):  # headlights
        d.ellipse(box(x, 24, x + 6, 28), fill=headlights)
    im = im.resize((size, size), Image.LANCZOS)
    if monochrome:
        # Instinct launchers use a one-bit palette with separate transparency.
        threshold = [0] * 128 + [255] * 128
        alpha = im.getchannel("A").point(threshold)
        im = im.convert("L").point(threshold).convert("RGBA")
        im.putalpha(alpha)
    return im


XML = '<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n</drawables>\n'

for watch, size in {**SIZES, **MONOCHROME_SIZES}.items():
    out = Path(f"resources-{watch}/drawables")
    out.mkdir(parents=True, exist_ok=True)
    draw(size, watch in MONOCHROME_SIZES).save(out / "launcher_icon.png", optimize=True)
    (out / "drawables.xml").write_bytes(XML.encode())
    print(out / "launcher_icon.png", f"{size}x{size}")
