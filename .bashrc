#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ..='cd ..'
alias python="python3"
alias vim=nvim
alias dotfiles='/usr/bin/git --git-dir=$HOME/dotfiles/ --work-tree=$HOME'
PS1='[\u@\h \W]\$ '
export SUDO_EDITOR=nvim
export EDITOR='/usr/bin/vim'
export VISUAL='/usr/bin/vim'

export PATH=/home/drew/.local/bin:$PATH
export HISTCONTROL=ignoreboth
HISTSIZE=1000
HISTFILESIZE=2000
