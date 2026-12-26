"""Рисует иконки «ОЧАГ»: icon.png, icon_192.png, icon_432.png,
icon_fg_432.png, icon_bg_432.png и icon.ico.

Сюжет: ночной очаг — костёр внизу и тёплые светлячки вокруг.
"""
import math
import os
from PIL import Image, ImageChops, ImageDraw, ImageFilter

S = 2048
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")

BG_TOP = (16, 13, 38)
BG_BOT = (46, 27, 76)
HILL = (20, 15, 46, 255)
RED = (232, 72, 32, 255)
ORANGE = (255, 132, 28, 255)
YELLOW = (255, 196, 62, 255)
CORE = (255, 244, 196, 255)
WOOD = (96, 56, 36, 255)
WOOD_D = (52, 30, 22, 255)
WOOD_L = (138, 86, 52, 255)


def teardrop(cx, base_y, w, h, sway, steps=48):
    """Форма языка пламени: широкая у основания, острый верх."""
    right = []
    left = []
    for i in range(steps + 1):
        s = i / float(steps)
        half = (w * 0.5) * math.sin(math.pi * (s ** 0.62))
        y = base_y - s * h
        dx = sway * (s ** 1.6)
        right.append((cx + half + dx, y))
        left.append((cx - half + dx, y))
    return right + left[::-1]


def flame(draw, cx, base_y, w, h, sway, col):
    draw.polygon(teardrop(cx, base_y, w, h, sway), fill=col)


def vgrad(size, top, bottom):
    strip = Image.new("RGBA", (1, size))
    px = strip.load()
    for y in range(size):
        k = y / float(max(1, size - 1))
        px[0, y] = (
            int(round(top[0] + (bottom[0] - top[0]) * k)),
            int(round(top[1] + (bottom[1] - top[1]) * k)),
            int(round(top[2] + (bottom[2] - top[2]) * k)),
            255,
        )
    return strip.resize((size, size), Image.BILINEAR)


def blurred_layer(size, draw_fn, blur):
    lay = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(lay))
    if blur > 0.0:
        lay = lay.filter(ImageFilter.GaussianBlur(blur))
    return lay


def make_bg(size, rounded):
    im = vgrad(size, BG_TOP, BG_BOT)
    # тёплое зарево у земли
    def glow(d):
        d.ellipse((size * 0.04, size * 0.44, size * 0.96, size * 1.08), fill=(255, 116, 30, 130))
        d.ellipse((size * 0.16, size * 0.54, size * 0.84, size * 1.02), fill=(255, 170, 54, 120))
    im.alpha_composite(blurred_layer(size, glow, size * 0.10))
    d = ImageDraw.Draw(im)
    # звёзды
    stars = [
        (0.16, 0.20, 0.010, 210), (0.34, 0.10, 0.006, 170), (0.71, 0.14, 0.009, 200),
        (0.86, 0.27, 0.006, 160), (0.24, 0.35, 0.005, 150), (0.60, 0.07, 0.005, 150),
        (0.91, 0.42, 0.005, 140), (0.08, 0.47, 0.005, 130),
    ]
    for sx, sy, sr, sa in stars:
        r = max(2.0, sr * size)
        d.ellipse((sx * size - r, sy * size - r, sx * size + r, sy * size + r), fill=(255, 232, 186, sa))
    # холмы внизу
    d.polygon(
        [
            (0, size * 0.845), (size * 0.20, size * 0.815), (size * 0.44, size * 0.855),
            (size * 0.72, size * 0.805), (size, size * 0.845), (size, size), (0, size),
        ],
        fill=HILL,
    )
    if rounded:
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, size, size), radius=int(size * 0.205), fill=255)
        im.putalpha(ImageChops.multiply(im.split()[3], mask))
    return im


def fly_specs():
    # (x, y, радиус, золотой?) в единицах u от центра эмблемы
    return [
        (-0.285, -0.225, 0.052, True),
        (0.255, -0.315, 0.043, False),
        (0.330, 0.015, 0.034, False),
        (-0.335, 0.040, 0.032, False),
        (0.095, -0.385, 0.026, False),
    ]


