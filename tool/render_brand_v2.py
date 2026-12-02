#!/usr/bin/env python3
"""Apple- and Xiaomi-inspired launcher marks for 续费管家."""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path("/workspace/renewal-steward/assets/brand")
OUT.mkdir(parents=True, exist_ok=True)

SIZE = 1024
INK = "#12211F"


def lerp(a, b, t):
    return a + (b - a) * t


def lerp_color(c1, c2, t):
    return tuple(int(lerp(x, y, t) + 0.5) for x, y in zip(c1, c2))


def hex_to_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def linear_gradient(size, c1, c2, angle_deg=160):
    """angle: 0 = left→right, 90 = top→bottom."""
    img = Image.new("RGB", (size, size))
    px = img.load()
    ang = math.radians(angle_deg)
    dx, dy = math.cos(ang), math.sin(ang)
    # project each pixel onto the gradient axis; normalize over the square
    # corners to find min/max
    corners = [(0, 0), (size - 1, 0), (0, size - 1), (size - 1, size - 1)]
    projs = [x * dx + y * dy for x, y in corners]
    pmin, pmax = min(projs), max(projs)
    c1, c2 = hex_to_rgb(c1) if isinstance(c1, str) else c1, hex_to_rgb(c2) if isinstance(c2, str) else c2
    for y in range(size):
        for x in range(size):
            t = (x * dx + y * dy - pmin) / (pmax - pmin)
            px[x, y] = lerp_color(c1, c2, t)
    return img


def add_radial_highlight(base: Image.Image, cx, cy, radius, color=(255, 255, 255), strength=0.28):
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    px = overlay.load()
    w, h = base.size
    r2 = radius * radius
    for y in range(h):
        for x in range(w):
            d2 = (x - cx) ** 2 + (y - cy) ** 2
            if d2 >= r2:
                continue
            t = 1 - (d2 / r2) ** 0.65
            a = int(255 * strength * t)
            px[x, y] = (*color, a)
    out = base.convert("RGBA")
    out.alpha_composite(overlay)
    return out


def rounded_rect_mask(size, box, radius):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle(box, radius=radius, fill=255)
    return m


def draw_card(canvas: Image.Image, box, radius, fill, shadow=True, shadow_off=(0, 22), shadow_blur=28, shadow_alpha=90):
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    if shadow:
        sm = Image.new("L", (w + 80, h + 80), 0)
        ImageDraw.Draw(sm).rounded_rectangle((40, 40, 40 + w, 40 + h), radius=radius, fill=shadow_alpha)
        sm = sm.filter(ImageFilter.GaussianBlur(shadow_blur))
        sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
        black = Image.new("RGBA", sm.size, (0, 0, 0, 255))
        sh.paste(black, (x0 - 40 + shadow_off[0], y0 - 40 + shadow_off[1]), sm)
        canvas.alpha_composite(sh)
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    color = hex_to_rgb(fill) if isinstance(fill, str) else fill
    if len(color) == 3:
        color = (*color, 255)
    ImageDraw.Draw(layer).rounded_rectangle(box, radius=radius, fill=color)
    canvas.alpha_composite(layer)
    return canvas


