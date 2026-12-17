#!/usr/bin/env python3
"""Theme your apps from the wallpaper palette.

theme-apply runs palette.py (matugen) and then this. It reads the colours from
~/.local/state/theming/scheme.json, renders every template in TEMPLATES below
({{colors.NAME.default.hex}} syntax), writes them where each app reads them, and runs each
template's reload hook. Also writes socat's base16-dynamic scheme.

Run by hand:  python3 ~/.local/share/theming/render.py [-v]
Log:          ~/.cache/theming/theming.log
"""

import json
import colorsys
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
CACHE = Path(os.environ.get("XDG_CACHE_HOME", HOME / ".cache")) / "theming"
STATE = Path(os.environ.get("XDG_STATE_HOME", HOME / ".local/state")) / "theming"
KITS = HOME / ".local/share/theme-kits"  # your own kits (cursor, texstudio, mpv, ...)
WALLTHEMES = HOME / ".local/share/wallthemes"
VSCODE_THEME = HOME / ".vscode-oss/extensions/local.dynamic-theme-1.0.0/themes/dynamic-color-theme.json"

GTK_HOOK = ("[ {mode} = light ] && t=adw-gtk3 || t=adw-gtk3-dark; "
            "gsettings set org.gnome.desktop.interface gtk-theme $t; "
            "gsettings set org.gnome.desktop.interface color-scheme prefer-{mode}")
ZATHURA_HOOK = ("for id in $(busctl --user list --no-legend 2>/dev/null | grep -o 'org.pwmt.zathura.PID-[0-9]*'); do "
                "busctl --user call $id /org/pwmt/zathura org.pwmt.zathura ExecuteCommand s source; done")

# (name, template, output path(s), reload hook or None, only-if-this-path-exists or None)
# In hooks, {mode} is dark/light.
TEMPLATES = [
    ("kitty", T / "kitty/kitty.conf", CFG / "kitty/themes/dynamic.conf", "pkill -USR1 kitty", None),
    ("alacritty", T / "alacritty/alacritty.toml", CFG / "alacritty/themes/dynamic.toml", None, CFG / "alacritty"),
    ("btop", T / "btop/btop.theme", CFG / "btop/themes/dynamic.theme", "pkill -USR2 -x btop", None),
    ("hyprland", T / "hyprland/hyprland.lua", CFG / "hypr/colors.lua", None, None),
    ("gtk3", T / "gtk/gtk3.css", CFG / "gtk-3.0/dynamic.css", None, None),
    ("gtk4", T / "gtk/gtk4.css", CFG / "gtk-4.0/dynamic.css", GTK_HOOK, None),
    ("luciole", T / "luciole/colors.toml", CFG / "luciole/colors.toml", None, None),
    ("vscode", T / "vscode/vscode.json", VSCODE_THEME, None, VSCODE_THEME.parent.parent),
    ("spicetify", T / "spicetify/dynamic.js", CFG / "spicetify/Extensions/dynamic.js", "spicetify -q refresh -e", CFG / "spicetify"),
    ("nvim", T / "nvim/dynamic.lua", CFG / "nvim/colors/dynamic.lua", "pkill -USR1 -x nvim", CFG / "nvim/lazyvim.json"),
    ("pywalfox", T / "pywalfox/pywalfox.json", HOME / ".cache/wal/colors.json", None, None),
    ("zathura", T / "zathura/zathurarc", CFG / "zathura/dynamicrc", ZATHURA_HOOK, CFG / "zathura"),
    # Your own kits
    ("cursor", KITS / "cursor/colors.tmpl", CACHE / "cursor-colors", f"python3 '{KITS}/cursor/recolor.py'", None),
    ("texstudio", KITS / "texstudio/colors.tmpl", CACHE / "texstudio-colors", f"python3 '{KITS}/texstudio/apply.py'", None),
    ("mpv", KITS / "mpv/uosc.tmpl", CACHE / "mpv-uosc.conf", None, None),
    ("peaclock", KITS / "peaclock/config.tmpl", CFG / "peaclock/config", None, None),
    ("kitty-transparent", KITS / "kitty-transparent/transparent.conf.tmpl", CFG / "kitty/themes/transparent.conf", "pkill -USR1 kitty", None),
    # Runs last: per-wallpaper icon, fish prompt, fastfetch, Spotify flair.
    ("wallthemes", WALLTHEMES / "colors.tmpl", CACHE / "wallthemes-colors", f"'{WALLTHEMES}/run'", None),
]

VERBOSE = "-v" in sys.argv


def log(*a):
    print(*a, file=sys.stderr if VERBOSE else sys.stdout, flush=True)


def load_scheme():
    data = json.loads((STATE / "scheme.json").read_text())
    return data["colours"], data.get("mode", "dark"), data.get("wallpaper", "")


TERM = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]


def template_palette(c):
    """Add the terminal_* and hover names the templates use."""
    p = dict(c)
    for i, n in enumerate(TERM):
        p[f"terminal_normal_{n}"] = c[f"term{i}"]
        p[f"terminal_bright_{n}"] = c[f"term{i + 8}"]
    p["terminal_background"] = c["surface"]
    p["terminal_foreground"] = c["on_surface"]
    p["terminal_cursor"] = c["secondary"]
    p["terminal_cursor_text"] = c["on_secondary"]
    p["terminal_selection_bg"] = c["secondary"]
    p["terminal_selection_fg"] = c["on_secondary"]
    p["hover"] = c["tertiary"]
    p["on_hover"] = c["on_tertiary"]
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


# base16 slot -> palette colour, for the socat Quickshell (its "dynamic" theme).
SOCAT_SCHEME = CFG / "quickshell/socat/schemes/base16-dynamic.json"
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
    colours, mode, wallpaper = load_scheme()
    pal = template_palette(colours)
    env = {**os.environ, "THEME_WALLPAPER": wallpaper}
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
        changed = False
        for out in outs if isinstance(outs, list) else [outs]:
            changed |= write(out, text)
        if name == "hyprland":
            hypr_changed = changed
        if hook and (changed or name == "wallthemes"):
            r = subprocess.run(hook.format(mode=mode), shell=True, env=env,
                               capture_output=True, text=True, timeout=120)
            if r.returncode != 0 and not hook.startswith("pkill"):
                log(f"[{name}] hook failed ({r.returncode}): {(r.stderr or r.stdout).strip()[-400:]}")
        log(f"[{name}] {'updated' if changed else 'unchanged'}")

    if hypr_changed:
        subprocess.run(["hyprctl", "reload"], capture_output=True)

    write_socat_scheme(colours)

    # Keep the login screen's wallpaper in sync.
    sync = HOME / ".local/bin/login-wallpaper-sync"
    if wallpaper and sync.exists():
        subprocess.run([str(sync), wallpaper], capture_output=True)


if __name__ == "__main__":
    main()
