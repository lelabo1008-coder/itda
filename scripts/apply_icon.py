#!/usr/bin/env python3
"""잇다 앱 아이콘 적용기.

사용법: python3 scripts/apply_icon.py
입력: scripts/app-icon-source.png (사용자가 고른 2번 시안 — 버건디 + 빛나는 무한대 실)
결과: Itda/Assets.xcassets/AppIcon.appiconset/ 안의 아이콘 PNG 전체 세트를 교체한다.
      App Store 아이콘은 알파 채널이 있으면 거부되므로 RGB PNG로 저장한다.
"""
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "scripts", "app-icon-source.png")
OUT_DIR = os.path.join(ROOT, "Itda", "Assets.xcassets", "AppIcon.appiconset")

# (파일명, 픽셀 크기)
TARGETS = [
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
    source = Image.open(SOURCE).convert("RGB")
    # 정사각형으로 가운데 크롭
    width, height = source.size
    side = min(width, height)
    left = (width - side) // 2
    top = (height - side) // 2
    square = source.crop((left, top, left + side, top + side))

    for name, size in TARGETS:
        resized = square.resize((size, size), Image.LANCZOS).convert("RGB")
        path = os.path.join(OUT_DIR, name)
        resized.save(path, "PNG")
        print(f"{name} {size}x{size} 저장")


if __name__ == "__main__":
    main()
