#!/usr/bin/env python3
"""잇다 앱 아이콘 생성기.

사용법: python3 scripts/generate_icon.py
결과: Itda/Assets.xcassets/AppIcon.appiconset/ 안에 아이콘 PNG 전체 세트 생성.
(코랄-로즈 그라데이션 배경 + 화이트 하트 마크)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "Itda", "Assets.xcassets", "AppIcon.appiconset")

CORAL = (255, 77, 109)
ROSE = (255, 143, 163)
DEEP = (173, 32, 74)


def gradient(size: int) -> Image.Image:
    base = Image.new("RGB", (size, size), CORAL)
    top = Image.new("RGB", (size, size), CORAL)
    bottom = Image.new("RGB", (size, size), ROSE)
    mask = Image.new("L", (size, size))
    mask_draw = ImageDraw.Draw(mask)
    for y in range(size):
        mask_draw.line([(0, y), (size, y)], fill=int(255 * (y / max(size - 1, 1))))
    base.paste(bottom, (0, 0), mask)
    # 대각선 느낌을 살짝 더한다.
    overlay = Image.new("L", (size, size), 0)
    od = ImageDraw.Draw(overlay)
    for i in range(size * 2):
        od.line([(i, 0), (0, i)], fill=int(40 * (i / (size * 2))))
    base.paste(top, (0, 0), overlay)
    return base


def heart_points(cx: float, cy: float, scale: float, steps: int = 240):
    pts = []
    for i in range(steps):
        t = 2 * math.pi * i / steps
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((cx + x * scale, cy - y * scale))
    return pts


def render(size: int, supersample: int = 2) -> Image.Image:
    big = size * supersample
    img = gradient(big).convert("RGBA")

    # 부드러운 빛 번짐
    glow = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse(
        [big * 0.12, big * 0.05, big * 0.95, big * 0.80],
        fill=(255, 255, 255, 46),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(big * 0.06))
    img = Image.alpha_composite(img, glow)

    # 하트 그림자
    shadow = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    pts = heart_points(big * 0.5, big * 0.40, big * 0.0175)
    sd.polygon([(x, y + big * 0.035) for x, y in pts], fill=DEEP + (90,))
    shadow = shadow.filter(ImageFilter.GaussianBlur(big * 0.02))
    img = Image.alpha_composite(img, shadow)

    # 하트
    heart_layer = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    hd = ImageDraw.Draw(heart_layer)
    hd.polygon(pts, fill=(255, 255, 255, 255))
    img = Image.alpha_composite(img, heart_layer)

    # 하트 안쪽 링크(잇다) 표식: 코랄 링 두 개가 맞물린 체인
    link = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    ld = ImageDraw.Draw(link)
    r = big * 0.052
    lx, ly = big * 0.5, big * 0.385
    stroke = int(big * 0.011)
    ld.ellipse([lx - r * 1.55, ly - r, lx + r * 0.05, ly + r], outline=CORAL + (255,), width=stroke)
    ld.ellipse([lx - r * 0.05, ly - r, lx + r * 1.55, ly + r], outline=CORAL + (255,), width=stroke)
    img = Image.alpha_composite(img, link)

    return img.convert("RGB").resize((size, size), Image.LANCZOS)


SPECS = [
    ("icon-20@2x.png", 40),
    ("icon-20@3x.png", 60),
    ("icon-29@2x.png", 58),
    ("icon-29@3x.png", 87),
    ("icon-40@2x.png", 80),
    ("icon-40@3x.png", 120),
    ("icon-60@2x.png", 120),
    ("icon-60@3x.png", 180),
    ("icon-1024.png", 1024),
]


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    source = render(1024)
    for name, size in SPECS:
        if size == 1024:
            image = source
        else:
            image = source.resize((size, size), Image.LANCZOS)
        path = os.path.join(OUT_DIR, name)
        image.save(path, "PNG")
        print("wrote", path, image.size)


if __name__ == "__main__":
    main()
