# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# oh-my-zsh plugins (must be set BEFORE the CachyOS config, which sources oh-my-zsh
# and only uses its default plugin list if this array is empty).
plugins=(
  git                # git aliases: gst, gco, gp, glog, ...
  sudo               # press Esc twice to prefix the current/last command with sudo
  extract            # `x file.tar.gz` extracts any archive
  fzf                # Ctrl+R fuzzy history, Ctrl+T fuzzy file picker, Alt+C fuzzy cd
  colored-man-pages  # readable, colored man pages
  copypath           # `copypath` copies the current dir path to the clipboard
)
(( $+commands[zoxide] )) && plugins+=(zoxide)   # `z proj` jumps to frecent dirs

# Extra completion definitions (pacman package zsh-completions)
[[ -d /usr/share/zsh/site-functions ]] && fpath=(/usr/share/zsh/site-functions $fpath)

# CachyOS base config: oh-my-zsh + powerlevel10k + autosuggestions +
# syntax highlighting + history-substring-search + pkgfile handler
# Its `cleanup` alias runs `pacman -Qtdq` (about 4 s) at every start, so pacman is stubbed
# out while it loads and the alias is redefined to look for orphans only when used.
pacman() { :; }
source /usr/share/cachyos-zsh-config/cachyos-config.zsh
unfunction pacman
alias cleanup='sudo pacman -Rsn $(pacman -Qtdq)'

# Up/Down arrows search history for what you've already typed (fish-style)
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey "$terminfo[kcuu1]" history-substring-search-up
bindkey "$terminfo[kcud1]" history-substring-search-down

# Accept autosuggestion with Ctrl+Space (Right arrow / End also work)
bindkey '^ ' autosuggest-accept

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE

export PATH=$PATH:/home/phivoss/.spicetify

# Default editor: Neovim (LazyVim)
export EDITOR=nvim
export VISUAL=nvim
export ANI_CLI_PLAYER=mpv  # ani-cli video player (mpv + uosc)

# fastfetch logo: random gen 1-3 Pokemon matching the wallpaper palette (pokemon-logo)
fastfetch() {
  local logo
  # Plain `fastfetch` in kitty: animated sprite drawn by kitty itself, behind a placeholder
  if (( $# == 0 )) && [[ $TERM == xterm-kitty && $TERM_PROGRAM != vscode ]]; then
    logo=$(pokemon-logo --kitty 2>/dev/null)
  else
    logo=$(pokemon-logo 2>/dev/null)
  fi
  if [[ -n $logo ]]; then command fastfetch --logo "$logo" "$@"; else command fastfetch "$@"; fi
}

# Greeting: fastfetch on interactive shells
# VS Code's terminal can't do the kitty protocol; use iTerm2 inline images there
if [[ -o interactive ]]; then
  if [[ "$TERM_PROGRAM" == vscode ]]; then
    fastfetch --logo-type iterm
  else
    fastfetch
  fi
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
