#!/usr/bin/env python3
"""Render cinematic painted-style CS2 backgrounds as 2560x1440 PNGs.

We compose each scene from layers (sky gradient, atmospheric haze, far hills,
mid silhouettes, foreground, lighting glow, particles, vignette) and apply
gaussian blur to mid/far layers to give a depth-of-field "painted" look that
does NOT feel like flat SVG geometry.

Output: resources/images/bg_<map>.png
Run this script once; the resulting files are committed.
"""
from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "resources" / "images"
OUT.mkdir(parents=True, exist_ok=True)

W, H = 2560, 1440


# ---------- Helpers ----------------------------------------------------------


def hex_rgb(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def vertical_gradient(stops: list[tuple[float, str]]) -> Image.Image:
    """Render a 1-px wide vertical gradient then stretch it horizontally."""
    img = Image.new("RGB", (1, H), 0)
    px = img.load()
    parsed = [(s, hex_rgb(c)) for s, c in stops]
    for y in range(H):
        u = y / (H - 1)
        # Find the two stops bracketing u.
        for i in range(len(parsed) - 1):
            s0, c0 = parsed[i]
            s1, c1 = parsed[i + 1]
            if s0 <= u <= s1:
                t = (u - s0) / max(s1 - s0, 1e-6)
                r = int(c0[0] + (c1[0] - c0[0]) * t)
                g = int(c0[1] + (c1[1] - c0[1]) * t)
                b = int(c0[2] + (c1[2] - c0[2]) * t)
                px[0, y] = (r, g, b)
                break
        else:
            px[0, y] = parsed[-1][1]
    return img.resize((W, H), Image.Resampling.BILINEAR)


def radial_glow(cx: float, cy: float, radius: float, color: str, alpha: float) -> Image.Image:
    """A soft radial gradient that fades to transparent at `radius`."""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cr, cg, cb = hex_rgb(color)
    # Render a smaller image then resize for speed.
    SCALE = 8
    sw, sh = W // SCALE, H // SCALE
    small = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    px = small.load()
    for y in range(sh):
        for x in range(sw):
            dx = (x * SCALE - cx) / radius
            dy = (y * SCALE - cy) / radius
            d = math.sqrt(dx * dx + dy * dy)
            if d < 1.0:
                a = int(alpha * 255 * (1.0 - d) ** 2)
                px[x, y] = (cr, cg, cb, a)
    layer = small.resize((W, H), Image.Resampling.BICUBIC)
    return layer.filter(ImageFilter.GaussianBlur(radius=8))


def noise_texture(intensity: int = 12) -> Image.Image:
    rng = random.Random(7)
    img = Image.new("RGBA", (W // 4, H // 4), (0, 0, 0, 0))
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            v = rng.randint(-intensity, intensity)
            if v > 0:
                px[x, y] = (255, 255, 255, min(255, v))
            elif v < 0:
                px[x, y] = (0, 0, 0, min(255, -v))
    return img.resize((W, H), Image.Resampling.BILINEAR)


def paint_mountain(
    img: Image.Image,
    base_y: int,
    color: str,
    amp: int,
    freq: float,
    seed: int,
    blur: float = 4.0,
    alpha: int = 255,
) -> None:
    """Smooth, rolling silhouette horizon — three sine harmonics + light noise."""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    rng = random.Random(seed)
    # Use three octaves of low-freq sine for a natural rolling ridge.
    phase = [rng.random() * math.tau for _ in range(3)]
    points = [(0, H)]
    x = 0
    while x <= W:
        y = base_y
        y += amp * 1.00 * math.sin(x * (freq * 1.0) + phase[0])
        y += amp * 0.45 * math.sin(x * (freq * 2.3) + phase[1])
        y += amp * 0.20 * math.sin(x * (freq * 5.0) + phase[2])
        points.append((x, int(y)))
        x += 24
    points.append((W, H))
    r, g, b = hex_rgb(color)
    d.polygon(points, fill=(r, g, b, alpha))
    layer = layer.filter(ImageFilter.GaussianBlur(radius=blur))
    img.alpha_composite(layer)


def add_vignette(img: Image.Image, strength: float = 0.85) -> None:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cx, cy = W // 2, H // 2
    rmax = math.hypot(cx, cy)
    SCALE = 8
    sw, sh = W // SCALE, H // SCALE
    small = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    px = small.load()
    for y in range(sh):
        for x in range(sw):
            dx = (x * SCALE - cx) / rmax
            dy = (y * SCALE - cy) / rmax
            d = math.sqrt(dx * dx + dy * dy)
            a = int(255 * strength * max(0.0, (d - 0.45) / 0.55) ** 1.5)
            px[x, y] = (0, 0, 0, min(255, a))
    layer = small.resize((W, H), Image.Resampling.BICUBIC).filter(ImageFilter.GaussianBlur(8))
    img.alpha_composite(layer)


def draw_text_corner(img: Image.Image, label: str) -> None:
    """Decorative map label in the corner — pure visual ID, not gameplay."""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.rectangle([60, H - 110, 60 + 22, H - 60], fill=(255, 255, 255, 90))
    # We rely on PIL's default font — no system fonts needed.
    d.text((100, H - 95), label, fill=(230, 240, 255, 180))
    d.text((100, H - 78), "MAP // CS2", fill=(140, 170, 200, 140))
    img.alpha_composite(layer)


# ---------- Scenes ----------------------------------------------------------


def render_inferno() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#1a0805"),
        (0.40, "#3a1207"),
        (0.75, "#6b2510"),
        (1.00, "#180704"),
    ]).convert("RGBA")
    bg.alpha_composite(radial_glow(W * 0.5, H * 0.78, W * 0.6, "#ff6a25", 0.9))
    bg.alpha_composite(radial_glow(W * 0.22, H * 0.82, W * 0.25, "#ffa64a", 0.55))
    # Smoke haze.
    bg.alpha_composite(radial_glow(W * 0.8, H * 0.45, W * 0.45, "#7a2010", 0.35))

    # Far ridge.
    paint_mountain(bg, int(H * 0.65), "#180605", amp=70, freq=0.0025, seed=1, blur=6, alpha=230)
    # Mid ridge.
    paint_mountain(bg, int(H * 0.74), "#2a0c06", amp=55, freq=0.004, seed=2, blur=4, alpha=240)

    # Church silhouette (Inferno's iconic landmark).
    church = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(church)
    cx = W // 2
    by = int(H * 0.78)
    body = [
        (cx - 200, by - 240),
        (cx - 200, by),
        (cx + 200, by),
        (cx + 200, by - 240),
        (cx + 90, by - 240),
        (cx, by - 360),
        (cx - 90, by - 240),
    ]
    d.polygon(body, fill=(15, 5, 4, 255))
    d.rectangle([cx - 30, by - 460, cx + 30, by - 340], fill=(15, 5, 4, 255))
    d.polygon([(cx - 36, by - 460), (cx, by - 530), (cx + 36, by - 460)], fill=(15, 5, 4, 255))
    # Windows glowing.
    d.rectangle([cx - 140, by - 140, cx - 90, by - 60], fill=(255, 110, 30, 180))
    d.rectangle([cx + 90, by - 140, cx + 140, by - 60], fill=(255, 110, 30, 180))
    d.rectangle([cx - 30, by - 170, cx + 30, by - 70], fill=(255, 140, 40, 200))
    church = church.filter(ImageFilter.GaussianBlur(radius=1.6))
    bg.alpha_composite(church)

    # Floor.
    floor = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(floor)
    d.polygon([(0, H), (0, int(H * 0.86)), (W, int(H * 0.84)), (W, H)], fill=(30, 9, 5, 240))
    floor = floor.filter(ImageFilter.GaussianBlur(2))
    bg.alpha_composite(floor)

    # Embers.
    rng = random.Random(3)
    embers = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    de = ImageDraw.Draw(embers)
    for _ in range(220):
        x = rng.randint(0, W)
        y = rng.randint(int(H * 0.35), H)
        r = rng.choice([2, 2, 3, 3, 4, 5])
        a = rng.randint(120, 240)
        de.ellipse([x - r, y - r, x + r, y + r], fill=(255, 180 + rng.randint(0, 60), 120, a))
    embers = embers.filter(ImageFilter.GaussianBlur(radius=1.2))
    bg.alpha_composite(embers)

    bg.alpha_composite(noise_texture(intensity=10))
    add_vignette(bg, 0.9)
    draw_text_corner(bg, "INFERNO")
    return bg


def render_mirage() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#1c1a2e"),
        (0.40, "#3a3050"),
        (0.70, "#a87850"),
        (1.00, "#5a3a1f"),
    ]).convert("RGBA")
    # Setting sun.
    bg.alpha_composite(radial_glow(W * 0.7, H * 0.52, W * 0.35, "#ffd99a", 0.85))
    bg.alpha_composite(radial_glow(W * 0.7, H * 0.52, W * 0.18, "#fff2c5", 1.0))

    # Heat haze layers.
    paint_mountain(bg, int(H * 0.62), "#3b2a3d", amp=50, freq=0.003, seed=4, blur=8, alpha=200)
    paint_mountain(bg, int(H * 0.70), "#42252e", amp=60, freq=0.004, seed=5, blur=5, alpha=235)

    # Market silhouettes — domes + minarets.
    market = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(market)
    base_y = int(H * 0.78)
    # Long facade.
    d.rectangle([0, base_y, W, H], fill=(18, 10, 12, 255))
    # Buildings.
    rng = random.Random(11)
    for i in range(8):
        bx = 100 + i * 320 + rng.randint(-40, 40)
        bw = 220
        bh = rng.randint(170, 280)
        by = base_y - bh
        d.rectangle([bx, by, bx + bw, base_y], fill=(20, 12, 16, 255))
        # Dome.
        if i % 2 == 0:
            cx = bx + bw // 2
            d.ellipse([cx - 50, by - 60, cx + 50, by + 30], fill=(20, 12, 16, 255))
            d.rectangle([cx - 3, by - 95, cx + 3, by - 50], fill=(20, 12, 16, 255))
            d.polygon([(cx - 8, by - 95), (cx, by - 115), (cx + 8, by - 95)], fill=(20, 12, 16, 255))
        # Arched windows.
        for w in range(3):
            wx = bx + 30 + w * (bw - 60) // 2
            d.ellipse([wx - 16, by + 30, wx + 16, by + 70], fill=(255, 180, 95, 130))
    # Minaret.
    mx = int(W * 0.18)
    d.rectangle([mx - 25, base_y - 380, mx + 25, base_y], fill=(20, 12, 16, 255))
    d.ellipse([mx - 35, base_y - 430, mx + 35, base_y - 360], fill=(20, 12, 16, 255))
    d.polygon([(mx - 8, base_y - 430), (mx, base_y - 470), (mx + 8, base_y - 430)], fill=(20, 12, 16, 255))
    market = market.filter(ImageFilter.GaussianBlur(radius=1.6))
    bg.alpha_composite(market)

    # Dust motes.
    rng = random.Random(13)
    motes = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dm = ImageDraw.Draw(motes)
    for _ in range(180):
        x = rng.randint(0, W)
        y = rng.randint(0, int(H * 0.7))
        r = rng.choice([1, 2, 2])
        a = rng.randint(60, 160)
        dm.ellipse([x - r, y - r, x + r, y + r], fill=(255, 220, 180, a))
    motes = motes.filter(ImageFilter.GaussianBlur(radius=1.0))
    bg.alpha_composite(motes)

    bg.alpha_composite(noise_texture(intensity=12))
    add_vignette(bg, 0.85)
    draw_text_corner(bg, "MIRAGE")
    return bg


