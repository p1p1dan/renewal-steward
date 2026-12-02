#!/usr/bin/env python3
"""Build Android launcher / adaptive icon assets from the Apple-style mark.

The composed brand icon lives in assets/brand/icon-apple-cards.png and is
copied to assets/icon/app_icon.png (legacy + web). Adaptive layers:

- background: the same indigo gradient (#1B2B86 → #5B8CFF) plus highlight
- foreground: stacked cards only, same geometry as the brand mark, already
  inside the center ~66% (72/108) adaptive safe zone so OEM masks do not
  clip the subject. Use adaptive_icon_foreground_inset: 0.
"""
from __future__ import annotations

import shutil
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

TOOL = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOL))

from render_brand_v2 import (  # noqa: E402
    SIZE,
    add_radial_highlight,
    draw_card,
    hex_to_rgb,
    icon_apple_cards,
    linear_gradient,
)

ROOT = TOOL.parent
ICON_DIR = ROOT / "assets" / "icon"
BRAND_ICON = ROOT / "assets" / "brand" / "icon-apple-cards.png"

# Android adaptive safe zone is the inner 72 dp of a 108 dp layer (~66.67%).
SAFE_RATIO = 72 / 108


def apple_background(size: int = SIZE) -> Image.Image:
    bg = linear_gradient(size, "#1B2B86", "#5B8CFF", angle_deg=155)
    sx = size / SIZE
    bg = add_radial_highlight(
        bg,
        cx=int(380 * sx),
        cy=int(280 * sx),
        radius=int(620 * sx),
        color=(180, 210, 255),
        strength=0.32,
    )
    return bg.convert("RGBA")


