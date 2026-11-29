# ~/.bashrc
[ -r ~/.shellenv ] && . ~/.shellenv

case $- in *i*) ;; *) return ;; esac
[[ -n ${__bashrc_loaded-} ]] && return
__bashrc_loaded=1

export PATH="$HOME/.dotfiles/bin:$HOME/.local/bin:$HOME/bin:/usr/local/go/bin:$HOME/.deno/bin:$PATH"
export EDITOR=vim
export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!{node_modules/*,.git/*,seafile/*,.cache/*}"'
export PLAYWRIGHT_MCP_CONFIG=~/.playwright/cli.config.json

HISTSIZE=-1
HISTFILESIZE=-1
HISTCONTROL=ignoreboth
HISTTIMEFORMAT='%F %T '
shopt -s histappend checkwinsize

set -o vi

[[ -z ${BASH_COMPLETION_VERSINFO-} && -f /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ll='ls -la'
alias la='ls -A'
alias dco='docker compose'
alias cdp='source cmd_cdp'
alias ccn='claude --dangerously-skip-permissions'

cc() {
  local project_dir="$HOME/.claude/projects/$(pwd | sed 's|/|-|g')"
  if compgen -G "$project_dir/*.jsonl" >/dev/null; then
    claude --dangerously-skip-permissions -r "$@"
  else
    claude --dangerously-skip-permissions "$@"
  fi
}

eval "$(zoxide init bash)"
for f in /usr/share/fzf/key-bindings.bash /usr/share/doc/fzf/examples/key-bindings.bash; do
  [[ -f $f ]] && . "$f" && break
done
unset f
[[ -f ~/.deno/env ]] && . ~/.deno/env

# Prompt: red * if dirty, green [branch], cyan [cwd], bold $
__git_prompt() {
  local branch
  branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) || return
  local dirty=
  [[ -n $(git status --porcelain 2>/dev/null | head -1) ]] && dirty=$'\001\e[31m\002*\001\e[0m\002'
  printf '%s\001\e[32m\002[%s]\001\e[0m\002' "$dirty" "$branch"
}
PS1='$(__git_prompt)\[\e[36m\][\w]\[\e[0m\]\[\e[1m\]$\[\e[0m\] '

# vi mode: bar cursor in insert, block in normal; up/down search by typed prefix
bind 'set show-mode-in-prompt on'
bind 'set vi-ins-mode-string "\1\e[5 q\2"'
bind 'set vi-cmd-mode-string "\1\e[2 q\2"'
for keymap in vi-insert vi-command; do
  bind -m "$keymap" '"\e[A": history-search-backward'
  bind -m "$keymap" '"\e[B": history-search-forward'
  bind -m "$keymap" '"\eOA": history-search-backward'
  bind -m "$keymap" '"\eOB": history-search-forward'
done
unset keymap
