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
# Lines 10-49: the $lbuffer/$rbuffer/$query pattern-building logic, up to
# (not including) the `fc -lrm` call.
body=$'local -a words=( "$@" )\nlocal -i CURRENT=$#words\n'
body+=$( sed -n '10,49p' $src )
body+=$'\nprint -r -- "$lbuffer$query$rbuffer"'
functions[query-pattern]=$body

typeset -g QIPREFIX= QISUFFIX=

fc -p
print -s -- 'npm run vue-demo'

pattern=$( query-pattern npm vue )
output="$( fc -lrm "$pattern" -1 1 2> /dev/null )"

[[ $output == *vue-demo* ]] ||
    fail "querying 'vue' should match a history line with an 'n' before 'vue' (pattern: $pattern; output: $output)"

# A line that almost matches should not make the search take exponential time.
for word line in \
    https://github.com/zsh-users/zsh 'git clone https://github.com/zsh-users/zaw' \
    hello_world "export X='${(l:1100::HELLO :):-}'"; do
  fc -p
  print -s -- $line

  pattern=$( query-pattern $word )
  ( ulimit -t 5; fc -lrm "$pattern" -1 1 &> /dev/null )

  # `fc` returns 1 when no line matches, but >128 when it gets killed.
  (( $? < 128 )) ||
      fail "querying '$word' should take less than 5 seconds (pattern: $pattern)"
done

fc -p
print -s -- 'cd HELLO_WORLD'

pattern=$( query-pattern hello_world )
output="$( fc -lrm "$pattern" -1 1 2> /dev/null )"

[[ $output == *HELLO_WORLD* ]] ||
    fail "querying 'hello_world' should match 'HELLO_WORLD' (pattern: $pattern; output: $output)"

if (( failures )); then
  print -u2 -- "$failures failure(s)"
  exit 1
fi
print ok
