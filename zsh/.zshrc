# history
HISTFILE=$HOME/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory sharehistory histignorealldups histfindnodups
setopt autocd extendedglob

# local bins
[[ -d "$HOME/.local/bin" ]] && path=( "$HOME/.local/bin" $path )
[[ -d "$HOME/.opencode/bin" ]] && path=( "$HOME/.opencode/bin" $path )

# completions (cached dump, rebuild monthly)
autoload -Uz compinit
if [[ -n $HOME/.zcompdump(#qN.mh+1) ]]; then
  compinit
else
  compinit -C
fi
zstyle ":completion:*" menu select
zstyle ":completion:*" matcher-list "m:{a-z}={A-Z}"

# fzf: ctrl-r history, ctrl-t files, alt-c dirs
[[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
[[ -f /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh

# fish-style autosuggestions
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#565f89"

# syntax highlighting — must be sourced last
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# starship prompt
eval "$(starship init zsh)"

# opencode
export PATH=/home/gcain/.opencode/bin:$PATH

# eza as ls (colors on plain ls; icons on ll/la/lt)
alias ls='eza --group-directories-first'
alias ll='eza -la --icons --group-directories-first --git'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'

alias h='herdr'
alias hr='herdr --remote gcain@10.0.4.203'
alias he='herdr --remote gcain@eevi-srv-01'

export EDITOR=nvim VISUAL=nvim