def icon_apple_cards() -> Image.Image:
    """iOS-like stacked subscription cards on a luminous indigo field."""
    bg = linear_gradient(SIZE, "#1B2B86", "#5B8CFF", angle_deg=155)
    bg = add_radial_highlight(bg, cx=380, cy=280, radius=620, color=(180, 210, 255), strength=0.32)
    canvas = bg.convert("RGBA")

    # Card geometry — two bold cards read better at 48px than three thin ones.
    # A third back card peeks as a thin colored lip.
    cw, ch, r = 560, 370, 78
    cx = SIZE // 2
    # Front card slightly below center for optical balance
    front_top = 390
    front = (cx - cw // 2, front_top, cx + cw // 2, front_top + ch)

    # Mid peeks above by 78px, slightly narrower? keep same width, shift up
    mid = (front[0], front[1] - 86, front[2], front[3] - 86)
    back = (front[0], front[1] - 172, front[2], front[3] - 172)

    draw_card(canvas, back, r, "#C4B5FD", shadow=True, shadow_off=(0, 16), shadow_blur=20, shadow_alpha=50)
    draw_card(canvas, mid, r, "#7DD3FC", shadow=True, shadow_off=(0, 18), shadow_blur=22, shadow_alpha=70)
    draw_card(canvas, front, r, "#FFFFFF", shadow=True, shadow_off=(0, 24), shadow_blur=30, shadow_alpha=95)

    # Quiet face on the front card: two soft status pills (upcoming items),
    # not a calendar header. Very light gray bars so the silhouette stays clean.
    face = ImageDraw.Draw(canvas)
    fx0, fy0 = front[0], front[1]
    # a small colored dot + bar, then a lighter bar — like a compact list
    # but much softer than the old logo
    bar_h, gap = 40, 40
    group_h = bar_h * 2 + gap
    y = fy0 + (ch - group_h) // 2
    x = fx0 + 64
    # leading dots
    face.ellipse((x, y, x + bar_h, y + bar_h), fill=(125, 211, 252, 255))  # sky
    face.rounded_rectangle((x + bar_h + 18, y + 6, x + bar_h + 18 + 280, y + bar_h - 6), radius=12, fill=(226, 232, 240, 255))
    y2 = y + bar_h + gap
    face.ellipse((x, y2, x + bar_h, y2 + bar_h), fill=(196, 181, 253, 255))  # violet
    face.rounded_rectangle((x + bar_h + 18, y2 + 6, x + bar_h + 18 + 220, y2 + bar_h - 6), radius=12, fill=(226, 232, 240, 255))

    return canvas



def hourglass_silhouette(size, cx, top, waist, bot, half_rim, half_waist, bulge=0.78):
    """Smooth goblet hourglass on an L mask, including flattened rounded caps."""
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)

    def bowl(y_rim, y_waist):
        pts = []
        steps = 56
        mid_y = lerp(y_rim, y_waist, 0.42)
        for i in range(steps + 1):
            t = i / steps
            x = (1 - t) ** 2 * (cx - half_rim) + 2 * (1 - t) * t * (cx - half_rim * bulge) + t ** 2 * (cx - half_waist)
            y = (1 - t) ** 2 * y_rim + 2 * (1 - t) * t * mid_y + t ** 2 * y_waist
            pts.append((x, y))
        mid_y2 = lerp(y_waist, y_rim, 0.58)
        for i in range(steps + 1):
            t = i / steps
            x = (1 - t) ** 2 * (cx + half_waist) + 2 * (1 - t) * t * (cx + half_rim * bulge) + t ** 2 * (cx + half_rim)
            y = (1 - t) ** 2 * y_waist + 2 * (1 - t) * t * mid_y2 + t ** 2 * y_rim
            pts.append((x, y))
        d.polygon(pts, fill=255)

    bowl(top, waist)
    bowl(bot, waist)
    # flattened caps — wide, low, fully rounded ends
    cap_h = 70
    for y_c in (top, bot):
        d.rounded_rectangle(
            (cx - half_rim - 6, y_c - cap_h / 2, cx + half_rim + 6, y_c + cap_h / 2),
            radius=cap_h / 2,
            fill=255,
        )
    # soften aliasing then hard threshold
    m = m.filter(ImageFilter.GaussianBlur(2.4))
    return m.point(lambda v: 255 if v > 100 else 0)


