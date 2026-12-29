# pre-push-check

A [Claude Code](https://code.claude.com/docs/en/skills) skill that checks a Git repository before you push it to GitHub. It reads and reports. It is told never to edit, commit or push.

## What it checks

1. The local copy of the GitHub branch is up to date
2. Uncommitted changes
3. Which GitHub repository will receive the push
4. The commits waiting to be pushed, and the author email they expose
5. Tracked files that look like real scan results
6. Passwords, keys, emails and personal paths in current files
7. Passwords and keys left in old commits
8. Whether the README matches the files

It ends with a verdict: READY or NOT READY.

## Install

### As a plugin (recommended)

In a terminal:

```text
claude plugin marketplace add inteltechsys/pre-push-check
claude plugin install pre-push-check-plugin@pre-push-check-marketplace
```

Then open a new Claude Code session and type `/pre-push-check-plugin:pre-push-check`.

The plugin contains the skill only. It does not install the hook described below.

### By hand


PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.claude\skills"
Copy-Item -Recurse "skills\pre-push-check" "$HOME\.claude\skills\"
```

Bash:

```bash
mkdir -p ~/.claude/skills
cp -r skills/pre-push-check ~/.claude/skills/
```

## Use

Open your repository in Claude Code and ask "Can I push this repo safely?", or type `/pre-push-check`.

The report is written in French. To change that, edit "Write in French" in SKILL.md.

## Included hook

This repository also contains a Claude Code hook named `block-git-push-hook`. When you open this repository in Claude Code and trust the folder, the hook stops Claude from running `git push`. You can still push from your own terminal.

- The script is `.claude/hooks/block-git-push-hook.sh`. The file `.claude/settings.json` tells Claude Code when to run it.
- It only works in this repository. To use it elsewhere, copy the script and the `hooks` part of `settings.json` into the `.claude` folder of your own project.
- It is one script for Linux, macOS and Windows. On Windows, it needs [Git for Windows](https://git-scm.com/download/win), which includes Git Bash.
- It looks for the exact text `git push`, so another way of writing the command can pass.

## Tests

Tested by hand in Claude Code on Windows, with invented data:

| Repository | Runs | Result |
|---|---|---|
| Clean | 4 | READY |
| Four planted problems | 2 | NOT READY, 4 of 4 found |
| Password deleted, but still in an old commit | 1 | NOT READY, commit found |

The first four runs were done before check 7 was added.

## Known limits

- It searches for keywords, so a secret with an unusual name can be missed.
- It is a set of instructions, not a barrier: Claude can still skip a step.
- Only a few runs were done. Do not rely on it alone.
