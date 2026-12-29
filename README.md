# pre-push-check

Check a Git repository **before** you publish it on GitHub.

This project gives [Claude Code](https://code.claude.com/docs/en/overview) a checklist. Claude reads your repository, looks for passwords, private email addresses and forgotten files, then tells you if it is ready to be pushed. It works on **Windows** and **Linux**.

## Contents

1. [Why use it](#why-use-it)
2. [Words to know](#words-to-know)
3. [Requirements](#requirements)
4. [Install](#install)
5. [Use](#use)
6. [What it checks](#what-it-checks)
7. [The hook: block-git-push-hook](#the-hook-block-git-push-hook)
8. [Files](#files)
9. [Update or remove](#update-or-remove)
10. [Troubleshooting](#troubleshooting)
11. [Tests](#tests)
12. [Known limits](#known-limits)
13. [License](#license)

## Why use it

Once something is on a public GitHub repository, anyone can copy it. Deleting it later is not enough, because **Git keeps the old versions**.

Example: you write a password in `config.ini`, make a commit, then delete the password and make a second commit. The file looks clean, but the password is still in the first commit. This tool looks there too.

## Words to know

| Word | Meaning |
|---|---|
| **Repository** (repo) | A project folder whose changes are recorded by Git |
| **Commit** | A saved version of your files, with a message |
| **Push** | Sending your commits from your computer to GitHub |
| **Claude Code** | The Claude tool that can read files and run commands on your computer |
| **Skill** | A text file of instructions that Claude follows for one job. Here: the checklist |
| **Plugin** | A package that contains one or more skills, so they are easy to install |
| **Marketplace** | A list of plugins that tells Claude Code where to find each one |
| **Hook** | A small script that Claude Code runs by itself at a precise moment |

## Requirements

| System | What you need | Why |
|---|---|---|
| **Windows** | [Claude Code](https://code.claude.com/docs/en/setup) | Runs the skill |
| | [Git for Windows](https://git-scm.com/download/win) | Gives you the `git` command, and Git Bash, which runs the hook |
| **Linux** | [Claude Code](https://code.claude.com/docs/en/setup) | Runs the skill |
| | Git. On Debian, Ubuntu, Zorin OS and Kali: `sudo apt install git` | Gives you the `git` command |

Check that both are installed. The commands are the same in PowerShell (Windows) and in Bash (Linux):

```text
claude --version
git --version
```

Each command must show a version number. If you see "not recognized" or "command not found", install the missing tool, then open a new terminal.

## Install

Choose **one** of the two ways. If you do both, the skill appears twice.

### Way 1: as a plugin (recommended)

Open PowerShell on Windows, or Bash on Linux. You can be in any folder.

**Step 1.** Tell Claude Code where the plugin is:

```text
claude plugin marketplace add inteltechsys/pre-push-check
```

- `marketplace add` adds a list of plugins.
- `inteltechsys/pre-push-check` is the address on GitHub: account, then repository.
- You should see: `Successfully added marketplace: pre-push-check-marketplace`

**Step 2.** Install the plugin:

```text
claude plugin install pre-push-check-plugin@pre-push-check-marketplace
```

- `pre-push-check-plugin` is the plugin.
- `@pre-push-check-marketplace` is the list where Claude Code finds it.
- You should see: `Successfully installed plugin`

**Step 3.** Open a **new** Claude Code session. The skill is now available in all your projects.

The plugin contains the skill only. It does **not** install the hook, so it never blocks your own work.

### Way 2: by hand

Use this way if you want to read or change the skill first.

**Step 1.** Download the repository, then enter its folder. Same commands on Windows and Linux:

```text
git clone https://github.com/inteltechsys/pre-push-check.git
cd pre-push-check
```

**Step 2.** Copy the skill into your personal skills folder.

Windows, in PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\.claude\skills"
Copy-Item -Recurse "skills\pre-push-check" "$HOME\.claude\skills\"
```

Linux, in Bash:

```bash
mkdir -p ~/.claude/skills
cp -r skills/pre-push-check ~/.claude/skills/
```

The first line creates the folder if it does not exist. The second line copies the skill into it.

**Step 3.** Open a **new** Claude Code session.

## Use

1. Open **your own** repository in Claude Code, before you push it.
2. Type the command that matches the way you installed it:

| Installed | Type this in Claude Code |
|---|---|
| As a plugin | `/pre-push-check-plugin:pre-push-check` |
| By hand | `/pre-push-check` |

You can also simply ask: "Can I push this repo safely?"

3. Claude asks for permission to run some commands. They read your repository. The skill tells Claude never to edit, commit or push.
4. Read the report. It ends with a verdict:

| Verdict | What to do |
|---|---|
| **READY** | Read the "could not check" part, then push from your own terminal with `git push` |
| **NOT READY** | Fix the problems in the list, commit the changes, and run the check again |

Shortened example, with invented data:

| Check | Where | Result | Detail |
|---|---|---|---|
| Uncommitted changes | Local | OK | None |
| Passwords in current files | Local | OK | None found |
| Passwords in old commits | Local | Problem | Commit `a1b2c3d`, file `config.ini` |

> Verdict: **NOT READY**. A password is still in an old commit.

The real report is written in **French**. To change that, edit "Write in French" at the end of `SKILL.md`.

**If a real password was already pushed, change that password first.** Removing it from the files does not make it safe again.

## What it checks

| # | Check | Why it matters |
|---|---|---|
| 1 | The local copy of the GitHub branch is up to date | The other checks compare your work with it |
| 2 | Uncommitted changes | They would not be sent by the push |
| 3 | Which GitHub repository will receive the push | You could push to the wrong place |
| 4 | The commits waiting to be pushed, and their author email | A private email address becomes public |
| 5 | Tracked files that look like real scan results | They can reveal a client or a network |
| 6 | Passwords, keys, emails and personal paths in current files | Anyone could read and use them |
| 7 | Passwords and keys left in old commits | A deleted password is still in the history |
| 8 | Whether the README matches the files | It is the first page that visitors read |

## The hook: block-git-push-hook

This repository also contains a hook. You do not need it to use the skill. It is here as a working example.

**What it does.** When you open **this** repository in Claude Code and trust the folder, the hook stops Claude from running `git push`. You can still push yourself, from your own terminal.

**How it works:**

1. Claude wants to run a command.
2. Claude Code reads `.claude/settings.json`, which says: before each command, run `block-git-push-hook.sh`.
3. The script reads the command.
4. If the command contains `git push`, the script answers with exit code `2`. For Claude Code, `2` means "stop".
5. Claude sees `Push blocked by block-git-push-hook`. Any other command continues normally.

**Windows and Linux use the same script.** Windows runs it with Git Bash, and Linux with `sh`.

**To use it in another project,** copy these three items into that project:

- `.claude/hooks/block-git-push-hook.sh`
- the `hooks` part of `.claude/settings.json`
- the `*.sh` line of `.gitattributes`

## Files

| File | What it does |
|---|---|
| `skills/pre-push-check/SKILL.md` | **The skill.** The checklist that Claude follows |
| `.claude-plugin/plugin.json` | **The plugin.** Its name, version and author |
| `.claude-plugin/marketplace.json` | **The marketplace.** Tells Claude Code where the plugin is |
| `.claude/hooks/block-git-push-hook.sh` | **The hook.** Stops Claude from running `git push` here |
| `.claude/settings.json` | Tells Claude Code when to run the hook. Claude Code requires this file name |
| `.gitattributes` | Windows and Linux end their lines differently. This file keeps the Linux format for the hook, so it also works after a download on Windows |
| `.gitignore` | Lists the files that Git must not publish, such as passwords and scan results |
| `LICENSE` | The MIT license |
| `README.md` | This page |

## Update or remove

These commands are for the plugin. They are the same in PowerShell and Bash.

Get the latest version, then open a new Claude Code session:

```text
claude plugin marketplace update pre-push-check-marketplace
claude plugin update pre-push-check-plugin@pre-push-check-marketplace
```

Remove the plugin, then its marketplace:

```text
claude plugin uninstall pre-push-check-plugin@pre-push-check-marketplace
claude plugin marketplace remove pre-push-check-marketplace
```

If you installed the skill by hand, delete the folder `.claude/skills/pre-push-check` in your personal folder.

## Troubleshooting

| Problem | Solution |
|---|---|
| `claude` is not recognized, or not found | Install Claude Code, then open a new terminal. The desktop app alone does not add the `claude` command |
| The skill does not appear | Open a new Claude Code session. Then run `claude plugin list` and check that the plugin is `enabled` |
| The skill appears twice | You installed it both ways. Remove one of them |
| The hook does not block Claude | Open this repository itself in Claude Code, trust the folder, and start a new session. On Windows, check that Git for Windows is installed |
| The hook blocks every command, or shows a syntax error | The script probably has Windows line endings. Copy the `*.sh` line of `.gitattributes`, then restore the original script |
| `git push` is shown in red in PowerShell | Some PowerShell windows show normal Git messages in red. If the last line ends with `main -> main`, the push worked |

## Tests

Tested by hand in Claude Code on Windows, with invented data:

| Repository | Runs | Result |
|---|---|---|
| Clean | 4 | READY |
| Four planted problems | 2 | NOT READY, 4 of 4 found |
| Password deleted, but still in an old commit | 1 | NOT READY, commit found |

The first four runs were done before check 7 was added.

What was tested on each system:

| Part | Windows | Linux |
|---|---|---|
| Skill in Claude Code | Yes | Not yet |
| Plugin installation | Yes, from GitHub and from a local folder | Yes, from GitHub |
| Hook | Yes, in Claude Code | Script only, not yet in Claude Code |

## Known limits

- **It can miss a secret.** It searches for keywords, so a secret with an unusual name can pass.
- **The skill is a set of instructions, not a barrier.** Claude can skip a step.
- **The hook looks for the exact text `git push`.** Another way of writing the command can pass. A command that only mentions this text is blocked too.
- **Few tests were done.** Do not rely on this tool alone: read your changes before you push.

## License

[MIT](LICENSE). You can use, change and share this project, if you keep the license text.