def icon_xiaomi_hourglass() -> Image.Image:
    """HyperOS-like soft 3D hourglass on a warm orange–coral gradient."""
    bg = linear_gradient(SIZE, "#FFB25A", "#FF3D4A", angle_deg=165)
    bg = add_radial_highlight(bg, cx=400, cy=260, radius=700, color=(255, 240, 210), strength=0.38)
    canvas = bg.convert("RGBA")

    cx = 512
    top, waist, bot = 268, 512, 756
    half_rim, half_waist = 198, 34
    wall = 44
    outer = hourglass_silhouette(SIZE, cx, top, waist, bot, half_rim, half_waist)
    # inner cavity: shrink rim and move rims inward; waist stays nearly closed
    inset = wall
    inner = hourglass_silhouette(
        SIZE,
        cx,
        top + inset * 0.55,
        waist,
        bot - inset * 0.55,
        max(20, half_rim - inset),
        4,  # almost closed neck
        bulge=0.82,
    )
    # Don't punch a hole through the neck: erase inner around the waist band
    d_in = ImageDraw.Draw(inner)
    d_in.rectangle((0, waist - 18, SIZE, waist + 18), fill=0)
    frame = ImageChops.subtract(outer, inner)

    # Drop shadow only *outside* the silhouette, so the glass cavity stays clear
    sh = outer.filter(ImageFilter.GaussianBlur(30))
    shifted = Image.new("L", (SIZE, SIZE), 0)
    shifted.paste(sh, (0, 28))
    shifted = shifted.point(lambda v: int(v * 0.40))
    shifted = ImageChops.subtract(shifted, outer)
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shadow.paste(Image.new("RGBA", (SIZE, SIZE), (90, 16, 24, 255)), (0, 0), shifted)
    canvas.alpha_composite(shadow)

    # Glass body: white → very slight warm tint
    body = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    px = body.load()
    for y in range(SIZE):
        t = max(0, min(1, (y - 220) / 580))
        col = lerp_color((255, 255, 255), (255, 240, 234), t)
        # only on the frame
        # filled slower row-wise below
    # Faster: paste a gradient then mask
    grad = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    gpx = grad.load()
    for y in range(SIZE):
        t = max(0, min(1, (y - 220) / 580))
        col = lerp_color((255, 255, 255), (255, 240, 234), t)
        for x in range(SIZE):
            gpx[x, y] = (*col, 255)
    body = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    body.paste(grad, (0, 0), frame)
    canvas.alpha_composite(body)

    # Bottom sand fills the lower cavity
    sand_m = Image.new("L", (SIZE, SIZE), 0)
    sd = ImageDraw.Draw(sand_m)
    # lower chamber from just below waist to above bottom cap
    sd.polygon(
        [
            (cx - 8, waist + 16),
            (cx + 8, waist + 16),
            (cx + half_rim - wall - 8, bot - 36),
            (cx - half_rim + wall + 8, bot - 36),
        ],
        fill=255,
    )
    sd.rounded_rectangle(
        (cx - (half_rim - wall - 4), bot - 78, cx + (half_rim - wall - 4), bot - 22),
        radius=22,
        fill=255,
    )
    sand_m = ImageChops.multiply(sand_m, inner)
    sand_m = sand_m.filter(ImageFilter.GaussianBlur(1.5))
    sand = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    # sand gradient: lighter at top of the pile
    sand_col = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    spx = sand_col.load()
    for y in range(SIZE):
        t = max(0, min(1, (y - (waist + 20)) / (bot - 40 - (waist + 20))))
        col = lerp_color((255, 176, 110), (255, 112, 64), t)
        for x in range(cx - 260, cx + 260):
            spx[x, y] = (*col, 255)
    sand.paste(sand_col, (0, 0), sand_m)
    canvas.alpha_composite(sand)

    # A thin falling stream at the neck
    stream = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(stream).rounded_rectangle(
        (cx - 6, waist - 10, cx + 6, waist + 28), radius=6, fill=(255, 150, 80, 255)
    )
    canvas.alpha_composite(stream)

    # Remaining sand in the top chamber: a shallow lens under the top cap, not a floating oval
    ts = Image.new("L", (SIZE, SIZE), 0)
    ImageDraw.Draw(ts).pieslice(
        (cx - 92, top + 28, cx + 92, top + 100),
        start=0,
        end=180,
        fill=255,
    )
    ts = ImageChops.multiply(ts, inner).filter(ImageFilter.GaussianBlur(1))
    top_sand = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    top_sand.paste(Image.new("RGBA", (SIZE, SIZE), (255, 186, 130, 255)), (0, 0), ts)
    canvas.alpha_composite(top_sand)

    # Clean specular: a slim highlight along the upper-left wall, clipped to the frame
    hi_m = Image.new("L", (SIZE, SIZE), 0)
    ImageDraw.Draw(hi_m).rounded_rectangle(
        (cx - half_rim + 10, top + 20, cx - half_rim + 52, waist - 40),
        radius=18,
        fill=200,
    )
    hi_m = ImageChops.multiply(hi_m, frame).filter(ImageFilter.GaussianBlur(8))
    hi = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    hi.paste(Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 255)), (0, 0), hi_m)
    r, g, b, a = hi.split()
    a = a.point(lambda v: int(v * 0.55))
    canvas.alpha_composite(Image.merge("RGBA", (r, g, b, a)))

    return canvas


# import ImageChops at top - I'll add it
from PIL import ImageChops  # noqa: E402


def squircle_mask(size: int, radius_ratio: float = 0.225) -> Image.Image:
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size - 1, size - 1), radius=int(size * radius_ratio), fill=255)
    return m


def circle_mask(size: int) -> Image.Image:
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).ellipse((0, 0, size - 1, size - 1), fill=255)
    return m


def apply_mask(im: Image.Image, mask: Image.Image) -> Image.Image:
    im = im.convert("RGBA")
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (0, 0))
    out.putalpha(mask.resize(im.size, Image.Resampling.LANCZOS))
    return out


def card_preview(icon: Image.Image, size=640, pad=56, bg="#F2F3F5") -> Image.Image:
    canvas = Image.new("RGBA", (size + pad * 2, size + pad * 2), bg)
    sm = squircle_mask(size, 0.22)
    sd = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd.paste((0, 0, 0, 50), (0, 0), sm)
    sd = sd.filter(ImageFilter.GaussianBlur(16))
    canvas.paste(sd, (pad + 6, pad + 12), sd)
    squi = apply_mask(icon.resize((size, size), Image.Resampling.LANCZOS), sm)
    canvas.paste(squi, (pad, pad), squi)
    return canvas.convert("RGB")


