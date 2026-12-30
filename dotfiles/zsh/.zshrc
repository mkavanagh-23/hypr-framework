export GOPATH="$HOME/.go"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_SCREENSHOTS_DIR="$HOME/Pictures/Screenshots"
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
mkdir -p "${HISTFILE:h}"

# If you come from bash you might have to change your $PATH.
export PATH="$HOME/.local/bin:$PATH"

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
if [[ "$TERM" == "xterm-kitty" ]] || [[ "$TERM" == "xterm-ghostty" ]] || [[ "$TERM" == "tmux-256color" ]]; then
  ZSH_THEME="robbyrussell"
else
  ZSH_THEME="bureau"
fi

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
COMPLETION_WAITING_DOTS="true"

# Completion cache
ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
mkdir -p "${ZSH_COMPDUMP:h}"
autoload -Uz compinit
compinit -d "$ZSH_COMPDUMP"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git fast-syntax-highlighting colored-man-pages fzf-zsh-plugin)

source $ZSH/oh-my-zsh.sh

# User configuration
#source $HOME/.secrets/secrets.env

# You may need to manually set your language environment
export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

# Set the manpager program
export MANPAGER="nvim +Man!"

export DOTFILES_DIR="$HOME/.dotfiles"

# Enable Carapace completion engine
export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense' # optional
zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
source <(carapace _carapace)

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
#if [[ "$TERM" == "xterm-kitty" ]]; then
#  alias ssh-jellyfin='kitten ssh $JELLYFIN_USER@$JELLYFIN_ADDRESS'
#  alias ssh-server='kitten ssh $SERVER_USER@$SERVER_ADDRESS'
#else
#  alias ssh-jellyfin='ssh $JELLYFIN_USER@$JELLYFIN_ADDRESS'
#  alias ssh-server='ssh $SERVER_USER@$SERVER_ADDRESS'
#fi

#alias sftp-server='sftp $SERVER_USER@$SERVER_ADDRESS:/downloads'
#alias sftp-jellyfin='sftp $JELLYFIN_USER@$JELLYFIN_ADDRESS'
alias empty-trash='sudo rm -rf --interactive $HOME/.Trash/*'
#alias esp32serial='screen /dev/ttyUSB0 115200'

#Use zoxide instead of cd
eval "$(zoxide init --cmd cd zsh)"

# Set the starship prompt
if [[ "$TERM" == "xterm-kitty" ]] || [[ "$TERM" == "xterm-ghostty" ]] || [[ "$TERM" == "tmux-256color" ]]; then
  eval "$(starship init zsh)"
  alias ls="eza --icons=auto"
  alias duf='duf --hide-fs tmpfs,devtmpfs'
  alias vim='nvim'
else
  alias ls="eza"
  alias duf='duf --hide-fs tmpfs,devtmpfs -style ascii'
fi
alias la="ls -a"
alias stow-config="stow --dir=$HOME/.dotfiles/dotfiles --target=$HOME"

