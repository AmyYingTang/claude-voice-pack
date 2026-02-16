#!/bin/bash
# 🎀 Claude Code Voice Pack - PostToolUse Hook
# Reads tool execution result from stdin (JSON).
# If the tool failed, plays an error sound.
#
# Claude Code passes hook data via stdin as JSON, e.g.:
# {
#   "hook_type": "PostToolUse",
#   "tool_name": "BashTool",
#   "tool_input": { "command": "..." },
#   "tool_result": { "stdout": "...", "stderr": "...", "exitCode": 1 }
# }

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Read stdin (hook JSON payload)
INPUT=$(cat 2>/dev/null || true)

if [ -z "$INPUT" ]; then
  exit 0
fi

# Check for error indicators in the tool result
# Multiple ways a tool failure might be represented:
IS_ERROR=false

# Check exitCode (for BashTool)
EXIT_CODE=$(echo "$INPUT" | jq -r '.tool_result.exitCode // empty' 2>/dev/null)
if [ -n "$EXIT_CODE" ] && [ "$EXIT_CODE" != "0" ]; then
  IS_ERROR=true
fi

# Check for error field
HAS_ERROR=$(echo "$INPUT" | jq -r '.tool_result.error // empty' 2>/dev/null)
if [ -n "$HAS_ERROR" ]; then
  IS_ERROR=true
fi

# Check if stderr is non-empty and exitCode is non-zero
STDERR=$(echo "$INPUT" | jq -r '.tool_result.stderr // empty' 2>/dev/null)
if [ -n "$STDERR" ] && [ "$EXIT_CODE" != "0" ] && [ -n "$EXIT_CODE" ]; then
  IS_ERROR=true
fi

# Only play sound on error
if [ "$IS_ERROR" = "true" ]; then
  bash "$SCRIPT_DIR/play.sh" error
fi

exit 0
