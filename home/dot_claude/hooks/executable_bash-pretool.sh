#!/bin/bash
# PreToolUse hook for Bash. It is the only hook that rewrites Bash input, since
# Claude Code does not merge rewrites from several hooks. It applies RTK's
# rewrite, then caps the foreground timeout so a long or stuck command moves to
# the background at the cap and returns control to the agent instead of
# blocking it. Override the cap with CLAUDE_BASH_TIMEOUT_CAP_MS.
cap="${CLAUDE_BASH_TIMEOUT_CAP_MS:-120000}"
input="$(cat)"
rtk_out=""
command -v rtk >/dev/null && rtk_out="$(printf '%s' "$input" | rtk hook claude 2>/dev/null)"
[ -n "$rtk_out" ] || rtk_out='{}'
jq -cn --argjson in "$input" --argjson rtk "$rtk_out" --argjson cap "$cap" '
  ($rtk.hookSpecificOutput.updatedInput // $in.tool_input) as $ti
  | if ($ti.run_in_background // false) or (($ti.timeout // 0) <= $cap and ($rtk == {})) then
      (if $rtk == {} then empty else $rtk end)
    else
      $rtk * {hookSpecificOutput: {hookEventName: "PreToolUse",
        updatedInput: ($ti + (if ($ti.timeout // 0) > $cap then {timeout: $cap} else {} end))}}
    end'
