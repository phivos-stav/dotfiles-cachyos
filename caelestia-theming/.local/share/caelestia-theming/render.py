#!/usr/bin/env python3
"""Theme your apps from Caelestia's colours, using your old Noctalia templates.

Caelestia runs this after every colour change (theme.postHook in
~/.config/caelestia/cli.json). It reads the colours Caelestia picked, renders
every template in TEMPLATES below (same {{colors.NAME.default.hex}} syntax
Noctalia used), writes them to the same places Noctalia did, and runs each
template's post hook. Output files keep their "noctalia" names so app configs
that include them (kitty.conf, alacritty.toml, zathurarc, btop.conf, nvim, ...)
need no changes.

Run by hand:  python3 ~/.local/share/caelestia-theming/render.py [-v]
Log:          ~/.cache/caelestia-theming.log
"""

import colorsys
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HOME = Path.home()
HERE = Path(__file__).resolve().parent
T = HERE / "templates"
CFG = Path(os.environ.get("XDG_CONFIG_HOME", HOME / ".config"))
CACHE = Path(os.environ.get("XDG_CACHE_HOME", HOME / ".cache"))
STATE = Path(os.environ.get("XDG_STATE_HOME", HOME / ".local/state")) / "caelestia"
NL = HOME / ".local/share/noctalia"  # your own kits (cursor, wallthemes, ...)

# (name, template, output path(s), post hook or None, only-if-this-path-exists or None)
# In hooks, {dir} is the template's folder and {mode} is dark/light.
TEMPLATES = [
    ("kitty", T / "kitty/kitty.conf", CFG / "kitty/themes/noctalia.conf", "bash '{dir}/apply.sh'", None),
    ("alacritty", T / "alacritty/alacritty.toml", CFG / "alacritty/themes/noctalia.toml", "bash '{dir}/apply.sh'", None),
    ("btop", T / "btop/btop.theme", CFG / "btop/themes/noctalia.theme", "bash '{dir}/apply.sh'", None),
    ("hyprland", T / "hyprland/hyprland.lua", CFG / "hypr/noctalia.lua", None, None),
    ("gtk3", T / "gtk/gtk3.css", CFG / "gtk-3.0/noctalia.css", None, None),
    ("gtk4", T / "gtk/gtk4.css", CFG / "gtk-4.0/noctalia.css", "bash '{dir}/apply.sh' {mode}", None),
    ("luciole", T / "luciole/colors.toml", CFG / "luciole/colors.toml", None, None),
    ("vscode", T / "vscode/vscode.json", [
        HOME / ".vscode-oss/extensions/noctalia.noctaliatheme-0.0.5-universal/themes/NoctaliaTheme-color-theme.json",
        HOME / ".vscode-oss/extensions/noctalia.noctaliatheme-0.0.5/themes/NoctaliaTheme-color-theme.json",
    ], None, HOME / ".vscode-oss"),
    ("spicetify", T / "spicetify-noctalia/noctalia.js", "spicetify", "bash '{dir}/apply.sh' apply", None),
    ("lazyvim", T / "lazyvim/noctalia.lua", CFG / "nvim/colors/noctalia.lua", "bash '{dir}/apply.sh'", CFG / "nvim/lazyvim.json"),
    ("pywalfox", T / "pywalfox/pywalfox.json", CACHE / "wal/colors.json", None, None),
    ("zathura", T / "zathura/zathurarc", CFG / "zathura/noctaliarc", "bash '{dir}/apply.sh'", CFG / "zathura"),
    # Your own templates (formerly [theme.templates.user.*] in ~/.config/noctalia)
    ("cursor", NL / "cursor/colors.tmpl", CACHE / "noctalia/cursor-colors", f"python3 '{NL}/cursor/recolor.py'", None),
    ("texstudio", NL / "texstudio/colors.tmpl", CACHE / "noctalia/texstudio-colors", f"python3 '{NL}/texstudio/apply.py'", None),
    ("mpv", NL / "mpv/uosc.tmpl", CACHE / "noctalia/mpv-uosc.conf", None, None),
    ("peaclock", NL / "peaclock/config.tmpl", CFG / "peaclock/config", None, None),
    ("kitty-transparent", NL / "kitty-transparent/transparent.conf.tmpl", CFG / "kitty/themes/transparent.conf", "pkill -USR1 kitty || true", None),
    # Runs last: per-wallpaper icon, fish prompt, fastfetch, Spotify flair.
    ("wallthemes", NL / "wallthemes/colors.tmpl", CACHE / "noctalia/wallthemes-colors", f"'{NL}/wallthemes/run'", None),
]

