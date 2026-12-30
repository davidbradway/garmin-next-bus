"""Draws the bus launcher icon at the sizes some watches need.

The 40x40 icon in resources/drawables is the original. Watches that want a
larger icon get a sharp redraw in resources-<watch>/ instead of a scaled-up
copy. Run from the repo root with Python and Pillow:

    python scripts/launcher_icons.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

# Icon size each watch asks for, from the compiler's launcher icon warnings.
SIZES = {
    "epix2": 60, "epix2pro42mm": 60, "epix2pro47mm": 60, "epix2pro51mm": 60,
    "fr265": 60, "fr265s": 60, "fr965": 65,
}
ORANGE = (255, 171, 0, 255)
BLACK = (0, 0, 0, 255)
WHITE = (255, 255, 253, 255)
GREY = (170, 170, 170, 255)
SS = 8  # supersampling, for smooth edges


def draw(size):
    k = size * SS / 40  # shapes are laid out on the original 40x40 grid
    im = Image.new("RGBA", (size * SS, size * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    def box(x0, y0, x1, y1):
        return [round(x0 * k), round(y0 * k), round(x1 * k) - 1, round(y1 * k) - 1]

    for x in (9, 26):  # wheels, behind the body
        d.rounded_rectangle(box(x, 30, x + 5, 36), radius=1 * k, fill=GREY)
    d.rounded_rectangle(box(7, 5, 33, 32), radius=3 * k, fill=ORANGE)
    d.rounded_rectangle(box(10, 9, 30, 20), radius=1.5 * k, fill=BLACK)
    for x in (10, 24):  # headlights
        d.ellipse(box(x, 24, x + 6, 28), fill=WHITE)
    return im.resize((size, size), Image.LANCZOS)


XML = '<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n</drawables>\n'

for watch, size in SIZES.items():
    out = Path(f"resources-{watch}/drawables")
    out.mkdir(parents=True, exist_ok=True)
    draw(size).save(out / "launcher_icon.png", optimize=True)
    (out / "drawables.xml").write_bytes(XML.encode())
    print(out / "launcher_icon.png", f"{size}x{size}")
