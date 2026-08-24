# .bashrc — tracked in github.com/smilepl0x/.dotfiles, symlinked from ~/.bashrc.
# Machine-specific and private bits (printers, LAN addresses) live in
# ~/.bashrc.local, which is NOT tracked. Recreate that file on a new machine.

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Path is Void's; guard so this sources cleanly on macOS/other distros too.
[ -f /usr/share/git/git-prompt.sh ] && source /usr/share/git/git-prompt.sh

alias ls='ls --color=auto'


PS1="\u@\h:\W$(__git_ps1)$ "

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

# Private, per-machine aliases and functions.
[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"
