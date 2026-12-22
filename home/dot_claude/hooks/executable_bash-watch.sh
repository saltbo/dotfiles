#!/bin/bash
# PostToolUse hook for Bash, registered with async and asyncRewake, so status 2
# wakes the agent with what is on stderr. Claude Code reports only the end of a
# background command. This reports one that is stuck, slow, or in trouble.
# Commands run through tend report that themselves.
output="$(jq -r '
  select(.tool_input.command | test("(^|[;&|(\\s])tend (run|until|next|watch) ") | not)
  | .tool_response.backgroundOutputPath // empty')"
[ -n "$output" ] || exit 0
event="$(tend watch "$output")"
[ -n "$event" ] || exit 0
printf '%s\n' "$event" >&2
exit 2
