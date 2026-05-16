#!/usr/bin/env python3
"""Render 5 cinematic painted-style backgrounds as 2560x1440 PNGs.

Each scene is composed of many layers (sky gradient -> atmospheric haze ->
distant silhouettes -> midground -> foreground -> lighting/glow -> particles
-> vignette).  Blurring + radial-gradient glows give a painted feel.

Themes (renamed away from CS2 map names per user feedback):
  * burning_city   — silhouetted skyline at night, fires + smoke + embers
  * thunder_peaks  — purple-sky thunderstorm with lightning over mountains
  * cosmic_dawn    — alien horizon with twin suns, nebula, energy beam
  * frozen_wastes  — aurora borealis over jagged ice peaks
  * volcanic_sky   — erupting volcano with lava, ash plume, sky lightning

Output: resources/images/bg_<scene>.png — committed to the repo.
"""
from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "resources" / "images"
OUT.mkdir(parents=True, exist_ok=True)

W, H = 2560, 1440


# ---------- Color helpers ----------------------------------------------------


def hex_rgb(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def lerp_rgb(c0: tuple[int, int, int], c1: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return (
        int(c0[0] + (c1[0] - c0[0]) * t),
        int(c0[1] + (c1[1] - c0[1]) * t),
        int(c0[2] + (c1[2] - c0[2]) * t),
    )


# ---------- Layer helpers ---------------------------------------------------


def vertical_gradient(stops: list[tuple[float, str]]) -> Image.Image:
    """Render a 1-px vertical gradient then stretch horizontally."""
    img = Image.new("RGB", (1, H), 0)
    px = img.load()
    parsed = [(s, hex_rgb(c)) for s, c in stops]
    for y in range(H):
        u = y / (H - 1)
        for i in range(len(parsed) - 1):
            s0, c0 = parsed[i]
            s1, c1 = parsed[i + 1]
            if s0 <= u <= s1:
                t = (u - s0) / max(s1 - s0, 1e-6)
                px[0, y] = lerp_rgb(c0, c1, t)
                break
        else:
            px[0, y] = parsed[-1][1]
    return img.resize((W, H), Image.Resampling.BILINEAR)


def radial_glow(cx: float, cy: float, radius: float, color: str, alpha: float,
                falloff: float = 2.0) -> Image.Image:
    """A soft radial gradient that fades to transparent at `radius`."""
    cr, cg, cb = hex_rgb(color)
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
                a = int(alpha * 255 * (1.0 - d) ** falloff)
                px[x, y] = (cr, cg, cb, a)
    return small.resize((W, H), Image.Resampling.BICUBIC).filter(ImageFilter.GaussianBlur(radius=10))


def noise_texture(intensity: int = 10) -> Image.Image:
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


def paint_ridge(img: Image.Image, base_y: int, color: str, amp: int, freq: float,
                seed: int, blur: float = 4.0, alpha: int = 255) -> None:
    """Rolling silhouette via three sine harmonics, low-pass blurred."""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    rng = random.Random(seed)
    phase = [rng.random() * math.tau for _ in range(3)]
    points = [(0, H)]
    x = 0
    while x <= W:
        y = base_y
        y += amp * 1.00 * math.sin(x * (freq * 1.0) + phase[0])
        y += amp * 0.45 * math.sin(x * (freq * 2.3) + phase[1])
        y += amp * 0.20 * math.sin(x * (freq * 5.0) + phase[2])
        points.append((x, int(y)))
        x += 18
    points.append((W, H))
    r, g, b = hex_rgb(color)
    d.polygon(points, fill=(r, g, b, alpha))
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(radius=blur)))


