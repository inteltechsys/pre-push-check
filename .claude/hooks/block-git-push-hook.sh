#!/bin/sh
# Name:    block-git-push-hook
# Type:    Claude Code hook (PreToolUse event)
# Purpose: stops Claude from running "git push". You can still push yourself.
# Systems: Linux, macOS, and Windows with Git for Windows
# Used by: .claude/settings.json

tool_call=$(cat)

case "$tool_call" in
  *"git push"*)
    echo "Push blocked by block-git-push-hook" >&2
    exit 2
    ;;
esac

exit 0
