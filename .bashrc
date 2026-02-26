# .bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return


source /usr/share/git/git-prompt.sh

alias ls='ls --color=auto'
PS1="\033[01;30[\u@\h \[\033[01;37m\]\w\[\033[01;30m\]\$(__git_ps1)\[\033[00m\]\$ "
