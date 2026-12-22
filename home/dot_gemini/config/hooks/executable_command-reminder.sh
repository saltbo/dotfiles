#!/bin/bash
# PreToolUse hook for run_command. Antigravity reports a background command that
# is still running only when the model asks for it, which it rarely does. This
# asks after 5 minutes. Commands run through tend report that themselves.
jq -c '
  if .toolCall.args.NotificationTimeoutSeconds
    or (.toolCall.args.CommandLine // "" | test("(^|[;&|(\\s])tend (run|until|next|watch) "))
  then {} else {overwrite: {NotificationTimeoutSeconds: 300}} end'