def paint_jagged_peaks(img: Image.Image, base_y: int, color: str, amp: int, seed: int,
                       blur: float = 1.5, alpha: int = 255,
                       snow: bool = False, snow_color: str = "#dde7ff") -> None:
    """Jagged mountain silhouette built from subdivided steps + micro-jitter.

    Optional snow cap is rendered narrow & short so it stays inside the silhouette.
    """
    rng = random.Random(seed)
    # Coarse ridge points, then subdivide each segment so it isn't dead-straight.
    coarse: list[tuple[int, int]] = []
    x = -200
    peak_xs: list[tuple[int, int]] = []
    while x <= W + 200:
        x += rng.randint(120, 260)
        if rng.random() < 0.55:
            y = base_y - amp - rng.randint(0, amp)
            peak_xs.append((x, y))
        else:
            y = base_y + rng.randint(-amp // 4, amp // 2)
        coarse.append((x, y))

    # Subdivide each segment by inserting 3 intermediate points with light jitter.
    detailed: list[tuple[int, int]] = []
    for i in range(len(coarse) - 1):
        x0, y0 = coarse[i]
        x1, y1 = coarse[i + 1]
        detailed.append((x0, y0))
        for k in range(1, 4):
            t = k / 4.0
            mx = int(x0 + (x1 - x0) * t)
            my = int(y0 + (y1 - y0) * t + rng.randint(-amp // 10, amp // 10))
            detailed.append((mx, my))
    detailed.append(coarse[-1])

    points = [(0, H)] + detailed + [(W + 200, H)]

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r, g, b = hex_rgb(color)
    d.polygon(points, fill=(r, g, b, alpha))

    if snow:
        sr, sg, sb = hex_rgb(snow_color)
        for px_, py_ in peak_xs:
            # Narrow cap that fits inside the slopes.
            d.polygon(
                [
                    (px_ - 14, py_ + 38),
                    (px_, py_ + 6),
                    (px_ + 14, py_ + 38),
                ],
                fill=(sr, sg, sb, min(alpha, 220)),
            )
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(radius=blur)))


def add_vignette(img: Image.Image, strength: float = 0.85,
                 inner: float = 0.45, power: float = 1.6) -> None:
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
            a = int(255 * strength * max(0.0, (d - inner) / (1.0 - inner)) ** power)
            px[x, y] = (0, 0, 0, min(255, a))
    img.alpha_composite(
        small.resize((W, H), Image.Resampling.BICUBIC).filter(ImageFilter.GaussianBlur(8))
    )


def star_field(count: int, seed: int, alpha_range: tuple[int, int] = (90, 230)) -> Image.Image:
    rng = random.Random(seed)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for _ in range(count):
        x = rng.randint(0, W - 1)
        y = rng.randint(0, int(H * 0.65))
        r = rng.choice([1, 1, 1, 2, 2, 3])
        a = rng.randint(*alpha_range)
        # Slight color tint variation.
        cr, cg, cb = rng.choice([
            (240, 240, 255),
            (255, 230, 210),
            (210, 230, 255),
            (250, 250, 220),
        ])
        d.ellipse([x - r, y - r, x + r, y + r], fill=(cr, cg, cb, a))
    return layer.filter(ImageFilter.GaussianBlur(radius=0.6))


def ember_layer(count: int, y_range: tuple[float, float], color_hi: tuple[int, int, int],
                color_lo: tuple[int, int, int], seed: int) -> Image.Image:
    rng = random.Random(seed)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    y0, y1 = int(H * y_range[0]), int(H * y_range[1])
    for _ in range(count):
        x = rng.randint(0, W)
        y = rng.randint(y0, y1)
        r = rng.choice([2, 2, 3, 3, 4, 5])
        a = rng.randint(140, 240)
        t = rng.random()
        cr = int(color_lo[0] + (color_hi[0] - color_lo[0]) * t)
        cg = int(color_lo[1] + (color_hi[1] - color_lo[1]) * t)
        cb = int(color_lo[2] + (color_hi[2] - color_lo[2]) * t)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(cr, cg, cb, a))
    return layer.filter(ImageFilter.GaussianBlur(radius=1.2))


