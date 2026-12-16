#
# /etc/bash.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Prevent doublesourcing
if [[ -z "$BASHRCSOURCED" ]]; then
  BASHRCSOURCED="Y"

  shopt -s checkwinsize
  PS1='[\u@\h \W]\$ '

  case ${TERM} in
    xterm*|rxvt*|Eterm|aterm|kterm|gnome*|alacritty|foot*|tmux*|screen*)
      PROMPT_COMMAND+=('printf "\033]0;%s@%s:%s\007" "${USER}" "${HOSTNAME%%.*}" "${PWD/#$HOME/\~}"')
      ;;
  esac

  [[ -r /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion
fi
