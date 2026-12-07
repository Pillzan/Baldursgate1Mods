"""Build the mod's BG:EE / BG2:EE portraits from the source artwork.

Usage:
    python3 tools/make_portraits.py                      # every portrait set
    python3 tools/make_portraits.py source.png [out_dir] # Elara's set only

With no arguments every set in SETS is built into ED_Elara/portraits/. With a
source image the Elara set is built from it (the original behaviour; default
source Elara.png in the repository root). Requires Pillow (pip install Pillow).

Output (24-bit uncompressed BMP, the format the games read), per set with
resource prefix P (at most 7 characters, so the names fit in 8):
    PL.bmp  210x330  large  - character record, dialogue window
    PM.bmp  169x266  medium - character generation / selection screens
    PS.bmp   54x84   small  - party sidebar

The image is cropped to each target's aspect ratio, never stretched. The
crop boxes are given as fractions of the source so a new source image of a
different size can reuse them; adjust them if the face moves.
"""

import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "ED_Elara" / "portraits"

LARGE, MEDIUM, SMALL = (210, 330), (169, 266), (54, 84)

# Each set: source image (relative to the repository root), resource prefix,
# and per suffix: size, crop centre x (fraction of width), crop height
# (fraction of source height), crop top (fraction of source height).
SETS = [
    ("Elara.png", "ED#ELAR", [
        ("L", LARGE, 0.44, 1.00, 0.00),
        ("M", MEDIUM, 0.44, 1.00, 0.00),
        # Small: tighter crop on head and shoulders so the face stays readable.
        ("S", SMALL, 0.44, 0.62, 0.00),
    ]),
    # Ser Aldric Vane: ED#ACCU (SoA) and ED#ACCT (ToB) share this set.
    ("portraits/Ser Aldric Vane.png", "ED#ACCU", [
        ("L", LARGE, 0.45, 0.88, 0.00),
        ("M", MEDIUM, 0.45, 0.88, 0.00),
        ("S", SMALL, 0.45, 0.58, 0.02),
    ]),
    # Ammon Varrel: ED#VARR (SoA).
    ("portraits/Ammon Varrel.png", "ED#VARR", [
        ("L", LARGE, 0.54, 0.85, 0.00),
        ("M", MEDIUM, 0.54, 0.85, 0.00),
        ("S", SMALL, 0.54, 0.52, 0.03),
    ]),
    # Ishaq yn Dalaar, the Collector: ED#COLL (ToB).
    ("portraits/Ishaq yn Dalaar.png", "ED#COLL", [
        ("L", LARGE, 0.50, 0.88, 0.00),
        ("M", MEDIUM, 0.50, 0.88, 0.00),
        ("S", SMALL, 0.50, 0.60, 0.04),
    ]),
    # Corvin Hask: ED#HASK (BG1, and BG1 on EET).
    ("portraits/Corvin Hask.png", "ED#HASK", [
        ("L", LARGE, 0.53, 0.85, 0.00),
        ("M", MEDIUM, 0.53, 0.85, 0.00),
        ("S", SMALL, 0.53, 0.52, 0.02),
    ]),
]


def crop_box(src_w, src_h, size, centre_x, height_frac, top_frac):
    """Largest box of the target aspect ratio inside the requested region."""
    aspect = size[0] / size[1]
    h = round(src_h * height_frac)
    w = round(h * aspect)
    if w > src_w:  # source too narrow: use full width, shrink height
        w = src_w
        h = round(w / aspect)
    left = round(src_w * centre_x - w / 2)
    left = max(0, min(left, src_w - w))
    top = max(0, min(round(src_h * top_frac), src_h - h))
    return left, top, left + w, top + h


def build(src, prefix, crops, out):
    assert len(prefix) <= 7, f"prefix too long for an 8-character name: {prefix}"
    out.mkdir(parents=True, exist_ok=True)
    image = Image.open(src).convert("RGB")
    for suffix, size, cx, hf, tf in crops:
        name = prefix + suffix
        box = crop_box(image.width, image.height, size, cx, hf, tf)
        portrait = image.crop(box).resize(size, Image.Resampling.LANCZOS)
        target = out / f"{name}.bmp"
        portrait.save(target, format="BMP")  # 24-bit, uncompressed
        print(f"{target.name}: {size[0]}x{size[1]} from crop {box}")


def main():
    if len(sys.argv) > 1:
        _, prefix, crops = SETS[0]
        out = Path(sys.argv[2]) if len(sys.argv) > 2 else OUT
        build(Path(sys.argv[1]), prefix, crops, out)
        return
    for src, prefix, crops in SETS:
        build(ROOT / src, prefix, crops, OUT)


if __name__ == "__main__":
    main()