def lightning_bolt(start: tuple[int, int], end: tuple[int, int],
                   width: int = 6, color: str = "#e6f7ff", seed: int = 0,
                   branches: int = 2, branch_depth: int = 0) -> Image.Image:
    """Render a jagged lightning bolt with optional recursive branches.

    Strategy: build the path with subdivision (midpoint displacement), then
    stroke it onto a transparent layer.  Caller is expected to composite
    with a large-radius blur to get the glow halo.
    """
    rng = random.Random(seed)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cr, cg, cb = hex_rgb(color)

    def subdivide(p0, p1, displace, generations):
        if generations == 0:
            return [p0, p1]
        mx = (p0[0] + p1[0]) / 2 + rng.uniform(-displace, displace)
        my = (p0[1] + p1[1]) / 2 + rng.uniform(-displace, displace)
        left = subdivide(p0, (mx, my), displace * 0.55, generations - 1)
        right = subdivide((mx, my), p1, displace * 0.55, generations - 1)
        return left[:-1] + right

    path = subdivide(start, end, max(60, abs(end[0] - start[0]) * 0.18), 7)
    int_path = [(int(x), int(y)) for x, y in path]
    d.line(int_path, fill=(cr, cg, cb, 255), width=width)
    # Branches: pick a few midpoints and shoot smaller bolts away.
    if branch_depth < 2:
        for _ in range(branches):
            idx = rng.randint(len(int_path) // 4, len(int_path) * 3 // 4)
            bx, by = int_path[idx]
            ex = bx + rng.randint(-280, 280)
            ey = by + rng.randint(120, 360)
            sub = lightning_bolt(
                (bx, by), (ex, ey), width=max(2, width - 2), color=color,
                seed=seed + idx + 1, branches=1, branch_depth=branch_depth + 1,
            )
            layer.alpha_composite(sub)
    return layer


# ---------- Skylines ---------------------------------------------------------


def draw_skyline(layer_y: int, color: str, count: int, height_range: tuple[int, int],
                 window_density: float, window_color: tuple[int, int, int, int],
                 seed: int, blur: float = 1.2) -> Image.Image:
    """Build a city-skyline silhouette band with glowing windows."""
    rng = random.Random(seed)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r, g, b = hex_rgb(color)
    x = -40
    for _ in range(count):
        bw = rng.randint(80, 220)
        bh = rng.randint(*height_range)
        by = layer_y - bh
        # Random little roof: flat / sloped / antenna.
        d.rectangle([x, by, x + bw, layer_y], fill=(r, g, b, 255))
        roof_kind = rng.random()
        if roof_kind < 0.25:
            d.rectangle([x + bw // 2 - 6, by - 50, x + bw // 2 + 6, by], fill=(r, g, b, 255))
            d.rectangle([x + bw // 2 - 1, by - 90, x + bw // 2 + 1, by - 50], fill=(r, g, b, 255))
        elif roof_kind < 0.45:
            d.polygon(
                [(x, by), (x + bw // 2, by - 30), (x + bw, by)],
                fill=(r, g, b, 255),
            )
        # Glowing windows.
        for wy in range(by + 16, layer_y - 18, 20):
            for wx in range(x + 12, x + bw - 12, 18):
                if rng.random() < window_density:
                    d.rectangle([wx, wy, wx + 6, wy + 9], fill=window_color)
        x += bw + rng.randint(4, 22)
        if x > W + 200:
            break
    return layer.filter(ImageFilter.GaussianBlur(radius=blur))


# ---------- Scenes ----------------------------------------------------------


def render_burning_city() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#180609"),
        (0.30, "#360c0a"),
        (0.55, "#7a200d"),
        (0.78, "#c44515"),
        (1.00, "#160405"),
    ]).convert("RGBA")
    # Distant fire glow on the horizon.
    bg.alpha_composite(radial_glow(W * 0.45, H * 0.74, W * 0.85, "#ff6322", 0.9))
    bg.alpha_composite(radial_glow(W * 0.78, H * 0.78, W * 0.40, "#ffa44d", 0.6))
    bg.alpha_composite(radial_glow(W * 0.20, H * 0.80, W * 0.30, "#ff7a30", 0.55))
    # Moon partly hidden in smoke.
    bg.alpha_composite(radial_glow(W * 0.18, H * 0.18, W * 0.13, "#ffd8b0", 0.55))
    bg.alpha_composite(radial_glow(W * 0.18, H * 0.18, W * 0.05, "#fff4dc", 0.85))

    # Smoke clouds (large dark blurred blobs).
    smoke = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(smoke)
    rng = random.Random(101)
    for _ in range(14):
        cx = rng.randint(0, W)
        cy = rng.randint(0, int(H * 0.55))
        rx = rng.randint(260, 600)
        ry = rng.randint(80, 200)
        gray = rng.randint(8, 38)
        a = rng.randint(80, 180)
        sd.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=(gray, gray, gray + 4, a))
    bg.alpha_composite(smoke.filter(ImageFilter.GaussianBlur(radius=42)))

    # Far skyline (dim, low windows).
    bg.alpha_composite(
        draw_skyline(
            layer_y=int(H * 0.74),
            color="#180304",
            count=30,
            height_range=(60, 160),
            window_density=0.10,
            window_color=(255, 130, 60, 130),
            seed=22,
            blur=2.0,
        )
    )
    # Mid skyline (taller, more lit).
    bg.alpha_composite(
        draw_skyline(
            layer_y=int(H * 0.82),
            color="#0c0203",
            count=22,
            height_range=(150, 360),
            window_density=0.22,
            window_color=(255, 170, 70, 200),
            seed=33,
            blur=1.0,
        )
    )
    # Foreground tower silhouettes (very dark, very tall).
    fg = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fg)
    for tx, tw, th in [
        (260, 180, 720), (520, 130, 540), (1820, 200, 780),
        (2120, 150, 620), (2300, 110, 540),
    ]:
        fd.rectangle([tx, H - th, tx + tw, H], fill=(6, 1, 2, 255))
        # Subtle window grid.
        for wy in range(H - th + 30, H - 40, 28):
            for wx in range(tx + 14, tx + tw - 10, 20):
                if rng.random() < 0.10:
                    fd.rectangle([wx, wy, wx + 5, wy + 8], fill=(255, 165, 75, 210))
    bg.alpha_composite(fg)

    # Embers rising.
    bg.alpha_composite(
        ember_layer(280, (0.30, 1.00), (255, 220, 140), (255, 90, 30), seed=55)
    )

    # Soft hot air shimmer near the ground.
    haze = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(haze)
    hd.rectangle([0, int(H * 0.82), W, H], fill=(255, 120, 60, 22))
    bg.alpha_composite(haze.filter(ImageFilter.GaussianBlur(80)))

    bg.alpha_composite(noise_texture(intensity=8))
    add_vignette(bg, strength=0.85)
    return bg


def render_thunder_peaks() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#070317"),
        (0.40, "#150830"),
        (0.70, "#2b1255"),
        (1.00, "#050111"),
    ]).convert("RGBA")
    # Distant moon hidden in clouds.
    bg.alpha_composite(radial_glow(W * 0.78, H * 0.22, W * 0.16, "#b3c0ff", 0.4))

    # Storm cloud band.
    clouds = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd = ImageDraw.Draw(clouds)
    rng = random.Random(201)
    for _ in range(22):
        cx = rng.randint(-200, W + 200)
        cy = rng.randint(int(H * 0.06), int(H * 0.42))
        rx = rng.randint(280, 620)
        ry = rng.randint(100, 220)
        gray = rng.randint(8, 30)
        a = rng.randint(120, 220)
        cd.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=(gray, gray, gray + 14, a))
    bg.alpha_composite(clouds.filter(ImageFilter.GaussianBlur(radius=46)))

    # Lightning bolts (multi-pass: big halo + sharp core).
    for seed, (sx, sy, ex, ey, w) in enumerate([
        (int(W * 0.30), 60, int(W * 0.34), int(H * 0.58), 7),
        (int(W * 0.62), 80, int(W * 0.58), int(H * 0.55), 6),
        (int(W * 0.50), 30, int(W * 0.52), int(H * 0.50), 5),
    ]):
        bolt = lightning_bolt((sx, sy), (ex, ey), width=w, color="#c9efff", seed=seed * 17 + 3)
        halo = bolt.filter(ImageFilter.GaussianBlur(radius=22))
        # Tint the halo a bit cyan.
        bg.alpha_composite(halo)
        bg.alpha_composite(halo)  # extra pass = brighter halo
        bg.alpha_composite(bolt)

    # Rain streaks.
    rain = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rain)
    rng2 = random.Random(202)
    for _ in range(900):
        x = rng2.randint(0, W)
        y = rng2.randint(0, int(H * 0.85))
        ln = rng2.randint(16, 38)
        a = rng2.randint(40, 90)
        rd.line([(x, y), (x - 4, y + ln)], fill=(200, 220, 255, a), width=1)
    bg.alpha_composite(rain.filter(ImageFilter.GaussianBlur(radius=0.4)))

    # Mountain layers (no snow caps — those float in the sky on shallow slopes).
    paint_jagged_peaks(bg, int(H * 0.65), "#100a2e", amp=130, seed=210, blur=2.2, alpha=230)
    paint_jagged_peaks(bg, int(H * 0.76), "#08051a", amp=180, seed=211, blur=1.3, alpha=250)
    paint_jagged_peaks(bg, int(H * 0.90), "#020107", amp=110, seed=212, blur=1.0, alpha=255)

    # Backlight illuminating the peaks from the bolt cluster.
    bg.alpha_composite(radial_glow(W * 0.45, H * 0.40, W * 0.45, "#7e9bff", 0.30))

    bg.alpha_composite(noise_texture(intensity=8))
    add_vignette(bg, strength=0.80, inner=0.50)
    return bg


