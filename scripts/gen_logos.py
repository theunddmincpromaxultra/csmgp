#!/usr/bin/env python3
"""Generates simple SVG logos for teams and default custom-team logos.

Each logo is a shield/circle with the team's short tag inside. Run once;
output is committed to resources/logos/.
"""
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "resources" / "logos"
OUT.mkdir(parents=True, exist_ok=True)

# (filename_stem, short_label, primary_hex, accent_hex, shape) tuples.
TEAMS = [
    ("vitality", "VIT", "#FFD60A", "#0d0d0d", "shield"),
    ("spirit",   "SPR", "#86F2F6", "#0d1417", "diamond"),
    ("mouz",     "MZ",  "#E60023", "#0d0d0d", "shield"),
    ("faze",     "FAZE", "#E33C2A", "#0d0d0d", "circle"),
    ("navi",     "NAVI", "#FFE600", "#0d0d0d", "shield"),
    ("g2",       "G2",  "#FFFFFF", "#1a1a1a", "circle"),
    ("mongolz",  "TMZ", "#0aa3c2", "#0d0d0d", "shield"),
    ("astralis", "AST", "#E53935", "#0d0d0d", "shield"),
    ("furia",    "FUR", "#000000", "#000000", "panther"),
    ("3dmax",    "3DM", "#ff5a1f", "#0d0d0d", "diamond"),
    ("heroic",   "HER", "#E64A19", "#0d0d0d", "shield"),
    ("pain",     "PAIN", "#ff2e63", "#0d0d0d", "circle"),
]

DEFAULT_LOGOS = [
    ("default_wolves",  "W", "#e0b66b"),
    ("default_phoenix", "P", "#ff6a3d"),
    ("default_skull",   "S", "#b8b8b8"),
    ("default_dragon",  "D", "#73c45c"),
    ("default_eagle",   "E", "#5fb9ff"),
    ("default_shield",  "X", "#c97bff"),
]


def shape_path(shape: str) -> str:
    if shape == "shield":
        return ('<path d="M256 32 L432 96 L432 304 C432 408 344 472 256 488 '
                'C168 472 80 408 80 304 L80 96 Z" '
                'fill="{bg}" stroke="{accent}" stroke-width="6"/>')
    if shape == "circle":
        return '<circle cx="256" cy="256" r="220" fill="{bg}" stroke="{accent}" stroke-width="6"/>'
    if shape == "diamond":
        return ('<path d="M256 36 L476 256 L256 476 L36 256 Z" '
                'fill="{bg}" stroke="{accent}" stroke-width="6"/>')
    if shape == "panther":
        # Stylised feline silhouette for FURIA-style brand.
        return ('<circle cx="256" cy="256" r="220" fill="#0d0d0d" stroke="{accent}" stroke-width="6"/>'
                '<path d="M120 320 C160 240 220 200 300 200 C360 200 420 240 440 320 '
                'C420 360 380 380 340 380 L210 380 C170 380 140 360 120 320 Z" '
                'fill="#1a1a1a" stroke="{bg}" stroke-width="2"/>')
    return '<rect x="32" y="32" width="448" height="448" fill="{bg}" rx="36" />'


def make_logo(stem: str, label: str, bg: str, accent: str, shape: str) -> str:
    shape_svg = shape_path(shape).replace("{bg}", bg).replace("{accent}", accent)
    text_color = "#0d0d0d" if bg.lower() not in ("#0d0d0d", "#1a1a1a", "#000000") else "#ffffff"
    font_size = 150 if len(label) <= 3 else 110
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">\n'
        f'  {shape_svg}\n'
        f'  <text x="256" y="285" text-anchor="middle" '
        f'font-family="Inter, Segoe UI, Arial, sans-serif" font-weight="900" '
        f'font-size="{font_size}" fill="{text_color}">{label}</text>\n'
        f'</svg>\n'
    )


def make_default_logo(stem: str, label: str, accent: str) -> str:
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">\n'
        '  <defs>\n'
        f'    <linearGradient id="g_{stem}" x1="0" y1="0" x2="1" y2="1">\n'
        f'      <stop offset="0%" stop-color="{accent}"/>\n'
        f'      <stop offset="100%" stop-color="#0d0d0d"/>\n'
        '    </linearGradient>\n'
        '  </defs>\n'
        f'  <path d="M256 32 L432 96 L432 304 C432 408 344 472 256 488 '
        f'C168 472 80 408 80 304 L80 96 Z" fill="url(#g_{stem})" '
        f'stroke="{accent}" stroke-width="6"/>\n'
        f'  <text x="256" y="305" text-anchor="middle" '
        f'font-family="Inter, Segoe UI, Arial, sans-serif" font-weight="900" '
        f'font-size="180" fill="#fafafa">{label}</text>\n'
        '</svg>\n'
    )


def main() -> None:
    for stem, label, bg, accent, shape in TEAMS:
        (OUT / f"{stem}.svg").write_text(make_logo(stem, label, bg, accent, shape))
    for stem, label, accent in DEFAULT_LOGOS:
        (OUT / f"{stem}.svg").write_text(make_default_logo(stem, label, accent))


if __name__ == "__main__":
    main()
