#!/bin/bash
# PreToolUse hook for Bash. It is the only hook that rewrites Bash input, since
# Claude Code does not merge rewrites from several hooks. It applies RTK's
# rewrite, caps the foreground timeout so a long command moves to the
# background at the cap, and wraps the command with bbox's agent-run, which
# wakes the agent when the command falls silent or runs long, even after it
# went to the background. Override the cap with CLAUDE_BASH_TIMEOUT_CAP_MS.
cap="${CLAUDE_BASH_TIMEOUT_CAP_MS:-120000}"
input="$(cat)"
rtk_out=""
command -v rtk >/dev/null && rtk_out="$(printf '%s' "$input" | rtk hook claude 2>/dev/null)"
[ -n "$rtk_out" ] || rtk_out='{}'
original="$(jq -c '.tool_input' <<<"$input")"
tool_input="$(jq -cn --argjson in "$input" --argjson rtk "$rtk_out" --argjson cap "$cap" '
  ($rtk.hookSpecificOutput.updatedInput // $in.tool_input)
  | if (.run_in_background // false) or (.timeout // 0) <= $cap then . else .timeout = $cap end')"
if command -v agent-run >/dev/null && jq -e '
    ((.run_in_background // false) | not)
    and (.command | test("^\\s*(sleep|agent-run)\\b") | not)' <<<"$tool_input" >/dev/null; then
  wrapped="$(jq -r '.command' <<<"$tool_input" | agent-run wrap)" &&
    tool_input="$(jq -c --arg command "$wrapped" '.command = $command' <<<"$tool_input")"
fi
[ "$tool_input" = "$original" ] && exit 0
jq -cn --argjson rtk "$rtk_out" --argjson ti "$tool_input" \
  '$rtk * {hookSpecificOutput: {hookEventName: "PreToolUse", updatedInput: $ti}}'
