"""Рисует иконки игры ОГОНЁК (icon.png, icon_192.png, icon_432.png, icon.ico)."""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

S = 2048
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")

BG = (18, 15, 42, 255)
BG2 = (34, 24, 70, 255)
GLOW = (255, 140, 40, 255)
RED = (232, 72, 32, 255)
ORANGE = (255, 132, 28, 255)
YELLOW = (255, 196, 62, 255)
CORE = (255, 244, 196, 255)
WOOD = (92, 54, 36, 255)
WOOD_D = (58, 34, 24, 255)
WOOD_L = (128, 80, 50, 255)


def teardrop(cx, base_y, w, h, sway, steps=48):
    """Форма языка пламени: широкая у основания, острый верх."""
    right = []
    left = []
    for i in range(steps + 1):
        s = i / float(steps)
        # полуширина: 0 у основания и на верхушке, максимум на ~30% высоты
        half = (w * 0.5) * math.sin(math.pi * (s ** 0.62))
        y = base_y - s * h
        dx = sway * (s ** 1.6)
        right.append((cx + half + dx, y))
        left.append((cx - half + dx, y))
    return right + left[::-1]


def flame(draw, cx, base_y, w, h, sway, col):
    draw.polygon(teardrop(cx, base_y, w, h, sway), fill=col)


def make_icon():
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # фон: тёмный индиго со скруглением
    d.rounded_rectangle((0, 0, S, S), radius=420, fill=BG)
    # мягкое тёплое свечение вокруг костра
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((S * 0.10, S * 0.18, S * 0.90, S * 0.98), fill=(255, 120, 30, 150))
    gd.ellipse((S * 0.22, S * 0.34, S * 0.78, S * 0.92), fill=(255, 170, 50, 150))
    glow = glow.filter(ImageFilter.GaussianBlur(S * 0.09))
    im.alpha_composite(Image.composite(glow, Image.new("RGBA", (S, S), (0, 0, 0, 0)), im.split()[3]))
    d = ImageDraw.Draw(im)
    # звёзды
    for sx, sy, sr in ((330, 360, 22), (1650, 300, 26), (1560, 620, 14), (430, 720, 12), (1280, 210, 12)):
        d.ellipse((sx - sr, sy - sr, sx + sr, sy + sr), fill=(255, 226, 170, 220))
    # задние языки пламени
    base = S * 0.78
    flame(d, S * 0.50, base, S * 0.50, S * 0.66, -S * 0.035, RED)
    flame(d, S * 0.385, base, S * 0.27, S * 0.42, S * 0.030, RED)
    flame(d, S * 0.625, base, S * 0.25, S * 0.38, -S * 0.030, RED)
    flame(d, S * 0.50, base, S * 0.40, S * 0.56, S * 0.020, ORANGE)
    flame(d, S * 0.50, base, S * 0.29, S * 0.42, -S * 0.018, YELLOW)
    flame(d, S * 0.50, base, S * 0.17, S * 0.27, S * 0.010, CORE)
    # брёвна крест-накрест
    def log(x0, y0, x1, y1, r, col):
        d.line((x0, y0, x1, y1), fill=WOOD_D, width=int(r * 2 + 36))
        d.line((x0, y0, x1, y1), fill=col, width=int(r * 2))
        d.line((x0 + r * 0.2, y0 - r * 0.35, x1 + r * 0.2, y1 - r * 0.35), fill=WOOD_L, width=int(r * 0.45))

    log(S * 0.20, S * 0.83, S * 0.78, S * 0.94, S * 0.048, WOOD)
    log(S * 0.80, S * 0.83, S * 0.22, S * 0.94, S * 0.048, WOOD)
    # угольки
    for ex, ey, er in ((300, 900, 16), (1730, 860, 14), (420, 560, 12), (1500, 420, 11), (1050, 250, 12)):
        d.ellipse((ex - er, ey - er, ex + er, ey + er), fill=(255, 210, 110, 240))
    return im


def main():
    im = make_icon().resize((512, 512), Image.LANCZOS)
    im.save(os.path.join(OUT, "icon.png"))
    im.resize((192, 192), Image.LANCZOS).save(os.path.join(OUT, "icon_192.png"))
    im.resize((432, 432), Image.LANCZOS).save(os.path.join(OUT, "icon_432.png"))
    im.save(os.path.join(OUT, "icon.ico"), sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])
    print("icons written")


if __name__ == "__main__":
    main()