def apple_cards_foreground(size: int = SIZE) -> Image.Image:
    """Stacked cards on transparency, matching icon_apple_cards() geometry."""
    # Re-draw on a transparent canvas using the same numbers as the brand icon.
    # Those numbers already sit inside the 66% safe zone; we still measure and
    # (only if needed) shrink so shadows cannot spill outside it.
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))

    cw, ch, r = 560, 370, 78
    cx = SIZE // 2
    front_top = 390
    front = (cx - cw // 2, front_top, cx + cw // 2, front_top + ch)
    mid = (front[0], front[1] - 86, front[2], front[3] - 86)
    back = (front[0], front[1] - 172, front[2], front[3] - 172)

    draw_card(canvas, back, r, "#C4B5FD", shadow=True, shadow_off=(0, 16), shadow_blur=20, shadow_alpha=50)
    draw_card(canvas, mid, r, "#7DD3FC", shadow=True, shadow_off=(0, 18), shadow_blur=22, shadow_alpha=70)
    draw_card(canvas, front, r, "#FFFFFF", shadow=True, shadow_off=(0, 24), shadow_blur=30, shadow_alpha=95)

    face = ImageDraw.Draw(canvas)
    fx0, fy0 = front[0], front[1]
    bar_h, gap = 40, 40
    group_h = bar_h * 2 + gap
    y = fy0 + (ch - group_h) // 2
    x = fx0 + 64
    face.ellipse((x, y, x + bar_h, y + bar_h), fill=(125, 211, 252, 255))
    face.rounded_rectangle(
        (x + bar_h + 18, y + 6, x + bar_h + 18 + 280, y + bar_h - 6),
        radius=12,
        fill=(226, 232, 240, 255),
    )
    y2 = y + bar_h + gap
    face.ellipse((x, y2, x + bar_h, y2 + bar_h), fill=(196, 181, 253, 255))
    face.rounded_rectangle(
        (x + bar_h + 18, y2 + 6, x + bar_h + 18 + 220, y2 + bar_h - 6),
        radius=12,
        fill=(226, 232, 240, 255),
    )

    # Tight bbox of visible pixels (including soft shadows).
    alpha = canvas.split()[-1]
    # Treat very faint blur as empty so the bbox is the subject, not noise.
    tight = alpha.point(lambda v: 255 if v > 12 else 0)
    bbox = tight.getbbox()
    if bbox is None:
        raise RuntimeError("foreground cards produced an empty image")
    x0, y0, x1, y1 = bbox
    bw, bh = x1 - x0, y1 - y0
    safe = int(SIZE * SAFE_RATIO)
    # If the subject already fits, keep original placement so adaptive and
    # legacy icons match. Only shrink (never enlarge) if it overflows.
    if bw > safe or bh > safe:
        scale = min(safe / bw, safe / bh)
        cropped = canvas.crop(bbox)
        nw, nh = max(1, int(bw * scale)), max(1, int(bh * scale))
        cropped = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
        out = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        out.paste(cropped, ((SIZE - nw) // 2, (SIZE - nh) // 2), cropped)
        canvas = out

    if size != SIZE:
        canvas = canvas.resize((size, size), Image.Resampling.LANCZOS)
    return canvas


def main() -> None:
    ICON_DIR.mkdir(parents=True, exist_ok=True)
    if not BRAND_ICON.is_file():
        raise SystemExit(f"missing brand icon: {BRAND_ICON}")

    # 1) Legacy / web icon: copy the approved brand mark (keep the original).
    dest_icon = ICON_DIR / "app_icon.png"
    # Normalize to RGBA PNG so flutter_launcher_icons is happy, but pixels
    # come from the brand file, not a re-render.
    brand = Image.open(BRAND_ICON).convert("RGBA")
    brand.save(dest_icon, "PNG")

    bg = apple_background(SIZE)
    fg = apple_cards_foreground(SIZE)
    bg_path = ICON_DIR / "ic_launcher_background.png"
    fg_path = ICON_DIR / "ic_launcher_foreground.png"
    bg.save(bg_path, "PNG")
    fg.save(fg_path, "PNG")

    # Sanity: subject must sit inside the 66% square (and its inscribed circle
    # is even tighter at the corners; cards are rounded and well inside).
    alpha = fg.split()[-1].point(lambda v: 255 if v > 12 else 0)
    bbox = alpha.getbbox()
    x0, y0, x1, y1 = bbox
    margin = (SIZE - int(SIZE * SAFE_RATIO)) / 2
    inside = x0 >= margin - 1 and y0 >= margin - 1 and x1 <= SIZE - margin + 1 and y1 <= SIZE - margin + 1
    print(f"wrote {dest_icon} {brand.size}")
    print(f"wrote {bg_path} {bg.size}")
    print(f"wrote {fg_path} {fg.size}")
    print(f"foreground bbox={bbox} size={x1-x0}x{y1-y0} safe={int(SIZE*SAFE_RATIO)} margin={margin:.1f} inside_safe_square={inside}")

    # Composite preview (adaptive + circle/squircle crops) for visual check.
    preview_dir = Path("/tmp/icon-preview")
    preview_dir.mkdir(parents=True, exist_ok=True)
    composed = bg.copy()
    composed.alpha_composite(fg)
    composed.save(preview_dir / "adaptive-full.png")

    def mask_preview(src: Image.Image, name: str, kind: str, box_ratio: float | None = None) -> None:
        im = src.convert("RGBA").resize((512, 512), Image.Resampling.LANCZOS)
        m = Image.new("L", (512, 512), 0)
        d = ImageDraw.Draw(m)
        if kind == "circle":
            d.ellipse((0, 0, 511, 511), fill=255)
        else:
            # iOS-like squircle approximation
            d.rounded_rectangle((0, 0, 511, 511), radius=int(512 * 0.22), fill=255)
        out = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        out.paste(im, (0, 0), ImageChops.multiply(im.split()[-1], m) if False else m)
        # proper mask
        out = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        out.paste(im, mask=m)
        # also draw safe-zone guide as a faint ring on a side-by-side? skip
        out.save(preview_dir / name)

    # Adaptive as launched: OEM mask is typically a circle or squircle of the
    # FULL 108 layer (the 66% is the uncropped content area, not the mask size).
    mask_preview(composed, "adaptive-circle.png", "circle")
    mask_preview(composed, "adaptive-squircle.png", "squircle")
    # Show the 66% safe square on the full canvas
    guide = composed.copy()
    d = ImageDraw.Draw(guide)
    mrg = int((SIZE - SIZE * SAFE_RATIO) / 2)
    d.rectangle((mrg, mrg, SIZE - mrg, SIZE - mrg), outline=(255, 255, 0, 200), width=4)
    guide.resize((512, 512), Image.Resampling.LANCZOS).save(preview_dir / "adaptive-safe-guide.png")
    brand.resize((512, 512), Image.Resampling.LANCZOS).save(preview_dir / "legacy-512.png")
    print("previews in", preview_dir)


if __name__ == "__main__":
    main()
