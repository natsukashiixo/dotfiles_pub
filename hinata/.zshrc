# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# XDG env vars (also loaded by systemd for the desktop session; sourced here for ssh/tty shells)
[ -f "$HOME/.config/environment.d/xdg-ninja.conf" ] && { set -a; source "$HOME/.config/environment.d/xdg-ninja.conf"; set +a; }

# keep zsh's compdump and history out of $HOME
export ZSH_COMPDUMP="$XDG_CACHE_HOME/zsh/zcompdump-$HOST-$ZSH_VERSION"
export HISTFILE="$XDG_STATE_HOME/zsh/history"

#Add Rust Path
export PATH="$CARGO_HOME/bin:$PATH"

# Path to your oh-my-zsh installation.
export ZSH="$XDG_DATA_HOME/oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
git
zsh-autosuggestions
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

export EDITOR='nano'

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

#start Starship
eval "$(starship init zsh)"

#personal aliases
alias ls='lsd'
alias ll='lsd -l'
alias la='lsd -a'
alias lla='lsd -la'
alias ifconfig="echo 'did you mean ip -br a?' ; ip -br a"
alias ipaddr="ip -color -br a"
alias ff="fastfetch"
alias wget='wget --hsts-file="$XDG_DATA_HOME/wget-hsts"'
alias py="$(command -v python3 || command -v python)"
alias unfuckscreens="ddcutil --display 1 setvcp 10 100 && ddcutil --display 2 setvcp 10 100"
alias hyprlockrestart="hyprctl --instance 0 eval 'hl.clear_crashed_lockscreen()'"
# make cat into rainbow vomit
alias cat="bat -pp"

# code paths
export RAIDROOT="/mnt/raid"
alias cdgit='cd "$RAIDROOT/mycode"'
for a in gitclones gitclone; do alias $a='cd "$RAIDROOT/gitclones"'; done
alias workcode='cd "$RAIDROOT/workcode"'

#pacman helpers
alias whichorphans="pacman -Qdtq"
alias removeorphans="pacman -Qdtq | sudo pacman -Rns -"
alias listaur='pacman -Qqm'
alias listpac='comm -23 <(pacman -Qqe | sort) <(pacman -Qqm | sort)'
alias listupdates='command -v checkupdates >/dev/null && checkupdates || echo "install pacman-contrib for checkupdates first pls"'
alias aurupdates='yay -Qua'
alias ballsyupdate='sudo pacman -Syy && sudo pacman -Syu --noconfirm && yay -Syu --noconfirm && pacman -Qdtq | sudo pacman -Rns -'

# wallpaper stuff
alias idolmode='~/scripts/wallpapermode.py idol'
alias vtubermode='~/scripts/wallpapermode.py vtuber'
alias normiemode='~/scripts/wallpapermode.py normie'
alias moviemode='~/scripts/wallpapermode.py movie'
alias wprotate='/home/ntsu/scripts/wallpaper_random.py horiz && /home/ntsu/scripts/wallpaper_random.py vert'

#function aliases
function fuck() { sudo $(fc -ln -1); }

# attempt to always get rsync to show progress
rsync() {
    command rsync --info=progress2 "$@"
}


# jump to a subdirectory in ~/.config
conf() {
  local target="$HOME/.config/${1:-}"
  if [[ -z "$1" ]]; then
    cd "$HOME/.config" || return
  elif [[ -d "$target" ]]; then
    cd "$target" || return
  else
    echo "No such directory: $target"
  fi
}

# smart tab completion for ~/.config subdirs
_conf_complete() {
  _files -W "$HOME/.config" -/
}
compdef _conf_complete conf

# open Hyprland config files quickly
hyprconf() {
  local base="$HOME/.config/hypr"
  local imports_dir="$base/imports"

  # If no argument → edit the main config
  if [[ -z $1 ]]; then
    $EDITOR "$base/hyprland.conf"
    return
  fi

  # Otherwise look for the file inside the imports directory
  local target="$imports_dir/$1"
  if [[ -e $target ]]; then
    $EDITOR "$target"
  else
    echo "No such config: $target"
  fi
}

_hyprconf_complete() {
  # List regular files (no directories) from the imports folder
  _files -W "$HOME/.config/hypr/imports" -/
  _files -W "$HOME/.config/hypr/imports" -g '*conf' -/
}
compdef _hyprconf_complete hyprconf


# activate venv
function va() {
  if [ -f .venv/bin/activate ]; then
    source .venv/bin/activate
  elif [ -f venv/bin/activate ]; then
    source venv/bin/activate
  else
    echo "No .venv found in $(pwd)"
  fi
}

# make shit shut up
shutup() { 
  "$@" >/dev/null 2>&1; 
}

shuterr() {
  "$@" 2>/dev/null;
}

# path env vars
export ZSHCONF="$HOME/.zshrc"
export NNMODELS="/mnt/raid/imagegen/ComfyUI/models/"

# import keys
[ -d "$HOME/.secrets" ] && source "$HOME/.secrets/civapi"

# Created by `pipx` on 2024-08-08 22:05:56
export PATH="$PATH:$HOME/.local/bin:$HOME/.local/share/appimages"

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[[ -f /home/ntsu/.dart-cli-completion/zsh-config.zsh ]] && . /home/ntsu/.dart-cli-completion/zsh-config.zsh || true
## [/Completion]

# test importing llm stuff
source ~/.llms

# function for running playbooks i.e. guest frontends
guest() {
  (cd ~/Projects/proxmoxmig/homelab &&
    ansible-playbook guest.yml -l "${1:?which guest?}" "${@:2}")
}

# Added by Antigravity CLI installer
export PATH="/home/ntsu/.local/bin:$PATH"

#stops tmux mouse bullshit but shadows ssh so idk if i like it
#ssh() {
#  command ssh "$@"
#  local rc=$?
#  [[ -t 1 ]] && printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l'
#  return $rc
#}
