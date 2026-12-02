#!/usr/bin/env python3
"""Regenerate theme/icons from the AcreetionOS emblem.

The emblem is dark line art on white; the theme frame is #0b0f0c, so the
image is luminance-mapped the other way round: white -> frame color,
black -> accent #63ff9e. That yields green line art on the dark frame at
every size without hand-redrawing the mark.

Usage: python3 theme/make-icons.py [path/to/acreetionoslogo.png]
"""
import sys

from PIL import Image, ImageOps

ACENT = (99, 255, 158)   # #63ff9e, from acreetion-settings MINT_CSS
FRAME = (11, 15, 12)     # #0b0f0c
SIZES = (16, 32, 48, 128)


def main() -> None:
    src = sys.argv[1] if len(sys.argv) > 1 else \
        "/home/natalie/Downloads/acreetionoslogo.png"
    img = Image.open(src).convert("RGBA")
    # Flatten onto white first: the source ships without a real alpha channel
    # in some copies, and any transparency should read as background.
    bg = Image.new("RGBA", img.size, (255, 255, 255, 255))
    flat = Image.alpha_composite(bg, img).convert("L")

    mapped = ImageOps.colorize(flat, black=ACENT, white=FRAME)

    for size in SIZES:
        # Pad to square first so the emblem stays centered at every size;
        # it is wider than tall and a naive resize would crop the sides.
        w, h = mapped.size
        side = max(w, h)
        sq = Image.new("RGB", (side, side), FRAME)
        sq.paste(mapped, ((side - w) // 2, (side - h) // 2))
        sq.resize((size, size), Image.LANCZOS).save(
            f"theme/icons/icon{size}.png")
        print(f"wrote theme/icons/icon{size}.png")


if __name__ == "__main__":
    main()