def render_dust2() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#27201a"),
        (0.30, "#5a4530"),
        (0.65, "#b69060"),
        (1.00, "#6b4a26"),
    ]).convert("RGBA")
    bg.alpha_composite(radial_glow(W * 0.35, H * 0.36, W * 0.4, "#ffe0a5", 0.7))
    bg.alpha_composite(radial_glow(W * 0.35, H * 0.36, W * 0.12, "#fff5d0", 1.0))

    # Dunes.
    paint_mountain(bg, int(H * 0.55), "#4a3520", amp=40, freq=0.0028, seed=6, blur=10, alpha=180)
    paint_mountain(bg, int(H * 0.65), "#5b3e25", amp=55, freq=0.0035, seed=7, blur=6, alpha=230)

    # Long-A doors / wall.
    walls = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(walls)
    base_y = int(H * 0.80)
    d.rectangle([0, base_y, W, H], fill=(40, 28, 18, 255))
    # Big wall.
    d.rectangle([int(W * 0.42), base_y - 280, int(W * 0.58), base_y], fill=(60, 42, 26, 255))
    d.rectangle([int(W * 0.46), base_y - 280, int(W * 0.54), base_y - 70], fill=(80, 56, 34, 255))
    # Doors arch.
    d.rectangle([int(W * 0.46), base_y - 130, int(W * 0.54), base_y], fill=(20, 12, 8, 255))
    d.ellipse([int(W * 0.46), base_y - 150, int(W * 0.54), base_y - 100], fill=(20, 12, 8, 255))
    # Side walls.
    d.rectangle([0, base_y - 180, int(W * 0.30), base_y], fill=(55, 38, 24, 255))
    d.rectangle([int(W * 0.70), base_y - 200, W, base_y], fill=(55, 38, 24, 255))
    # Battlement teeth.
    for i in range(14):
        bx = i * (W // 14)
        d.rectangle([bx, base_y - 200, bx + (W // 28), base_y - 180], fill=(55, 38, 24, 255))
    walls = walls.filter(ImageFilter.GaussianBlur(radius=1.4))
    bg.alpha_composite(walls)

    # Dust haze.
    haze = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dh = ImageDraw.Draw(haze)
    dh.rectangle([0, int(H * 0.55), W, int(H * 0.75)], fill=(220, 180, 120, 60))
    haze = haze.filter(ImageFilter.GaussianBlur(radius=40))
    bg.alpha_composite(haze)

    bg.alpha_composite(noise_texture(intensity=14))
    add_vignette(bg, 0.8)
    draw_text_corner(bg, "DUST 2")
    return bg


def render_nuke() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#070d18"),
        (0.40, "#142035"),
        (0.75, "#1c2a3e"),
        (1.00, "#08111c"),
    ]).convert("RGBA")
    # Moon.
    bg.alpha_composite(radial_glow(W * 0.78, H * 0.20, W * 0.18, "#dfe9ff", 0.55))
    bg.alpha_composite(radial_glow(W * 0.78, H * 0.20, W * 0.06, "#ffffff", 1.0))
    # Reactor warning glow.
    bg.alpha_composite(radial_glow(W * 0.5, H * 0.75, W * 0.3, "#34c45a", 0.4))
    bg.alpha_composite(radial_glow(W * 0.5, H * 0.85, W * 0.15, "#a7ffb6", 0.3))

    # Distant treeline.
    paint_mountain(bg, int(H * 0.62), "#0b1320", amp=30, freq=0.005, seed=8, blur=6, alpha=240)

    # Cooling towers + facility.
    fac = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(fac)
    base_y = int(H * 0.80)
    d.rectangle([0, base_y, W, H], fill=(10, 14, 22, 255))
    # Main building.
    d.rectangle([int(W * 0.30), base_y - 240, int(W * 0.70), base_y], fill=(20, 28, 42, 255))
    # Cooling towers (hyperboloid silhouettes — two trapezoidal-ish polygons stacked).
    for cx_frac in (0.34, 0.66):
        cx = int(W * cx_frac)
        d.polygon(
            [
                (cx - 110, base_y - 240),
                (cx - 70, base_y - 460),
                (cx - 90, base_y - 540),
                (cx + 90, base_y - 540),
                (cx + 70, base_y - 460),
                (cx + 110, base_y - 240),
            ],
            fill=(22, 30, 46, 255),
        )
        # Steam plume.
        plume = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        dp = ImageDraw.Draw(plume)
        for r in range(80, 200, 25):
            dp.ellipse([cx - r, base_y - 560 - r // 2, cx + r, base_y - 540 + r // 2], fill=(220, 230, 240, 30))
        plume = plume.filter(ImageFilter.GaussianBlur(radius=30))
        fac.alpha_composite(plume)

    # Pipes / lights.
    for x in range(0, W, 80):
        d.rectangle([x + 30, base_y - 8, x + 60, base_y - 2], fill=(255, 90, 60, 200))
    # Windows of facility.
    for i in range(10):
        wx = int(W * 0.32) + i * 70
        d.rectangle([wx, base_y - 130, wx + 30, base_y - 90], fill=(255, 200, 80, 200))
    fac = fac.filter(ImageFilter.GaussianBlur(radius=1.4))
    bg.alpha_composite(fac)

    # Stars.
    rng = random.Random(17)
    stars = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ds = ImageDraw.Draw(stars)
    for _ in range(150):
        x = rng.randint(0, W)
        y = rng.randint(0, int(H * 0.45))
        ds.ellipse([x, y, x + 2, y + 2], fill=(220, 230, 255, rng.randint(120, 220)))
    bg.alpha_composite(stars)

    bg.alpha_composite(noise_texture(intensity=10))
    add_vignette(bg, 0.9)
    draw_text_corner(bg, "NUKE")
    return bg


def render_anubis() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#0d0a18"),
        (0.40, "#2a1a3c"),
        (0.70, "#9a5040"),
        (1.00, "#36180d"),
    ]).convert("RGBA")
    # Crescent sky glow.
    bg.alpha_composite(radial_glow(W * 0.5, H * 0.40, W * 0.5, "#e07a4a", 0.7))
    bg.alpha_composite(radial_glow(W * 0.5, H * 0.40, W * 0.15, "#ffd3aa", 1.0))

    # Pyramids in distance.
    pyr = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(pyr)
    base_y = int(H * 0.78)
    for cx_frac, w_frac, h_frac, color in [
        (0.18, 0.18, 0.32, "#23121a"),
        (0.36, 0.14, 0.22, "#2c1620"),
        (0.62, 0.20, 0.36, "#1d0e16"),
        (0.82, 0.12, 0.20, "#2a1620"),
    ]:
        cx = int(W * cx_frac)
        pw = int(W * w_frac)
        ph = int(H * h_frac)
        d.polygon(
            [(cx - pw // 2, base_y), (cx + pw // 2, base_y), (cx, base_y - ph)],
            fill=hex_rgb(color) + (255,),
        )
        # Light face.
        d.polygon(
            [(cx, base_y - ph), (cx + pw // 2, base_y), (cx, base_y)],
            fill=(80, 36, 30, 70),
        )
    pyr = pyr.filter(ImageFilter.GaussianBlur(radius=2.5))
    bg.alpha_composite(pyr)

    # Anubis statue silhouette (foreground left).
    statue = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(statue)
    sx = int(W * 0.12)
    # Plinth.
    d.rectangle([sx - 60, base_y - 100, sx + 60, base_y], fill=(8, 6, 10, 255))
    # Body.
    d.rectangle([sx - 50, base_y - 360, sx + 50, base_y - 100], fill=(8, 6, 10, 255))
    # Head (jackal-ish — pointy ears).
    d.ellipse([sx - 55, base_y - 440, sx + 55, base_y - 340], fill=(8, 6, 10, 255))
    d.polygon([(sx - 50, base_y - 420), (sx - 90, base_y - 510), (sx - 35, base_y - 410)], fill=(8, 6, 10, 255))
    d.polygon([(sx + 50, base_y - 420), (sx + 90, base_y - 510), (sx + 35, base_y - 410)], fill=(8, 6, 10, 255))
    # Snout.
    d.polygon([(sx - 20, base_y - 380), (sx + 80, base_y - 360), (sx - 20, base_y - 340)], fill=(8, 6, 10, 255))
    # Glowing eyes.
    d.ellipse([sx - 15, base_y - 405, sx - 5, base_y - 395], fill=(255, 220, 100, 230))
    d.ellipse([sx + 5, base_y - 405, sx + 15, base_y - 395], fill=(255, 220, 100, 230))
    statue = statue.filter(ImageFilter.GaussianBlur(radius=1.4))
    bg.alpha_composite(statue)

    # Sand floor.
    floor = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(floor)
    d.rectangle([0, base_y, W, H], fill=(60, 30, 20, 255))
    floor = floor.filter(ImageFilter.GaussianBlur(radius=4))
    bg.alpha_composite(floor)

    # Sand motes.
    rng = random.Random(19)
    motes = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dm = ImageDraw.Draw(motes)
    for _ in range(200):
        x = rng.randint(0, W)
        y = rng.randint(int(H * 0.3), H)
        r = rng.choice([1, 2, 2, 3])
        a = rng.randint(60, 180)
        dm.ellipse([x - r, y - r, x + r, y + r], fill=(255, 190, 130, a))
    motes = motes.filter(ImageFilter.GaussianBlur(radius=1.2))
    bg.alpha_composite(motes)

    bg.alpha_composite(noise_texture(intensity=12))
    add_vignette(bg, 0.88)
    draw_text_corner(bg, "ANUBIS")
    return bg


# ---------- Driver ----------------------------------------------------------


SCENES = {
    "bg_inferno.png": render_inferno,
    "bg_mirage.png": render_mirage,
    "bg_dust2.png": render_dust2,
    "bg_nuke.png": render_nuke,
    "bg_anubis.png": render_anubis,
}

if __name__ == "__main__":
    for name, fn in SCENES.items():
        print(f"Rendering {name} ...")
        img = fn().convert("RGB")
        out = OUT / name
        img.save(out, "PNG", optimize=True)
        kb = out.stat().st_size // 1024
        print(f"  -> {out} ({kb} KB)")
