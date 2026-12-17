#!/usr/bin/env python3
"""Make the colour palette for a wallpaper.

matugen picks the Material You colours from the picture. On top of those this adds what the
templates and socat also need: 16 terminal colours and a set of named accents (red, peach,
teal, ...), each a fixed colour turned towards the wallpaper's hue so they still look apart.

    palette.py [--mode dark|light] [--variant content] [WALLPAPER]

With no wallpaper, uses the last one. Writes ~/.local/state/theming/scheme.json:
    {"wallpaper": ..., "mode": ..., "variant": ..., "colours": {"primary": "#rrggbb", ...}}
Colour names are matugen's (snake_case: on_surface, surface_container_high, ...).
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

from materialyoucolor.blend import Blend
from materialyoucolor.hct import Hct
from materialyoucolor.utils.math_utils import difference_degrees, rotation_direction, sanitize_degrees_double

HOME = Path.home()
STATE = Path(os.environ.get("XDG_STATE_HOME", HOME / ".local/state")) / "theming"
SCHEME = STATE / "scheme.json"


def hct(hex_):
    return Hct.from_int(int("FF" + hex_.lstrip("#"), 16))


def to_hex(h):
    return "#%06x" % (h.to_int() & 0xFFFFFF)


# Terminal colours (gruvbox) and named accents (catppuccin) that get turned towards the wallpaper.
TERM = {
    "dark": ["282828", "CC241D", "98971A", "D79921", "458588", "B16286", "689D6A", "A89984",
             "928374", "FB4934", "B8BB26", "FABD2F", "83A598", "D3869B", "8EC07C", "EBDBB2"],
    "light": ["FDF9F3", "FF6188", "A9DC76", "FC9867", "FFD866", "F47FD4", "78DCE8", "333034",
              "121212", "FF6188", "A9DC76", "FC9867", "FFD866", "F47FD4", "78DCE8", "333034"],
}
NAMED = ["rosewater", "flamingo", "pink", "mauve", "red", "maroon", "peach",
         "yellow", "green", "teal", "sky", "sapphire", "blue", "lavender"]
ACCENTS = {
    "dark": ["f5e0dc", "f2cdcd", "f5c2e7", "cba6f7", "f38ba8", "eba0ac", "fab387",
             "f9e2af", "a6e3a1", "94e2d5", "89dceb", "74c7ec", "89b4fa", "b4befe"],
    "light": ["dc8a78", "dd7878", "ea76cb", "8839ef", "d20f39", "e64553", "fe640b",
              "df8e1d", "40a02b", "179299", "04a5e5", "209fb5", "1e66f5", "7287fd"],
}
SUCCESS = {
    "dark": {"success": "#b5ccba", "on_success": "#213528",
             "success_container": "#374b3e", "on_success_container": "#d1e9d6"},
    "light": {"success": "#4f6354", "on_success": "#ffffff",
              "success_container": "#d1e8d5", "on_success_container": "#0c1f13"},
}


def harmonize(colour, towards, tone_boost):
    """Turn colour's hue most of the way to towards' hue (at most 100 degrees)."""
    turn = min(difference_degrees(colour.hue, towards.hue) * 0.8, 100)
    hue = sanitize_degrees_double(colour.hue + turn * rotation_direction(colour.hue, towards.hue))
    return Hct.from_hct(hue, colour.chroma, colour.tone * (1 + tone_boost))


def mix(a, b, w):
    return Hct.from_int(Blend.cam16_ucs(a.to_int(), b.to_int(), w))


def darken(colour, amount):
    diff = colour.tone * amount
    return Hct.from_hct(colour.hue, colour.chroma - diff / 5, colour.tone - diff)


def run_matugen(wallpaper, mode, variant):
    if not shutil.which("matugen"):
        sys.exit("palette.py: matugen is not installed (sudo pacman -S matugen)")
    cmd = ["matugen", "image", wallpaper, "--mode", mode, "--type", f"scheme-{variant}",
           "--json", "hex", "--dry-run", "--source-color-index", "0"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"palette.py: matugen failed: {(r.stderr or r.stdout).strip()[-500:]}")
    return json.loads(r.stdout)


def pick(value, mode):
    """A colour from matugen's JSON, whichever way it is nested: "#hex", {mode: ...},
    {"default": ...} or {"color": ...}."""
    if isinstance(value, str):
        return value
    if isinstance(value, dict):
        for key in (mode, "default", "color", "hex"):
            if key in value:
                found = pick(value[key], mode)
                if found:
                    return found
    return None


def material_colours(data, mode):
    colours = data.get("colors", data)
    if isinstance(colours.get(mode), dict) and "primary" in colours[mode]:
        colours = colours[mode]  # {"colors": {"dark": {"primary": "#.."}}}
    out = {}
    for name, value in colours.items():
        h = pick(value, mode)
        if isinstance(h, str) and h.startswith("#") and len(h) == 7:
            out[name] = h.lower()
    if "primary" not in out:
        sys.exit("palette.py: no colours in matugen's output")
    return out


def source_colour(data, colours, mode, wallpaper):
    """The colour matugen built the scheme from (falls back to the primary's hue)."""
    for key in ("source_color", "source", "seed"):
        h = pick(data.get(key), mode) if key in data else None
        if isinstance(h, str) and h.startswith("#"):
            return hct(h)
    # matugen 4 has no source colour in its JSON: ask for it (first line = index 0), at tone 50.
    r = subprocess.run(["matugen", "image", wallpaper, "--show-source-colors", "--dry-run",
                        "--source-color-index", "0", "-q"], capture_output=True, text=True)
    lines = [l.strip() for l in r.stdout.splitlines() if l.strip().startswith("#")]
    if r.returncode == 0 and lines:
        s = hct(lines[0])
        return Hct.from_hct(s.hue, s.chroma, 50)
    p = hct(colours["primary"])
    return Hct.from_hct(p.hue, max(p.chroma, 36), 50)


def build(wallpaper, mode, variant):
    data = run_matugen(wallpaper, mode, variant)
    c = material_colours(data, mode)
    key = source_colour(data, c, mode, wallpaper)
    light = mode == "light"

    extra = {"primary_palette_key_color": key}
    for i, h in enumerate(TERM[mode]):
        extra[f"term{i}"] = harmonize(hct(h), key, (0.35 if i < 8 else 0.2) * (-1 if light else 1))
    for name, h in zip(NAMED, ACCENTS[mode]):
        extra[name] = harmonize(hct(h), key, -0.2 if light else 0.05)

    surface, outline = hct(c["surface"]), hct(c.get("outline", c["on_surface"]))
    for i, w in enumerate((0.14, 0.29, 0.43)):
        extra[f"surface{i}"] = mix(surface, outline, w)
    for i, w in enumerate((0.57, 0.71, 0.86)):
        extra[f"overlay{i}"] = mix(surface, outline, w)
    extra["base"] = surface
    extra["mantle"] = darken(surface, 0.03)
    extra["crust"] = darken(surface, 0.05)

    c.update({k: to_hex(v) for k, v in extra.items()})
    c["text"] = c.get("on_background", c["on_surface"])
    c["subtext1"] = c.get("on_surface_variant", c["on_surface"])
    c["subtext0"] = c.get("outline", c["on_surface"])
    for k, v in SUCCESS[mode].items():
        c.setdefault(k, v)
    return c


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("wallpaper", nargs="?")
    ap.add_argument("--mode", choices=("dark", "light"))
    ap.add_argument("--variant", help="matugen scheme type without 'scheme-' (content, tonal-spot, ...)")
    a = ap.parse_args()

    old = json.loads(SCHEME.read_text()) if SCHEME.is_file() else {}
    wallpaper = a.wallpaper or old.get("wallpaper")
    if not wallpaper:
        sys.exit("palette.py: no wallpaper given and none saved yet")
    wallpaper = str(Path(wallpaper).expanduser().resolve())
    if not Path(wallpaper).is_file():
        sys.exit(f"palette.py: no such file: {wallpaper}")
    mode = a.mode or old.get("mode", "dark")
    variant = a.variant or old.get("variant", "content")

    scheme = {"wallpaper": wallpaper, "mode": mode, "variant": variant,
              "colours": build(wallpaper, mode, variant)}
    STATE.mkdir(parents=True, exist_ok=True)
    tmp = SCHEME.with_suffix(".tmp")
    tmp.write_text(json.dumps(scheme, indent=2) + "\n")
    os.replace(tmp, SCHEME)


if __name__ == "__main__":
    main()