def render_cosmic_dawn() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#0a021a"),
        (0.25, "#1b0a3a"),
        (0.55, "#4a134d"),
        (0.78, "#a0344f"),
        (1.00, "#1a0411"),
    ]).convert("RGBA")
    # Star field on top half.
    bg.alpha_composite(star_field(420, seed=301))

    # Nebula clouds (large blurred colored blobs).
    nebula = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    nd = ImageDraw.Draw(nebula)
    for cx, cy, rx, ry, col, a in [
        (W * 0.20, H * 0.22, 760, 320, (138, 70, 220), 130),
        (W * 0.78, H * 0.28, 820, 360, (220, 60, 140), 120),
        (W * 0.50, H * 0.10, 1200, 280, (90, 120, 240), 90),
    ]:
        nd.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=col + (a,))
    bg.alpha_composite(nebula.filter(ImageFilter.GaussianBlur(radius=110)))

    # Twin rising suns.
    bg.alpha_composite(radial_glow(W * 0.34, H * 0.58, W * 0.28, "#ffd06a", 0.85))
    bg.alpha_composite(radial_glow(W * 0.34, H * 0.58, W * 0.10, "#fff2c8", 1.0))
    bg.alpha_composite(radial_glow(W * 0.66, H * 0.62, W * 0.22, "#ff7c8c", 0.75))
    bg.alpha_composite(radial_glow(W * 0.66, H * 0.62, W * 0.08, "#ffd0d0", 1.0))

    # God-rays from sun #1.
    rays = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    cx, cy = W * 0.34, H * 0.58
    for k in range(28):
        ang = -math.pi / 2 + (k - 14) * 0.045
        length = 2400
        x2 = cx + math.cos(ang) * length
        y2 = cy + math.sin(ang) * length
        x3 = cx + math.cos(ang + 0.018) * length
        y3 = cy + math.sin(ang + 0.018) * length
        rd.polygon([(cx, cy), (x2, y2), (x3, y3)], fill=(255, 220, 160, 26))
    bg.alpha_composite(rays.filter(ImageFilter.GaussianBlur(radius=18)))

    # Distant alien spires — smoother rolling silhouette for cinematic horizon.
    paint_ridge(bg, int(H * 0.78), "#1a0420", amp=80, freq=0.0017, seed=311, blur=4.0, alpha=230)
    paint_ridge(bg, int(H * 0.86), "#0a020e", amp=60, freq=0.0024, seed=312, blur=2.2, alpha=250)

    # A single dramatic shooting star — tapered diamond with bright head halo.
    star_tail = (int(W * 0.18), int(H * 0.06))
    star_head = (int(W * 0.62), int(H * 0.30))
    streak = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(streak)
    # Compute perpendicular for a tapered shape (wide at head, narrow at tail).
    vx, vy = star_head[0] - star_tail[0], star_head[1] - star_tail[1]
    ln = math.hypot(vx, vy)
    nx, ny = -vy / ln, vx / ln  # unit normal
    head_w = 22
    tail_w = 2
    p1 = (star_head[0] + nx * head_w, star_head[1] + ny * head_w)
    p2 = (star_head[0] - nx * head_w, star_head[1] - ny * head_w)
    p3 = (star_tail[0] - nx * tail_w, star_tail[1] - ny * tail_w)
    p4 = (star_tail[0] + nx * tail_w, star_tail[1] + ny * tail_w)
    sdraw.polygon([p1, p2, p3, p4], fill=(220, 235, 255, 230))
    bg.alpha_composite(streak.filter(ImageFilter.GaussianBlur(radius=6.0)))
    # Bright head glow.
    bg.alpha_composite(radial_glow(star_head[0], star_head[1], W * 0.08,
                                   "#ffffff", 0.95))
    bg.alpha_composite(radial_glow(star_head[0], star_head[1], W * 0.18,
                                   "#c0d8ff", 0.45))

    bg.alpha_composite(noise_texture(intensity=8))
    add_vignette(bg, strength=0.78, inner=0.50)
    return bg