VERBOSE = "-v" in sys.argv


def log(*a):
    print(*a, file=sys.stderr if VERBOSE else sys.stdout, flush=True)


def load_scheme():
    if "SCHEME_COLOURS" in os.environ:
        colours = json.loads(os.environ["SCHEME_COLOURS"])
        mode = os.environ.get("SCHEME_MODE", "dark")
    else:
        data = json.loads((STATE / "scheme.json").read_text())
        colours, mode = data["colours"], data.get("mode", "dark")
    return {k: "#" + v.lstrip("#").lower() for k, v in colours.items()}, mode


def camel(name):
    head, *rest = name.split("_")
    return head + "".join(p.capitalize() for p in rest)


TERM = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]


def noctalia_palette(c):
    """Caelestia colour names -> the names Noctalia templates use."""
    p = {}
    for k, v in c.items():
        if "_" not in k:
            p[re.sub(r"(?<!^)([A-Z])", r"_\1", k).lower()] = v  # onSurface -> on_surface
    for i, n in enumerate(TERM):
        p[f"terminal_normal_{n}"] = c[f"term{i}"]
        p[f"terminal_bright_{n}"] = c[f"term{i + 8}"]
    # Same choices Caelestia makes for terminal escape sequences.
    p["terminal_background"] = c["surface"]
    p["terminal_foreground"] = c["onSurface"]
    p["terminal_cursor"] = c["secondary"]
    p["terminal_cursor_text"] = c["onSecondary"]
    p["terminal_selection_bg"] = c["secondary"]
    p["terminal_selection_fg"] = c["onSecondary"]
    p["hover"] = c["tertiary"]
    p["on_hover"] = c["onTertiary"]
    return p


def rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def lighten(h, amount):
    r, g, b = (x / 255 for x in rgb(h))
    hh, l, s = colorsys.rgb_to_hls(r, g, b)
    r, g, b = colorsys.hls_to_rgb(hh, max(0, min(1, l + amount / 100)), s)
    return "#%02x%02x%02x" % tuple(round(x * 255) for x in (r, g, b))


TAG = re.compile(r"\{\{\s*(.*?)\s*\}\}")


def render(text, pal, mode, wallpaper, missing):
    def sub(m):
        expr = m.group(1)
        if expr == "mode":
            return mode
        if expr == "image":
            return wallpaper
        parts = [x.strip() for x in expr.split("|")]
        mm = re.fullmatch(r"colors\.(\w+)\.(default|dark|light)\.(\w+)", parts[0])
        if not mm:
            return m.group(0)
        name, _, fmt = mm.groups()
        if name not in pal:
            missing.add(name)
        h = pal.get(name, pal["primary"])
        alpha = 1.0
        for f in parts[1:]:
            if f.startswith("lighten"):
                h = lighten(h, float(f.split()[1]))
            elif f.startswith("darken"):
                h = lighten(h, -float(f.split()[1]))
            elif f.startswith("set_alpha"):
                alpha = float(f.split(":")[1])
        if fmt == "hex":
            val = h
        elif fmt == "hex_stripped":
            val = h.lstrip("#")
        elif fmt == "rgba":
            val = "rgba(%d, %d, %d, %s)" % (*rgb(h), alpha)
        elif fmt == "rgb":
            val = "rgb(%d, %d, %d)" % rgb(h)
        elif fmt in ("red", "green", "blue"):
            val = str(rgb(h)[("red", "green", "blue").index(fmt)])
        else:
            missing.add(f"{name}.{fmt}")
            val = h
        for f in parts[1:]:
            mm2 = re.fullmatch(r'replace:\s*"(.*?)"\s*,\s*"(.*?)"', f)
            if mm2:
                val = val.replace(mm2[1], mm2[2])
        return val

    return TAG.sub(sub, text)


