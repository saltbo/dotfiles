#!/bin/bash
# PreToolUse hook for Bash. It caps the foreground timeout, so a long command
# moves to the background at the cap, where bash-watch.sh watches it. Override
# the cap with CLAUDE_BASH_TIMEOUT_CAP_MS.
jq -c --argjson cap "${CLAUDE_BASH_TIMEOUT_CAP_MS:-120000}" '
  .tool_input
  | select(((.run_in_background // false) | not) and (.timeout // 0) > $cap)
  | {hookSpecificOutput: {hookEventName: "PreToolUse", updatedInput: (.timeout = $cap)}}'