def render_frozen_wastes() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#020512"),
        (0.30, "#04122c"),
        (0.65, "#0a2f3e"),
        (1.00, "#01060c"),
    ]).convert("RGBA")
    bg.alpha_composite(star_field(360, seed=401))

    # Aurora ribbons.
    aurora = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ad = ImageDraw.Draw(aurora)
    rng = random.Random(402)
    for band in range(5):
        color = [
            (80, 230, 150, 130),
            (110, 220, 200, 110),
            (160, 110, 230, 100),
            (60, 200, 230, 120),
            (200, 220, 120, 90),
        ][band]
        base_y = int(H * (0.18 + band * 0.06))
        amp = 60 + band * 18
        freq = 0.0017 + band * 0.0003
        phase = rng.random() * math.tau
        prev = None
        for x in range(-50, W + 50, 24):
            y = base_y + amp * math.sin(x * freq + phase) + 12 * math.sin(x * freq * 3 + phase)
            # Draw a vertical light bar of varying height, like aurora curtains.
            bar_h = 240 + 40 * math.sin(x * freq * 1.5 + phase * 2)
            ad.rectangle([x - 14, int(y - bar_h / 2), x + 14, int(y + bar_h / 2)], fill=color)
            prev = (x, y)
    aurora = aurora.filter(ImageFilter.GaussianBlur(radius=42))
    bg.alpha_composite(aurora)
    # A second, sharper highlight pass on the brightest band.
    sharp = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sharp)
    base_y = int(H * 0.24)
    for x in range(-50, W + 50, 24):
        y = base_y + 80 * math.sin(x * 0.0017 + 0.7) + 12 * math.sin(x * 0.0051 + 0.7)
        sd.rectangle([x - 5, int(y - 130), x + 5, int(y + 130)], fill=(160, 255, 200, 200))
    bg.alpha_composite(sharp.filter(ImageFilter.GaussianBlur(radius=14)))

    # Soft moon.
    bg.alpha_composite(radial_glow(W * 0.83, H * 0.16, W * 0.10, "#dde7ff", 0.55))
    bg.alpha_composite(radial_glow(W * 0.83, H * 0.16, W * 0.035, "#ffffff", 1.0))

    # Ice peaks (no per-peak snow caps — they look stuck-on; rely on the
    # slight tint from the aurora reflecting off the ice instead).
    paint_jagged_peaks(bg, int(H * 0.70), "#0c2436", amp=170, seed=411,
                       blur=1.8, alpha=235)
    paint_jagged_peaks(bg, int(H * 0.82), "#04101c", amp=200, seed=412,
                       blur=1.0, alpha=250)
    # Soft snow highlight on top edges of the ice peaks.
    rim = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd_rim = ImageDraw.Draw(rim)
    rd_rim.rectangle([0, int(H * 0.66), W, int(H * 0.74)], fill=(170, 220, 220, 24))
    bg.alpha_composite(rim.filter(ImageFilter.GaussianBlur(radius=30)))

    # Snow plain in the foreground with subtle aurora reflection.
    paint_ridge(bg, int(H * 0.90), "#091a26", amp=18, freq=0.003, seed=420,
                blur=2.0, alpha=255)
    reflect = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(reflect)
    rd.rectangle([0, int(H * 0.88), W, H], fill=(140, 220, 200, 22))
    bg.alpha_composite(reflect.filter(ImageFilter.GaussianBlur(radius=60)))

    # Falling snow flecks — only in the sky region.
    snow_flecks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd2 = ImageDraw.Draw(snow_flecks)
    rng2 = random.Random(421)
    for _ in range(550):
        x = rng2.randint(0, W)
        y = rng2.randint(0, int(H * 0.85))
        r = rng2.choice([1, 1, 2])
        a = rng2.randint(120, 220)
        sd2.ellipse([x - r, y - r, x + r, y + r], fill=(240, 250, 255, a))
    bg.alpha_composite(snow_flecks.filter(ImageFilter.GaussianBlur(radius=0.5)))

    bg.alpha_composite(noise_texture(intensity=6))
    add_vignette(bg, strength=0.78, inner=0.50)
    return bg