def make_sheet(icons: list[tuple[str, Image.Image]]) -> Image.Image:
    W, H = 1600, 1980
    bg = Image.new("RGB", (W, H), "#F2F3F5")
    draw = ImageDraw.Draw(bg)
    font_title = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 42, index=2)
    font_label = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", 26, index=2)
    font_small = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", 22, index=2)
    font_word = ImageFont.truetype("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 56, index=2)
    draw.text((80, 48), "续费管家 标志（新方案）", font=font_title, fill=INK)

    col_w = 740
    for i, (label, icon) in enumerate(icons):
        col_x = 80 + i * col_w
        im = icon.resize((400, 400), Image.Resampling.LANCZOS)
        sm = squircle_mask(400, 0.22)
        shadow = Image.new("RGBA", (400, 400), (0, 0, 0, 0))
        shadow.paste((0, 0, 0, 60), (0, 0), sm)
        shadow = shadow.filter(ImageFilter.GaussianBlur(12))
        y0 = 120
        bg.paste(shadow, (col_x + 8, y0 + 12), shadow)
        squi = apply_mask(im, sm)
        bg.paste(squi, (col_x, y0), squi)
        draw.text((col_x, y0 + 420), label, font=font_label, fill=INK)
        circ = apply_mask(im.resize((150, 150), Image.Resampling.LANCZOS), circle_mask(150))
        bg.paste(circ, (col_x, y0 + 470), circ)
        draw.text((col_x + 170, y0 + 528), "圆形裁切", font=font_small, fill="#667080")

    y = 780
    draw.text((80, y), "桌面小图标（约实际大小）", font=font_label, fill=INK)
    y += 48
    for pname, pcolor in (("深色背景", "#1C1C1E"), ("浅色背景", "#F2F2F7")):
        panel = Image.new("RGB", (1440, 260), pcolor)
        pd = ImageDraw.Draw(panel)
        tc = "#F2F2F7" if pcolor.startswith("#1") else INK
        pd.text((24, 14), pname, font=font_small, fill=tc)
        x = 32
        for _, icon in icons:
            for s in (48, 72, 96, 128):
                tile = apply_mask(icon.resize((s, s), Image.Resampling.LANCZOS), squircle_mask(s, 0.22))
                panel.paste(tile, (x, 54 + (128 - s) // 2), tile)
                x += s + 18
            x += 48
        bg.paste(panel, (80, y))
        y += 280

    draw.text((80, y), "横版标志", font=font_label, fill=INK)
    y += 48
    for i, (_, icon) in enumerate(icons):
        # pick bar color from a corner of the icon
        sample = icon.resize((8, 8), Image.Resampling.BOX).convert("RGB").getpixel((4, 0))
        for j, (bar_bg, fg) in enumerate(((sample, (255, 255, 255)), ((242, 243, 245), (18, 33, 31)))):
            bar = Image.new("RGB", (700, 140), bar_bg)
            bd = ImageDraw.Draw(bar)
            mark = apply_mask(icon.resize((96, 96), Image.Resampling.LANCZOS), squircle_mask(96, 0.22))
            bar.paste(mark, (28, 22), mark)
            # text color: white on colored, dark on light
            if isinstance(fg, tuple):
                fill = fg
            else:
                fill = fg
            bd.text((144, 38), "续费管家", font=font_word, fill=fill)
            bg.paste(bar, (80 + i * 740, y + j * 160))
    return bg


def main():
    apple = icon_apple_cards()
    xiaomi = icon_xiaomi_hourglass()
    apple_path = OUT / "icon-apple-cards.png"
    xiaomi_path = OUT / "icon-xiaomi-hourglass.png"
    apple.convert("RGB").save(apple_path, "PNG")
    xiaomi.convert("RGB").save(xiaomi_path, "PNG")
    card_preview(apple).save(OUT / "preview-apple-card.png")
    card_preview(xiaomi).save(OUT / "preview-xiaomi-card.png")
    sheet = make_sheet(
        [
            ("方案 A  ·  苹果风（层叠卡片）", apple),
            ("方案 B  ·  小米风（沙漏）", xiaomi),
        ]
    )
    sheet_path = OUT / "logo-apple-xiaomi-preview.png"
    sheet.save(sheet_path, "PNG")
    print("wrote", apple_path)
    print("wrote", xiaomi_path)
    print("wrote", OUT / "preview-apple-card.png")
    print("wrote", OUT / "preview-xiaomi-card.png")
    print("wrote", sheet_path)


if __name__ == "__main__":
    main()
