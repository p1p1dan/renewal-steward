#!/usr/bin/env python3
"""Render 续费管家 brand marks to SVG + PNG previews."""
from __future__ import annotations

import math
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path("/workspace/renewal-steward/assets/brand")
OUT.mkdir(parents=True, exist_ok=True)

TEAL = "#0F6E6B"
TEAL_DEEP = "#0B5552"
TEAL_MID = "#14807B"
CREAM = "#F4F7F6"
GOLD = "#D4B07A"
INK = "#12211F"


def polar(cx: float, cy: float, r: float, deg: float) -> tuple[float, float]:
    rad = math.radians(deg)
    return cx + r * math.cos(rad), cy + r * math.sin(rad)


def add_vec(p, ang, mag) -> tuple[float, float]:
    rad = math.radians(ang)
    return p[0] + mag * math.cos(rad), p[1] + mag * math.sin(rad)


def fmt(pt: tuple[float, float]) -> str:
    return f"{pt[0]:.3f} {pt[1]:.3f}"


def arc_cmd(r: float, large: int, sweep: int, pt: tuple[float, float]) -> str:
    return f"A {r:.3f} {r:.3f} 0 {large} {sweep} {fmt(pt)}"


def annular_arrow_path(
    cx: float,
    cy: float,
    r: float,
    sw: float,
    tail_ang: float,
    tip_ang: float,
    *,
    clockwise: bool = True,
    head_len: float | None = None,
    head_width: float | None = None,
) -> str:
    """Closed filled path: thick circular arrow with a blended head and round tail."""
    head_len = head_len if head_len is not None else sw * 1.55
    head_width = head_width if head_width is not None else sw * 1.35
    ro, ri = r + sw / 2, r - sw / 2
    # Angular length of the head along the centerline
    dtheta = math.degrees(head_len / r)
    if clockwise:
        shaft_end = (tip_ang - dtheta) % 360
    else:
        shaft_end = (tip_ang + dtheta) % 360

    # Sweep of the shaft (tail -> shaft_end)
    def span_cw(a, b):
        return (b - a) % 360

    shaft_span = span_cw(tail_ang, shaft_end) if clockwise else span_cw(shaft_end, tail_ang)
    large_shaft = 1 if shaft_span > 180 else 0
    sweep_out = 1 if clockwise else 0
    sweep_in = 0 if clockwise else 1

    tail_outer = polar(cx, cy, ro, tail_ang)
    tail_inner = polar(cx, cy, ri, tail_ang)
    se_outer = polar(cx, cy, ro, shaft_end)
    se_inner = polar(cx, cy, ri, shaft_end)
    # Centerline at shaft end and tip
    se = polar(cx, cy, r, shaft_end)
    tip = polar(cx, cy, r, tip_ang)
    # Extend tip a touch along tangent so it feels sharp, not clipped
    tangent = (tip_ang + 90) if clockwise else (tip_ang - 90)
    tip = add_vec(tip, tangent, sw * 0.12)

    # Wings: perpendicular to tangent at shaft_end, wider than the stroke
    # Outward radial is shaft_end itself
    outward = shaft_end
    wing_out = add_vec(se, outward, head_width / 2)
    wing_in = add_vec(se, outward + 180, head_width / 2)

    # Round tail cap: half-circle from tail_inner to tail_outer, sweeping outward
    # Center is tail on centerline; radius sw/2. Sweep away from the shaft.
    # From tail_inner to tail_outer, going the long? It's a 180° cap.
    # If clockwise shaft, the cap should go counter-clockwise around the tail
    # (outside the ring) from inner to outer when we close the path at the end...
    # Path order: start tail_outer -> outer arc -> wing_out -> tip -> wing_in ->
    # maybe se_inner -> inner arc back to tail_inner -> cap to tail_outer.
    # When arriving at tail_inner, cap goes from inner to outer around the tail,
    # sweeping the outward side: if shaft is clockwise, outward cap sweep is
    # clockwise from inner? Tail at angle θ. Inner point is toward center.
    # Outward semicircle: from inner, going the side opposite the shaft.
    # Shaft leaves the tail clockwise, so the cap should be the CCW semicircle
    # if we travel inner->outer... let's use a 180 arc with sweep=1 or 0 and check.

    # Line from se_inner to wing_in may be short; include se_outer -> wing_out similarly.
    d = (
        f"M {fmt(tail_outer)} "
        f"{arc_cmd(ro, large_shaft, sweep_out, se_outer)} "
        f"L {fmt(wing_out)} "
        f"L {fmt(tip)} "
        f"L {fmt(wing_in)} "
        f"L {fmt(se_inner)} "
        f"{arc_cmd(ri, large_shaft, sweep_in, tail_inner)} "
        f"{arc_cmd(sw / 2, 0, 1 if clockwise else 0, tail_outer)} "
        "Z"
    )
    return d


