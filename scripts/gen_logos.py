#!/usr/bin/env python3
"""Render distinctive multi-layered team / default crest SVGs.

These are NOT copies of any real esports logo (Vitality / Spirit / etc.).
They are stylised SVG crests built from primitive geometric layers — each
team gets:

- a unique two-colour palette,
- a coloured shield (radial gradient + dark border),
- a team-specific glyph layer (chevron, bolt, sigma, star, dagger, etc.),
- a bold 2–4-letter abbreviation,
- consistent 512×512 viewBox for clean rendering at any HUD size.

The default-team crests (default_wolves, default_phoenix, etc.) follow the
same skeleton but use motif-specific glyphs for the "create custom team"
picker.

Output: resources/logos/*.svg (committed).
"""
from __future__ import annotations

from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "resources" / "logos"
OUT.mkdir(parents=True, exist_ok=True)


SHIELD_PATH = (
    "M256 24 L448 96 L448 296 C448 408 360 472 256 496 "
    "C152 472 64 408 64 296 L64 96 Z"
)
INNER_PATH = (
    "M256 60 L420 122 L420 296 C420 392 348 444 256 466 "
    "C164 444 92 392 92 296 L92 122 Z"
)


def crest(
    filename: str,
    label: str,
    primary: str,
    accent: str,
    text_color: str,
    glyph_svg: str,
    font_size: int = 132,
    label_y: int = 320,
) -> None:
    """Write one crest SVG."""
    svg = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <defs>
    <radialGradient id="bg" cx="50%" cy="40%" r="70%">
      <stop offset="0%" stop-color="{primary}" stop-opacity="1"/>
      <stop offset="100%" stop-color="{primary}" stop-opacity="0.55"/>
    </radialGradient>
    <linearGradient id="hi" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#ffffff" stop-opacity="0.30"/>
      <stop offset="55%" stop-color="#ffffff" stop-opacity="0"/>
    </linearGradient>
  </defs>
  <!-- Outer dark border -->
  <path d="{SHIELD_PATH}" fill="#0c0f14" stroke="{accent}" stroke-width="6"/>
  <!-- Coloured fill -->
  <path d="{INNER_PATH}" fill="url(#bg)"/>
  <!-- Top gloss -->
  <path d="{INNER_PATH}" fill="url(#hi)"/>
  <!-- Team glyph -->
  <g fill="{accent}" stroke="{text_color}" stroke-width="2" stroke-linejoin="round">
    {glyph_svg}
  </g>
  <!-- Team abbreviation -->
  <text x="256" y="{label_y}" text-anchor="middle"
        font-family="Inter, Segoe UI, Arial Black, sans-serif"
        font-weight="900" font-size="{font_size}"
        fill="{text_color}" letter-spacing="4">{label}</text>
