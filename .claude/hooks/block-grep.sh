#!/usr/bin/env bash
# PreToolUse hook: blocks the Grep tool and grep-family commands in Bash.
# Exit 2 sends the message on stderr back to Claude.
set -u

input=$(cat)
tool=$(jq -r '.tool_name // ""' <<<"$input")

message='grep is disabled in this repo. Use Serena: lsp.find_symbol, lsp.find_referencing_symbols, fs.search_for_pattern (text), fs.find_file (names).'

if [ "$tool" = "Grep" ]; then
  echo "$message" >&2
  exit 2
fi

[ "$tool" = "Bash" ] || exit 0

command=$(jq -r '.tool_input.command // ""' <<<"$input")

# A grep-family word in command position: line start, after a pipe or separator, a subshell, or a wrapper such as xargs, sudo, env, rtk, exec.
pattern='(^|[|;&(`]|\$\(|(^|[[:space:]])(xargs|sudo|env|rtk|bypass|exec|-exec|-execdir|time|command|nice)[[:space:]]+|git[[:space:]]+)[[:space:]]*(grep|egrep|fgrep|rg|ag|ack)([[:space:]]|$)'

if [[ "$command" =~ $pattern ]]; then
  echo "$message" >&2
  exit 2
fi

exit 0