def render_volcanic_sky() -> Image.Image:
    bg = vertical_gradient([
        (0.00, "#180108"),
        (0.30, "#3a0a0a"),
        (0.60, "#7d1d0b"),
        (0.85, "#c64518"),
        (1.00, "#1b0506"),
    ]).convert("RGBA")
    # Massive glow above the crater.
    bg.alpha_composite(radial_glow(W * 0.50, H * 0.55, W * 0.55, "#ff6a25", 0.85))
    bg.alpha_composite(radial_glow(W * 0.50, H * 0.55, W * 0.20, "#fff19e", 0.95))

    # Ash plume — large dark blurred column.
    plume = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    pd = ImageDraw.Draw(plume)
    rng = random.Random(501)
    cx = W * 0.50
    for _ in range(40):
        rx = rng.randint(220, 480)
        ry = rng.randint(120, 260)
        y = rng.randint(-40, int(H * 0.55))
        ox = rng.randint(-160, 160)
        gray = rng.randint(12, 38)
        a = rng.randint(140, 220)
        pd.ellipse([cx - rx + ox, y - ry, cx + rx + ox, y + ry], fill=(gray, gray - 2, gray - 4, a))
    bg.alpha_composite(plume.filter(ImageFilter.GaussianBlur(radius=52)))

    # Lightning inside the plume.
    for seed, (sx, sy, ex, ey, w) in enumerate([
        (int(W * 0.48), int(H * 0.05), int(W * 0.50), int(H * 0.40), 5),
        (int(W * 0.55), int(H * 0.12), int(W * 0.52), int(H * 0.38), 4),
    ]):
        bolt = lightning_bolt((sx, sy), (ex, ey), width=w, color="#ffd9a5", seed=seed * 19 + 5)
        halo = bolt.filter(ImageFilter.GaussianBlur(radius=18))
        bg.alpha_composite(halo)
        bg.alpha_composite(bolt)

    # Volcano silhouette — irregular slopes with rocky breaks so it isn't a
    # perfect pyramid.
    volcano = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    vd = ImageDraw.Draw(volcano)
    base_y = int(H * 0.95)
    peak_y = int(H * 0.40)
    vd.polygon([
        (0, H), (0, int(H * 0.96)),
        (int(W * 0.10), int(H * 0.92)),
        (int(W * 0.20), int(H * 0.80)),
        (int(W * 0.26), int(H * 0.78)),
        (int(W * 0.31), int(H * 0.68)),
        (int(W * 0.38), int(H * 0.58)),
        (int(W * 0.42), int(H * 0.50)),
        (int(W * 0.46), peak_y + 8),
        (int(W * 0.485), peak_y - 4),
        (int(W * 0.495), peak_y + 24),
        (int(W * 0.505), peak_y + 30),
        (int(W * 0.515), peak_y + 18),
        (int(W * 0.535), peak_y - 6),
        (int(W * 0.555), peak_y + 6),
        (int(W * 0.60), int(H * 0.55)),
        (int(W * 0.66), int(H * 0.60)),
        (int(W * 0.72), int(H * 0.70)),
        (int(W * 0.80), int(H * 0.80)),
        (int(W * 0.92), int(H * 0.90)),
        (W, int(H * 0.94)), (W, H),
    ], fill=(12, 3, 3, 255))
    bg.alpha_composite(volcano.filter(ImageFilter.GaussianBlur(radius=1.4)))
    # Foothills behind the volcano — hint of distant ridges glowing red.
    paint_ridge(bg, int(H * 0.92), "#1a0606", amp=24, freq=0.0025, seed=540,
                blur=3.0, alpha=200)

    # Lava streams down the slopes — order matters: outer wide red halo first,
    # then orange mid layer, then narrow hot yellow core on top.  Each is its
    # own image so the blur radii don't smear the bright core into white.
    streams = [
        [(W * 0.46, peak_y + 10), (W * 0.44, H * 0.60), (W * 0.42, H * 0.74),
         (W * 0.40, H * 0.88), (W * 0.39, H)],
        [(W * 0.50, peak_y + 30), (W * 0.50, H * 0.62), (W * 0.495, H * 0.78),
         (W * 0.49, H)],
        [(W * 0.54, peak_y + 10), (W * 0.56, H * 0.58), (W * 0.59, H * 0.74),
         (W * 0.62, H * 0.90), (W * 0.65, H)],
    ]
    # Outer red halo — fat, very blurred.
    halo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    for s in streams:
        hd.line([(int(x), int(y)) for x, y in s], fill=(255, 70, 20, 200), width=42)
    bg.alpha_composite(halo.filter(ImageFilter.GaussianBlur(radius=22)))
    # Mid orange layer.
    mid = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    md = ImageDraw.Draw(mid)
    for s in streams:
        md.line([(int(x), int(y)) for x, y in s], fill=(255, 150, 40, 240), width=16)
    bg.alpha_composite(mid.filter(ImageFilter.GaussianBlur(radius=6)))
    # Bright hot core, sharp.
    core = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd_lava = ImageDraw.Draw(core)
    for s in streams:
        cd_lava.line([(int(x), int(y)) for x, y in s], fill=(255, 220, 110, 255), width=5)
    bg.alpha_composite(core.filter(ImageFilter.GaussianBlur(radius=1.0)))

    # Lava pool / crater glow.
    bg.alpha_composite(radial_glow(W * 0.50, H * 0.42, W * 0.10, "#fff4b0", 1.0, falloff=2.6))

    # Embers.
    bg.alpha_composite(
        ember_layer(360, (0.10, 1.00), (255, 230, 150), (255, 90, 30), seed=555)
    )

    bg.alpha_composite(noise_texture(intensity=8))
    add_vignette(bg, strength=0.85, inner=0.45)
    return bg


# ---------- Entry point ----------------------------------------------------


def main() -> None:
    print("Rendering backgrounds...")
    scenes: dict[str, callable] = {
        "burning_city": render_burning_city,
        "thunder_peaks": render_thunder_peaks,
        "cosmic_dawn": render_cosmic_dawn,
        "frozen_wastes": render_frozen_wastes,
        "volcanic_sky": render_volcanic_sky,
    }
    for name, fn in scenes.items():
        print(f"  > {name}")
        img = fn()
        img = img.convert("RGB")
        path = OUT / f"bg_{name}.png"
        img.save(path, "PNG", optimize=True)
        print(f"    wrote {path.name} ({path.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
