"""Overlay the 9:16 safe zones (REELS.md §3) on review stills.

usage: .venv/bin/python reels/safezone.py img.jpg [img.jpg ...]
Writes <img>_safe.jpg beside each image. Red = covered by platform UI, green box = safe area.
Coordinates are for 1080x1920 and scale with the image size.
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

SAFE = (80, 250, 940, 1440)  # x0, y0, x1, y1 at 1080x1920
CAPTION_BAND = (80, 1240, 940, 1440)


def overlay(path: Path) -> Path:
    im = Image.open(path).convert("RGB")
    w, h = im.size
    sx, sy = w / 1080, h / 1920
    box = lambda b: (b[0] * sx, b[1] * sy, b[2] * sx, b[3] * sy)
    tint = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(tint)
    x0, y0, x1, y1 = box(SAFE)
    red = (255, 40, 40, 90)
    for r in [(0, 0, w, y0), (0, y1, w, h), (0, y0, x0, y1), (x1, y0, w, y1)]:
        d.rectangle(r, fill=red)
    d.rectangle(box(CAPTION_BAND), outline=(255, 210, 0, 255), width=max(2, int(3 * sx)))
    d.rectangle((x0, y0, x1, y1), outline=(40, 255, 90, 255), width=max(2, int(4 * sx)))
    out = Image.alpha_composite(im.convert("RGBA"), tint).convert("RGB")
    dst = path.with_name(path.stem + "_safe.jpg")
    out.save(dst, quality=88)
    if abs(w / h - 9 / 16) > 0.01:
        print(f"! {path} is {w}x{h}, not 9:16")
    return dst


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for p in sys.argv[1:]:
        if p.endswith("_safe.jpg"):
            continue
        print(overlay(Path(p)))
