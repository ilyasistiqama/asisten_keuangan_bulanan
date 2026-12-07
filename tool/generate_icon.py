#!/usr/bin/env python3
"""Generates the Android launcher icons (adaptive + legacy), splash logos and a 512px store icon.

Run from the project root:  python3 tool/generate_icon.py
Requires Pillow. The design is drawn on the 108-unit adaptive-icon grid
(content kept inside the 66-unit safe circle) and supersampled for clean edges.
"""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"

# Brand gradient (matches brandGradient() in lib/app/theme.dart, light mode).
TOP_LEFT = (5, 150, 105)       # #059669 emerald
BOTTOM_RIGHT = (2, 132, 199)   # #0284C7 sky
WHITE = (255, 255, 255, 255)

SS = 8  # supersampling factor
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def gradient(size: int) -> Image.Image:
    """Diagonal top-left → bottom-right gradient."""
    small = 256
    img = Image.new("RGB", (small, small))
    px = img.load()
    for y in range(small):
        for x in range(small):
            t = (x + y) / (2 * (small - 1))
            px[x, y] = tuple(round(a + (b - a) * t) for a, b in zip(TOP_LEFT, BOTTOM_RIGHT))
    return img.resize((size, size), Image.BICUBIC).convert("RGBA")


def foreground(px: int) -> Image.Image:
    """White wallet glyph on transparent, 108-unit grid scaled to px."""
    n = px * SS
    u = n / 108  # one grid unit

    def box(x0, y0, x1, y1):
        return [x0 * u, y0 * u, x1 * u, y1 * u]

    layer = Image.new("RGBA", (n, n), (0, 0, 0, 0))

    # Card peeking out of the wallet, tilted, slightly translucent.
    card = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(card).rounded_rectangle(box(33, 30, 71, 52), radius=5 * u, fill=(255, 255, 255, 170))
    card = card.rotate(10, center=(52 * u, 44 * u), resample=Image.BICUBIC)
    layer.alpha_composite(card)

    # Wallet body.
    body = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(body)
    d.rounded_rectangle(box(28, 40, 76, 76), radius=9 * u, fill=WHITE)
    # Clasp tab extends past the right edge.
    d.rounded_rectangle(box(56, 50, 80, 66), radius=8 * u, fill=WHITE)

    # Cut-outs (transparent): a ring around the clasp so it reads as a separate tab,
    # and a seam line across the top of the body.
    cut = Image.new("L", (n, n), 0)
    c = ImageDraw.Draw(cut)
    c.rounded_rectangle(box(53, 47, 83, 69), radius=10 * u, outline=255, width=round(2.4 * u))
    c.ellipse(box(64.5, 54.5, 71.5, 61.5), fill=255)          # clasp button hole
    c.rounded_rectangle(box(33, 47, 50, 49.4), radius=1.2 * u, fill=255)  # seam
    layer.alpha_composite(body)
    layer.putalpha(ImageChops.subtract(layer.getchannel("A"), cut))

    return layer.resize((px, px), Image.LANCZOS)


def mask(px: int, shape: str) -> Image.Image:
    n = px * SS
    m = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(m)
    if shape == "circle":
        d.ellipse([0, 0, n - 1, n - 1], fill=255)
    else:  # rounded square, like most launchers draw legacy icons
        d.rounded_rectangle([0, 0, n - 1, n - 1], radius=n * 0.22, fill=255)
    return m.resize((px, px), Image.LANCZOS)


def legacy(px: int, shape: str) -> Image.Image:
    """Full icon: gradient + glyph. Legacy icons use the 72-unit visible area of the 108 grid."""
    full = round(px * 108 / 72)
    art = gradient(full)
    art.alpha_composite(foreground(full))
    off = (full - px) // 2
    art = art.crop((off, off, off + px, off + px))
    if shape:
        art.putalpha(mask(px, shape))
    return art


def main() -> None:
    for name, scale in DENSITIES.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(parents=True, exist_ok=True)
        fg = round(108 * scale)
        foreground(fg).save(folder / "ic_launcher_foreground.png", optimize=True)
        gradient(fg).convert("RGB").save(folder / "ic_launcher_background.png", optimize=True)
        size = round(48 * scale)
        legacy(size, "square").save(folder / "ic_launcher.png", optimize=True)
        legacy(size, "circle").save(folder / "ic_launcher_round.png", optimize=True)

        # Splash logo: the glyph on a 240dp canvas, the size Android 12+ draws splash icons at
        # (its 108-grid safe zone lands inside the 160dp circle the system may mask to).
        drawable = RES / f"drawable-{name}"
        drawable.mkdir(parents=True, exist_ok=True)
        foreground(round(240 * scale)).save(drawable / "splash_logo.png", optimize=True)

    store = ROOT / "assets/icon"
    store.mkdir(parents=True, exist_ok=True)
    legacy(512, None).convert("RGB").save(store / "play_store_512.png", optimize=True)  # Play Console masks it itself
    legacy(512, "square").save(store / "preview_rounded.png", optimize=True)
    # Same glyph for the Flutter side of the splash (drawn at 240 logical px; 4x for sharpness).
    foreground(960).save(store / "splash_logo.png", optimize=True)
    print("Icons written to", RES, "and", store)


if __name__ == "__main__":
    main()
