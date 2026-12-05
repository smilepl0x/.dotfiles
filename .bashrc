[[ $- != *i* ]] && return

[ -f /usr/share/git/git-prompt.sh ] && source /usr/share/git/git-prompt.sh

alias ls='ls --color=auto'
PS1='\u@\h:\W$(__git_ps1)$ '

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"
