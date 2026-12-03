#!/bin/zsh -f
# `_autocomplete__history_lines` ends with `builtin compadd`, which works only
# inside a completion widget. So this test evaluates the lines that build the
# query pattern straight from the source file, then checks which history line
# `fc` matches with that pattern.

cd -- ${0:A:h:h}
source Tests/__init__.zsh > /dev/null

typeset -gi failures=0
fail() {
  print -u2 -- "FAIL: $1"
  (( failures++ ))
}

src=Completions/_autocomplete__history_lines
# Lines 10-40: the $lbuffer/$rbuffer/$query pattern-building logic, up to
# (not including) the `fc -lrm` call.
body=$'local -a words=( "$@" )\nlocal -i CURRENT=$#words\n'
body+=$( sed -n '10,40p' $src )
body+=$'\nprint -r -- "$lbuffer$query$rbuffer"'
functions[query-pattern]=$body

typeset -g QIPREFIX= QISUFFIX=

fc -p
print -s -- 'npm run vue-demo'

pattern=$( query-pattern npm vue )
output="$( fc -lrm "$pattern" -1 1 2> /dev/null )"

[[ $output == *vue-demo* ]] ||
    fail "querying 'vue' should match a history line with an 'n' before 'vue' (pattern: $pattern; output: $output)"

if (( failures )); then
  print -u2 -- "$failures failure(s)"
  exit 1
fi
print ok
