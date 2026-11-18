#!/bin/zsh -f
# Simulates Oh My Zsh's load order: `compinit` runs first and writes a comp dump, and only then is
# this plugin sourced, so the dump does not include our Completions/ functions. Checks that they can
# nevertheless be loaded after our precmd hook has run.

cd -- ${0:A:h:h}
setopt extendedglob

typeset -gi failures=0
fail() {
  print -u2 -- "FAIL: $1"
  (( failures++ ))
}

autoload -Uz compinit
compinit -d $HOME/compdump

[[ -v functions[_autocomplete__unambiguous] ]] &&
    fail 'function should not exist before the plugin is loaded'

source ./zsh-autocomplete.plugin.zsh
.autocomplete__compinit:precmd

for name in Completions/_autocomplete__*~*.zwc(N:t); do
  ( builtin autoload +X $name ) 2> /dev/null ||
      fail "$name can't be loaded after a pre-existing compinit"
done

(( failures == 0 ))