</svg>
"""
    (OUT / filename).write_text(svg, encoding="utf-8")


# ---- Glyphs (each draws over the shield, roughly centred at 256,200) -------


def glyph_chevron() -> str:
    # Three nested chevrons.
    return (
        "<polyline points='150,210 256,140 362,210' fill='none' stroke-width='22'/>"
        "<polyline points='170,250 256,190 342,250' fill='none' stroke-width='16'/>"
        "<polyline points='190,290 256,240 322,290' fill='none' stroke-width='12'/>"
    )


def glyph_bolt() -> str:
    return (
        "<polygon points='246,120 286,120 256,210 296,210 226,300 256,220 216,220'/>"
    )


def glyph_star() -> str:
    # Five-pointed star.
    return (
        "<polygon points='256,120 280,190 354,190 294,232 318,302 256,260 194,302 218,232 158,190 232,190'/>"
    )


def glyph_cross_circle() -> str:
    return (
        "<circle cx='256' cy='200' r='70' fill='none' stroke-width='12'/>"
        "<rect x='246' y='130' width='20' height='140' rx='4'/>"
        "<rect x='186' y='190' width='140' height='20' rx='4'/>"
    )


def glyph_hex_ring() -> str:
    return (
        "<polygon points='256,120 326,160 326,240 256,280 186,240 186,160' "
        "fill='none' stroke-width='14'/>"
        "<polygon points='256,160 296,184 296,232 256,256 216,232 216,184'/>"
    )


def glyph_dagger() -> str:
    return (
        "<polygon points='256,120 270,200 286,240 256,280 226,240 242,200'/>"
        "<rect x='200' y='190' width='112' height='14' rx='4'/>"
    )


def glyph_jaguar() -> str:
    # Stylised feline head silhouette.
    return (
        "<polygon points='256,140 220,160 200,200 200,250 220,290 256,300 292,290 312,250 312,200 292,160'/>"
        "<polygon points='220,160 210,130 240,150' fill='#0c0f14'/>"
        "<polygon points='292,160 302,130 272,150' fill='#0c0f14'/>"
        "<circle cx='230' cy='220' r='8' fill='#0c0f14'/>"
        "<circle cx='282' cy='220' r='8' fill='#0c0f14'/>"
    )


def glyph_axes() -> str:
    return (
        "<polygon points='200,140 216,140 230,300 214,300'/>"
        "<polygon points='312,140 296,140 282,300 298,300'/>"
        "<polygon points='180,160 230,160 240,210 170,210'/>"
        "<polygon points='332,160 282,160 272,210 342,210'/>"
    )


def glyph_phoenix() -> str:
    return (
        "<polygon points='256,120 230,170 200,180 240,200 220,250 256,225 292,250 272,200 312,180 282,170'/>"
        "<polygon points='256,225 240,300 256,275 272,300'/>"
    )


def glyph_wolf() -> str:
    return (
        "<polygon points='180,160 220,140 256,170 292,140 332,160 312,220 332,280 290,280 256,250 222,280 180,280 200,220'/>"
        "<circle cx='228' cy='210' r='7' fill='#0c0f14'/>"
        "<circle cx='284' cy='210' r='7' fill='#0c0f14'/>"
    )


def glyph_skull() -> str:
    return (
        "<polygon points='200,160 312,160 332,210 312,280 280,300 232,300 200,280 180,210'/>"
        "<circle cx='226' cy='220' r='14' fill='#0c0f14'/>"
        "<circle cx='286' cy='220' r='14' fill='#0c0f14'/>"
        "<polygon points='246,260 266,260 256,290' fill='#0c0f14'/>"
    )


def glyph_eagle() -> str:
    return (
        "<polygon points='256,130 220,180 160,180 220,220 180,290 256,250 332,290 292,220 352,180 292,180'/>"
        "<polygon points='256,250 250,300 262,300' fill='#0c0f14'/>"
    )


def glyph_dragon() -> str:
    return (
        "<polygon points='200,180 232,160 256,180 280,160 312,180 296,220 312,260 256,240 200,260 216,220'/>"
        "<polygon points='256,180 248,210 256,230 264,210' fill='#0c0f14'/>"
    )


def glyph_shield_inner() -> str:
    return (
        "<polygon points='256,140 320,180 320,260 256,300 192,260 192,180'/>"
        "<polyline points='256,160 256,290' fill='none' stroke-width='10'/>"
        "<polyline points='208,225 304,225' fill='none' stroke-width='10'/>"
    )


# ---- Crest definitions -----------------------------------------------------


# Team crests — distinct palettes that suggest the real team without copying.
TEAMS = [
    ("vitality.svg",  "VIT",  "#FFD60A", "#0d0d0d", "#0d0d0d", glyph_bolt()),
    ("spirit.svg",    "SPT",  "#9b3a3a", "#f1e4d2", "#f1e4d2", glyph_cross_circle()),
    ("mouz.svg",      "MZ",   "#ff2d2d", "#0d0d0d", "#0d0d0d", glyph_hex_ring()),
    ("faze.svg",      "FAZ",  "#e6332a", "#0d0d0d", "#0d0d0d", glyph_chevron()),
    ("navi.svg",      "NAV",  "#fdc500", "#000000", "#000000", glyph_star()),
    ("g2.svg",        "G2",   "#cdd1c8", "#000000", "#000000", glyph_shield_inner()),
    ("mongolz.svg",   "MGZ",  "#4a3b9b", "#f6c84c", "#f6c84c", glyph_axes()),
    ("astralis.svg",  "AST",  "#c8102e", "#f1f5fa", "#f1f5fa", glyph_star()),
    ("furia.svg",     "FUR",  "#0e0e0e", "#27c46a", "#27c46a", glyph_jaguar()),
    ("3dmax.svg",     "3DM",  "#1aa1ff", "#f5fbff", "#f5fbff", glyph_hex_ring()),
    ("heroic.svg",    "HER",  "#1d345a", "#f1d05b", "#f1d05b", glyph_shield_inner()),
    ("pain.svg",      "PAIN", "#d32027", "#f1f5fa", "#f1f5fa", glyph_dagger()),
]

# Default crests offered when the user creates a custom team.
DEFAULTS = [
    ("default_wolves.svg",  "WLV",  "#234057", "#9fb4c6", "#f1f5fa", glyph_wolf()),
    ("default_phoenix.svg", "PHX",  "#5a1410", "#ff8a3a", "#fff1c5", glyph_phoenix()),
    ("default_skull.svg",   "SKL",  "#171717", "#d8d8d8", "#f5f5f5", glyph_skull()),
    ("default_dragon.svg",  "DRG",  "#1c5c34", "#e8c452", "#f5fbe6", glyph_dragon()),
    ("default_eagle.svg",   "EGL",  "#1e2638", "#c8b56a", "#f5f3e6", glyph_eagle()),
    ("default_shield.svg",  "SLD",  "#3a3a3a", "#3fdcff", "#f1fbff", glyph_shield_inner()),
]


for fn, label, primary, accent, text_color, glyph in TEAMS + DEFAULTS:
    font = 120 if len(label) >= 4 else 132
    crest(fn, label, primary, accent, text_color, glyph, font_size=font)


print(f"Wrote {len(TEAMS) + len(DEFAULTS)} crest SVGs to {OUT}")