def bg_defs() -> str:
    return f"""
  <defs>
    <radialGradient id="bg" cx="40%" cy="34%" r="78%">
      <stop offset="0%" stop-color="{TEAL_MID}"/>
      <stop offset="100%" stop-color="{TEAL_DEEP}"/>
    </radialGradient>
  </defs>
  <rect width="1024" height="1024" fill="url(#bg)"/>
"""


def svg_wrap(inner: str, background: bool = True) -> str:
    body = (bg_defs() if background else "") + inner
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
{body}
</svg>
'''


def mark_a() -> str:
    cx, cy, r, sw = 512.0, 526.0, 302.0, 74.0
    # Clockwise tail at 30° (right-down), tip at 318° (upper-right)
    path = annular_arrow_path(
        cx, cy, r, sw, tail_ang=30.0, tip_ang=318.0,
        clockwise=True, head_len=sw * 1.48, head_width=sw * 1.28,
    )
    bw, bh, gap = 250.0, 44.0, 40.0
    total_h = bh * 3 + gap * 2
    x = cx - bw / 2
    y0 = cy - total_h / 2 + 4
    bars = []
    for i, color in enumerate((GOLD, CREAM, CREAM)):
        y = y0 + i * (bh + gap)
        bars.append(
            f'<rect x="{x:.2f}" y="{y:.2f}" width="{bw:.2f}" height="{bh:.2f}" rx="{bh/2:.2f}" fill="{color}"/>'
        )
    return f"""
  <path d="{path}" fill="{CREAM}"/>
  {''.join(bars)}
"""


def rounded_rect_polyline_angles():
    """Not used; kept as a note."""
    return None


def mark_b() -> str:
    """Same renewal ring as A, with a single ledger card in the center."""
    cx, cy, r, sw = 512.0, 526.0, 302.0, 74.0
    path = annular_arrow_path(
        cx, cy, r, sw, tail_ang=30.0, tip_ang=318.0,
        clockwise=True, head_len=sw * 1.48, head_width=sw * 1.28,
    )
    cw, ch, crx = 228.0, 292.0, 36.0
    x, y = cx - cw / 2, cy - ch / 2 + 4
    header_h = 52.0
    rr = crx
    hx0, hy0 = x, y
    hx1, hy1 = x + cw, y + header_h
    header = (
        f"M {hx0 + rr:.3f} {hy0:.3f} "
        f"L {hx1 - rr:.3f} {hy0:.3f} "
        f"A {rr:.3f} {rr:.3f} 0 0 1 {hx1:.3f} {hy0 + rr:.3f} "
        f"L {hx1:.3f} {hy1:.3f} "
        f"L {hx0:.3f} {hy1:.3f} "
        f"L {hx0:.3f} {hy0 + rr:.3f} "
        f"A {rr:.3f} {rr:.3f} 0 0 1 {hx0 + rr:.3f} {hy0:.3f} Z"
    )
    return f"""
  <path d="{path}" fill="{CREAM}"/>
  <rect x="{x:.2f}" y="{y:.2f}" width="{cw:.2f}" height="{ch:.2f}" rx="{crx:.2f}" fill="{CREAM}"/>
  <path d="{header}" fill="{GOLD}"/>
"""


def write_svg(name: str, mark: str, background: bool = True) -> Path:
    path = OUT / f"{name}.svg"
    path.write_text(svg_wrap(mark, background=background), encoding="utf-8")
    return path


def raster(svg: Path, png: Path, size: int = 1024) -> Path:
    png.parent.mkdir(parents=True, exist_ok=True)
    subprocess.check_call(
        ["rsvg-convert", "-w", str(size), "-h", str(size), "-o", str(png), str(svg)]
    )
    return png


def squircle_mask(size: int, radius_ratio: float = 0.225) -> Image.Image:
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)
    r = int(size * radius_ratio)
    d.rounded_rectangle((0, 0, size - 1, size - 1), radius=r, fill=255)
    return m


def circle_mask(size: int) -> Image.Image:
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)
    d.ellipse((0, 0, size - 1, size - 1), fill=255)
    return m


def apply_mask(im: Image.Image, mask: Image.Image) -> Image.Image:
    im = im.convert("RGBA")
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (0, 0))
    out.putalpha(mask.resize(im.size, Image.Resampling.LANCZOS))
    return out


def card(icon: Image.Image, size: int = 512, pad: int = 48, bg: str = "#EEF1EF") -> Image.Image:
    """Icon as a squircle on a neutral card, for chat preview."""
    canvas = Image.new("RGBA", (size + pad * 2, size + pad * 2), bg)
    # soft shadow
    sm = squircle_mask(size, 0.22)
    sd = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd.paste((0, 0, 0, 55), (0, 0), sm)
    sd = sd.filter(ImageFilter.GaussianBlur(14))
    canvas.paste(sd, (pad + 8, pad + 12), sd)
    squi = apply_mask(icon.resize((size, size), Image.Resampling.LANCZOS), sm)
    canvas.paste(squi, (pad, pad), squi)
    return canvas.convert("RGB")


def make_sheet(icons: list[tuple[str, Path]]) -> Path:
    W, H = 1600, 2100
    bg = Image.new("RGB", (W, H), "#F3F4F2")
    draw = ImageDraw.Draw(bg)
    font_title = ImageFont.truetype(
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 44, index=2
    )
    font_label = ImageFont.truetype(
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", 26, index=2
    )
    font_small = ImageFont.truetype(
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", 22, index=2
    )
    font_word = ImageFont.truetype(
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 56, index=2
    )

    draw.text((80, 48), "续费管家 标志方案", font=font_title, fill=INK)

    col_w = 720
    for i, (label, png_path) in enumerate(icons):
        col_x = 80 + i * col_w
        icon = Image.open(png_path).convert("RGBA").resize((360, 360), Image.Resampling.LANCZOS)
        shadow = Image.new("RGBA", (360, 360), (0, 0, 0, 0))
        sm = squircle_mask(360, 0.22)
        shadow.paste((0, 0, 0, 70), (0, 0), sm)
        shadow = shadow.filter(ImageFilter.GaussianBlur(10))
        y0 = 130
        bg.paste(shadow, (col_x + 8, y0 + 10), shadow)
        squi = apply_mask(icon, sm)
        bg.paste(squi, (col_x, y0), squi)
        draw.text((col_x, y0 + 380), label, font=font_label, fill=INK)

        circ = apply_mask(icon, circle_mask(360)).resize((160, 160), Image.Resampling.LANCZOS)
        bg.paste(circ, (col_x, y0 + 430), circ)
        draw.text((col_x + 180, y0 + 490), "圆形裁切", font=font_small, fill="#4A5A58")

    y = 820
    draw.text((80, y), "桌面小图标（约实际大小）", font=font_label, fill=INK)
    y += 50

    panels = [("深色背景", "#1A2222"), ("浅色背景", "#E8EEEC")]
    for pname, pcolor in panels:
        panel = Image.new("RGB", (1440, 280), pcolor)
        pd = ImageDraw.Draw(panel)
        tc = "#E8EEEC" if pcolor.startswith("#1") else INK
        pd.text((24, 16), pname, font=font_small, fill=tc)
        x = 24
        for label, png_path in icons:
            raw = Image.open(png_path).convert("RGBA")
            for s in (48, 72, 96, 128):
                tile = apply_mask(raw.resize((s, s), Image.Resampling.LANCZOS), squircle_mask(s, 0.22))
                panel.paste(tile, (x, 70 + (128 - s) // 2), tile)
                x += s + 20
            x += 40
        bg.paste(panel, (80, y))
        y += 300

    draw.text((80, y), "横版标志（用于关于页 / 网页）", font=font_label, fill=INK)
    y += 50
    for i, (label, png_path) in enumerate(icons):
        for j, (bar_bg, fg) in enumerate(((TEAL_DEEP, CREAM), ("#F4F7F6", INK))):
            bar = Image.new("RGB", (700, 140), bar_bg)
            bd = ImageDraw.Draw(bar)
            raw = Image.open(png_path).convert("RGBA")
            mark = apply_mask(raw.resize((96, 96), Image.Resampling.LANCZOS), squircle_mask(96, 0.22))
            bar.paste(mark, (28, 22), mark)
            bd.text((140, 38), "续费管家", font=font_word, fill=fg)
            bg.paste(bar, (80 + i * 740, y + j * 160))

    sheet = OUT / "logo-options-preview.png"
    bg.save(sheet, "PNG")
    return sheet


def main() -> None:
    a_svg = write_svg("icon-a-ledger-cycle", mark_a())
    b_svg = write_svg("icon-b-card-loop", mark_b())
    a_png = raster(a_svg, OUT / "icon-a-ledger-cycle.png")
    b_png = raster(b_svg, OUT / "icon-b-card-loop.png")
    card(Image.open(a_png), size=640, pad=56).save(OUT / "preview-a-card.png")
    card(Image.open(b_png), size=640, pad=56).save(OUT / "preview-b-card.png")
    sheet = make_sheet(
        [
            ("方案 A  ·  续期环 + 待办条", a_png),
            ("方案 B  ·  卡片回环", b_png),
        ]
    )
    print("wrote", a_svg)
    print("wrote", b_svg)
    print("wrote", a_png)
    print("wrote", b_png)
    print("wrote", OUT / "preview-a-card.png")
    print("wrote", OUT / "preview-b-card.png")
    print("wrote", sheet)


if __name__ == "__main__":
    main()
