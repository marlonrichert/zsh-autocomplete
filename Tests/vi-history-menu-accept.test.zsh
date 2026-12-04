#!/bin/zsh -f
# In vi command mode, opens the history menu with `k`, then accepts the
# selected line and runs it. Checks that the line runs with its last char.
set -euo pipefail

cd -- ${0:A:h:h}
zmodload zsh/zpty

local tmp=
tmp=$( mktemp -d )
# The quotes make each command's output differ from its command line.
> $tmp/.zshrc <<EOF
PS1='%% '
zstyle ':autocomplete::compinit' arguments -u
source $PWD/zsh-autocomplete.plugin.zsh
bindkey -v
print -s "echo AL''PHA"; print -s "echo BRA''VO"; print -s "echo CHAR''LIE"
EOF

# On some systems, such as GitHub's Ubuntu runners, fpath has group-writable
# dirs. compinit then asks whether to use them, and the keys sent below answer
# that question instead. So the shell under test skips the global rc files
# (-d), which may run compinit, and the plugin runs compinit with -u.
zpty TEST env -i HOME=$tmp ZDOTDIR=$tmp TERM=xterm PATH=$PATH FPATH=$FPATH \
    zsh -d -i

typeset -g output=

# Appends all pending output of the shell under test to $output.
drain() {
  local chunk=
  while zpty -rt TEST chunk; do
    output+=$chunk
  done
  return 0
}

# Sends keys $1 to the shell under test, then waits and drains its output.
send() {
  zpty -wn TEST $1
  sleep 0.5
  drain
}

# Wait for the plugin to load and the first prompt to appear.
integer i
for (( i = 0; i < 100; i++ )); do
  sleep 0.1
  drain
  [[ $output == *'% '* ]] &&
    break
done

local key=
for key in $'\e' k $'\r' $'\r'; do
  send $key
done
send $'exit\r'
zpty -d TEST

if [[ $output != *CHARLIE* ]]; then
  print -u2 -- "FAIL: accepting a history menu line should run it whole;" \
      "output: ${(q+)output}"
  exit 1
fi

print ok

exit 0