def write(path, content):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.is_file() and path.read_text(errors="replace") == content:
        return False
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=f".{path.name}.")
    with os.fdopen(fd, "w") as f:
        f.write(content)
    os.chmod(tmp, 0o644)
    os.replace(tmp, path)
    return True


# base16 slot -> Caelestia colour, for the socat Quickshell (its "caelestia-dynamic" theme).
SOCAT_SCHEME = CFG / "quickshell/socat/schemes/base16-caelestia-dynamic.json"
SOCAT_MAP = {
    "base00": "base", "base01": "mantle", "base02": "surface0", "base03": "surface1",
    "base04": "surface2", "base05": "text", "base06": "rosewater", "base07": "lavender",
    "base08": "error", "base09": "peach", "base0A": "yellow", "base0B": "success",
    "base0C": "teal", "base0D": "primary", "base0E": "mauve", "base0F": "flamingo",
}


def write_socat_scheme(colours):
    if not SOCAT_SCHEME.parent.is_dir():
        return
    text = json.dumps({k: colours[v] for k, v in SOCAT_MAP.items()}, indent="\t") + "\n"
    if SOCAT_SCHEME.is_file() and SOCAT_SCHEME.read_text() == text:
        log("[socat] unchanged")
        return
    # Written in place, not replaced: socat's FileView watch stops working on a replaced file.
    SOCAT_SCHEME.write_text(text)
    log("[socat] updated")


def main():
    colours, mode = load_scheme()
    pal = noctalia_palette(colours)
    wp = STATE / "wallpaper/path.txt"
    wallpaper = wp.read_text().strip() if wp.is_file() else ""
    env = {**os.environ, "NOCTALIA_WALLPAPER_PATH": wallpaper, "CAELESTIA_WALLPAPER": wallpaper}
    hypr_changed = False

    for name, src, outs, hook, needs in TEMPLATES:
        if needs is not None and not Path(needs).exists():
            continue
        if not Path(src).is_file():
            log(f"[{name}] template missing: {src}")
            continue
        missing = set()
        text = render(Path(src).read_text(), pal, mode, wallpaper, missing)
        if missing:
            log(f"[{name}] unknown colours (used primary): {sorted(missing)}")
        if outs == "spicetify":
            r = subprocess.run(["bash", str(T / "spicetify-noctalia/apply.sh"), "output"],
                               capture_output=True, text=True, env=env)
            outs = r.stdout.strip().splitlines()[-1:] if r.returncode == 0 else []
            if not outs:
                log(f"[{name}] spicetify not found, skipped")
                continue
        changed = False
        for out in outs if isinstance(outs, list) else [outs]:
            changed |= write(out, text)
        if name == "hyprland":
            hypr_changed = changed
        if hook and (changed or name in ("wallthemes",)):
            cmd = hook.format(dir=Path(src).parent, mode=mode)
            r = subprocess.run(cmd, shell=True, env=env, capture_output=True, text=True, timeout=120)
            if r.returncode != 0:
                log(f"[{name}] hook failed ({r.returncode}): {(r.stderr or r.stdout).strip()[-400:]}")
        log(f"[{name}] {'updated' if changed else 'unchanged'}")

    if hypr_changed:
        subprocess.run(["hyprctl", "reload"], capture_output=True)

    write_socat_scheme(colours)

    # Keep the login screen's wallpaper in sync (was a Noctalia hook).
    sync = HOME / ".local/bin/login-wallpaper-sync"
    if wallpaper and sync.exists():
        subprocess.run([str(sync), wallpaper], capture_output=True)


if __name__ == "__main__":
    main()