def draw_emblem(im, cx, cy, u):
    size = im.size[0]
    px = lambda x: cx + x * u
    py = lambda y: cy + y * u

    # мягкое тёплое свечение костра
    def fire_glow(d):
        d.ellipse((px(-0.40), py(-0.20), px(0.40), py(0.50)), fill=(255, 128, 34, 96))
        d.ellipse((px(-0.24), py(-0.10), px(0.24), py(0.42)), fill=(255, 176, 60, 96))
    im.alpha_composite(blurred_layer(size, fire_glow, u * 0.085))

    # ореолы светлячков
    flies = fly_specs()
    def fly_halo(d):
        for fx, fy, fr, gold in flies:
            col = (255, 212, 96) if gold else (176, 255, 140)
            r = fr * u
            d.ellipse((px(fx) - r * 3.6, py(fy) - r * 3.6, px(fx) + r * 3.6, py(fy) + r * 3.6), fill=col + (70,))
            d.ellipse((px(fx) - r * 2.1, py(fy) - r * 2.1, px(fx) + r * 2.1, py(fy) + r * 2.1), fill=col + (120,))
    im.alpha_composite(blurred_layer(size, fly_halo, u * 0.020))

    d = ImageDraw.Draw(im)
    # огоньки светлячков: полупрозрачный ореол и яркое ядро
    for fx, fy, fr, gold in flies:
        col = (255, 216, 100) if gold else (188, 255, 150)
        core = (255, 246, 214) if gold else (236, 255, 210)
        r = fr * u
        d.ellipse((px(fx) - r * 1.55, py(fy) - r * 1.55, px(fx) + r * 1.55, py(fy) + r * 1.55), fill=col + (90,))
        d.ellipse((px(fx) - r * 1.05, py(fy) - r * 1.05, px(fx) + r * 1.05, py(fy) + r * 1.05), fill=col + (235,))
        d.ellipse((px(fx) - r * 0.62, py(fy) - r * 0.62, px(fx) + r * 0.62, py(fy) + r * 0.62), fill=core + (255,))
        if gold:
            # четырёхлучевая искра у золотого светлячка
            for ang in (0.0, math.pi * 0.5):
                dx = math.cos(ang) * r * 2.2
                dy = math.sin(ang) * r * 2.2
                d.line((px(fx) - dx, py(fy) - dy, px(fx) + dx, py(fy) + dy), fill=(255, 240, 180, 200), width=max(2, int(r * 0.28)))

    # брёвна крест-накрест
    def log(x0, y0, x1, y1, r, col):
        d.line((px(x0), py(y0), px(x1), py(y1)), fill=WOOD_D, width=int(r * 2 + u * 0.034))
        d.line((px(x0), py(y0), px(x1), py(y1)), fill=col, width=int(r * 2))
        d.line(
            (px(x0) + r * 0.15, py(y0) - r * 0.38, px(x1) + r * 0.15, py(y1) - r * 0.38),
            fill=WOOD_L, width=max(3, int(r * 0.42)),
        )

    log(-0.305, 0.305, 0.265, 0.385, u * 0.040, WOOD)
    log(0.305, 0.305, -0.265, 0.385, u * 0.040, WOOD)

    # языки пламени
    base = py(0.300)
    flame(d, px(0.050), base, u * 0.42, u * 0.545, -u * 0.030, RED)
    flame(d, px(-0.125), base, u * 0.205, u * 0.315, u * 0.022, RED)
    flame(d, px(0.130), base, u * 0.190, u * 0.275, -u * 0.022, RED)
    flame(d, px(0.000), base, u * 0.370, u * 0.475, u * 0.018, ORANGE)
    flame(d, px(0.000), base, u * 0.255, u * 0.345, -u * 0.014, YELLOW)
    flame(d, px(0.000), base, u * 0.150, u * 0.225, u * 0.010, CORE)

    # угольки и искры у основания
    for ex, ey, er in ((-0.085, 0.405, 0.020), (0.115, 0.425, 0.017), (-0.215, 0.435, 0.014), (0.235, 0.405, 0.013)):
        r = er * u
        d.ellipse((px(ex) - r, py(ey) - r, px(ex) + r, py(ey) + r), fill=(255, 206, 108, 240))
    for sx, sy, sr in ((-0.185, -0.100, 0.010), (0.200, 0.080, 0.009), (0.165, -0.200, 0.008)):
        r = sr * u
        d.ellipse((px(sx) - r, py(sy) - r, px(sx) + r, py(sy) + r), fill=(255, 222, 130, 230))


def make_full():
    im = make_bg(S, True)
    draw_emblem(im, S * 0.5, S * 0.51, S * 0.86)
    return im


def make_fg():
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw_emblem(im, S * 0.5, S * 0.5, S * 0.56)
    return im


def main():
    full = make_full()
    icon = full.resize((512, 512), Image.LANCZOS)
    icon.save(os.path.join(OUT, "icon.png"))
    icon.resize((192, 192), Image.LANCZOS).save(os.path.join(OUT, "icon_192.png"))
    icon.resize((432, 432), Image.LANCZOS).save(os.path.join(OUT, "icon_432.png"))

    bg = make_bg(S, False).resize((432, 432), Image.LANCZOS).convert("RGB")
    bg.save(os.path.join(OUT, "icon_bg_432.png"))
    fg = make_fg().resize((432, 432), Image.LANCZOS)
    fg.save(os.path.join(OUT, "icon_fg_432.png"))

    icon.save(
        os.path.join(OUT, "icon.ico"),
        sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)],
    )
    print("icons written")


if __name__ == "__main__":
    main()
