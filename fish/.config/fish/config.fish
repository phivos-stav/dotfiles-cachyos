source /usr/share/cachyos-fish-config/cachyos-config.fish

# --- Per-wallpaper prompt + greeting ------------------------------------------
# Symbol, colors and quotes come from the wallthemes kit, regenerated on every
# wallpaper/palette change: ~/.local/share/noctalia/wallthemes (quotes/*.txt,
# FAMILIES in apply.py). Fallback below = the original Berserk look.
set -g pure_symbol_prompt "⚔"
set -g pure_color_prompt_on_success "c3003c"
set -g pure_color_prompt_on_error "ff0040"
set -g wallthemes_quote_color "c3003c"
set -g wallthemes_quotes "Struggle."

set -g __wallthemes_prompt ~/.cache/noctalia/wallthemes/prompt.fish
set -g __wallthemes_mtime 0
function __wallthemes_sync --on-event fish_prompt
    set -l m (path mtime -- $__wallthemes_prompt 2>/dev/null); or return
    test "$m" = "$__wallthemes_mtime"; and return
    set -g __wallthemes_mtime $m
    source $__wallthemes_prompt
end
__wallthemes_sync

# fastfetch logo: random gen 1-3 Pokemon matching the Caelestia scheme (pokemon-logo).
# A --logo given on the command line still wins, since later options override.
function fastfetch --wraps fastfetch
    # Plain `fastfetch` in kitty: animated sprite drawn by kitty itself, behind a placeholder
    if test (count $argv) -eq 0 -a "$TERM" = xterm-kitty -a "$TERM_PROGRAM" != vscode
        set -f logo (pokemon-logo --kitty 2>/dev/null)
    else
        set -f logo (pokemon-logo 2>/dev/null)
    end
    if test -n "$logo"
        command fastfetch --logo $logo $argv
    else
        command fastfetch $argv
    end
end

function fish_greeting
    # VS Code's terminal can't do the kitty protocol; use iTerm2 inline images there
    if test "$TERM_PROGRAM" = vscode
        fastfetch --logo-type iterm
    else
        fastfetch
    end
    if set -q wallthemes_quotes[1]
        set_color --italics $wallthemes_quote_color
        echo "  "(random choice $wallthemes_quotes)
        set_color normal
    end
end

# Default editor: Neovim (LazyVim)
set -gx EDITOR nvim
set -gx VISUAL nvim

# ani-cli video player (mpv + uosc, config in ~/dotfiles/mpv)
set -gx ANI_CLI_PLAYER mpv

# The fastfetch greeting draws its logo with the kitty graphics protocol. Those
# images stay pinned on screen and float over full-screen TUIs (Claude Code)
# when the window is resized/tiled. Wipe them before launching the TUI.
function claude --wraps claude
    if test "$TERM" = xterm-kitty
        printf '\e_Ga=d\e\\'   # kitty graphics: delete all images
    end
    clear
    command claude $argv
end