# Colors of file names in ls, completions, fd and tree. The numbers are the terminal's own colors,
# so they follow the mode by themselves. #6c6874 is readable in both modes, unlike the terminal's
# dark gray (90), and no file type gets a solid background
_oldworld_dim='38;2;108;104;116'
# The console has only 16 colors, and dark gray is readable there
[[ $TERM == linux ]] && _oldworld_dim='90'
eval "$(dircolors -b)"
LS_COLORS="${LS_COLORS//=00;90/=$_oldworld_dim}"
LS_COLORS="${(j.:.)${(@)${(@s.:.)LS_COLORS}:#(pi|so|do|bd|cd|or|su|sg|tw|ow|st)=*}}"
LS_COLORS+=":pi=33:so=35:do=35:bd=01;33:cd=01;33:or=01;31:su=01;31:sg=01;31:tw=01;34:ow=01;34:st=01;34"
export LS_COLORS
export EZA_COLORS="xx=${_oldworld_dim}:tm=${_oldworld_dim}"
unset _oldworld_dim
# Completions that don't come from Carapace, which reads LS_COLORS itself
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Ctrl+T (files), Ctrl+R (history) and Alt+C (folders). fzf-zsh-plugin only looks for these in ~/.fzf
[[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh

# Follow ~/.scripts/theme-switch.sh. Runs before every prompt, so open shells switch too
_oldworld_theme() {
  local state="$HOME/.local/state/oldworld" config="$HOME/.config/starship.toml" mode=""
  [[ -r $state/mode ]] && mode=$(<$state/mode)

  # The console is always dark and has only 16 colors, set by /etc/vtrgb (see system/README.md)
  if [[ $TERM == linux ]]; then
    export BAT_THEME="ansi"
    export FZF_DEFAULT_OPTS="--color=16,fg:7,bg:0,hl:1,fg+:15,bg+:0,hl+:5,info:5,prompt:5 \
--color=pointer:3,marker:3,spinner:3,header:2,border:8,gutter:0"
    return 0
  fi

  if [[ $mode != "$_oldworld_shell_mode" ]]; then
    _oldworld_highlight "$mode"
    typeset -g _oldworld_shell_mode=$mode
  fi

  if [[ $mode == light ]]; then
    # Starship can't choose a palette by itself, so it gets a copy of the config with the light one
    if [[ ! $state/starship.toml -nt $config ]]; then
      sed "s/^palette = .*/palette = 'oldworld_light'/" "$config" >| "$state/starship.toml"
    fi
    export STARSHIP_CONFIG="$state/starship.toml"
    export BAT_THEME="oldworld-light"

    export FZF_DEFAULT_OPTS=" \
--color=light,bg+:#c4c0cb,bg:#edebf0,spinner:#7e4a2a,hl:#973254 \
--color=fg:#27272a,header:#3c5f48,info:#5c4b94,pointer:#8f3f30 \
--color=marker:#7e4a2a,fg+:#27272a,prompt:#5c4b94,hl+:#933171"
  else
    unset STARSHIP_CONFIG
    unset BAT_THEME # Uses the theme in bat's config

    export FZF_DEFAULT_OPTS=" \
--color=bg+:#3b3b3e,bg:#161617,spinner:#e6b99d,hl:#ea83a5 \
--color=fg:#c9c7cd,header:#90b99f,info:#aca1cf,pointer:#f5e0dc \
--color=marker:#e6b99d,fg+:#c9c7cd,prompt:#aca1cf,hl+:#e29eca"
  fi
}
autoload -Uz add-zsh-hook
# The syntax highlighting mostly uses the terminal's colors. The rest are fixed pale colors and
# dark backgrounds, so light mode replaces those
typeset -gA _oldworld_highlight_dark
_oldworld_highlight() {
  if [[ $1 != light ]]; then
    (( $#_oldworld_highlight_dark )) && FAST_HIGHLIGHT_STYLES=("${(@kv)_oldworld_highlight_dark}")
    return 0
  fi

  (( $#FAST_HIGHLIGHT_STYLES )) || return 0
  # The colors inside $(...) are normally only loaded once they are needed
  if (( ! ${+FAST_HIGHLIGHT_STYLES[freedefault]} )) && [[ -r $FAST_WORK_DIR/secondary_theme.zsh ]]; then
    source "$FAST_WORK_DIR/secondary_theme.zsh"
  fi
  _oldworld_highlight_dark=("${(@kv)FAST_HIGHLIGHT_STYLES}")

  local -A fg=(
    69 blue 70 green 109 cyan 110 cyan 112 green 113 blue 116 cyan 118 green
    130 '#8f3f30' 150 green 166 '#8f3f30' 180 yellow 183 magenta black '#6c6874'
  )
  local -A bg=(blue '#c4c0cb' 18 '#dbd8e0' 19 '#dbd8e0' 52 '#ecd3dc' 55 '#d3e0d8')
  local key part
  local -a parts
  for key in "${(@k)FAST_HIGHLIGHT_STYLES}"; do
    parts=()
    for part in "${(@s:,:)FAST_HIGHLIGHT_STYLES[$key]}"; do
      case $part in
        fg=*) part="fg=${fg[${part#fg=}]:-${part#fg=}}" ;;
        bg=*) part="bg=${bg[${part#bg=}]:-${part#bg=}}" ;;
      esac
      parts+=("$part")
    done
    FAST_HIGHLIGHT_STYLES[$key]="${(j:,:)parts}"
  done
}

add-zsh-hook precmd _oldworld_theme
# Also now, for anything that uses these before the first prompt
_oldworld_theme

export PROMPT_EOL_MARK=''
setopt PROMPT_SP

# Autostart hyprland at login
# Check for SSH and TMUX sessions
#if [ -z "$SSH_CONNECTION" ] && [ "$TERM" != "tmux-256color" ]; then
#    source $HOME/.profile
#fi
