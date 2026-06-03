# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

A standalone, zero-dependency git hooks toolkit written in Bash. Install any combination of hooks into a target repository to enforce commit hygiene, detect secrets, and guard protected branches.

## Structure

```
hooks/          Git hook scripts (one per hook name)
lib/common.sh   Shared utilities sourced by all hooks
install.sh      One-command installer (symlink or copy)
```

## Installation

```bash
# Symlink hooks into a target repo (default, recommended)
./install.sh /path/to/target-repo

# Or copy them (useful when the toolkit directory may move)
./install.sh --copy /path/to/target-repo
```

## Hooks

| Hook | What it does |
|------|-------------|
| `prepare-commit-msg` | Prepends `(branch-name) :` to empty commit messages; skips `main`/`master` |
| `commit-msg` | Rejects empty or too-short messages; blocks WIP/fixup commits on protected branches |
| `pre-commit` | Blocks files >500KB and staged content matching secret patterns; warns on TODO/FIXME |
| `pre-push` | Blocks direct pushes to `main`/`master`; instructs to use a PR or `--no-verify` |
| `post-merge` | Warns to re-install dependencies when `package.json` or `requirements.txt` changed |

## Configuration (environment variables)

All hooks are configured via environment variables set in the shell or in `.env`-style files sourced before git runs.

| Variable | Default | Used by |
|----------|---------|---------|
| `BRANCHES_TO_SKIP` | `(master main)` | `prepare-commit-msg` |
| `BRANCHES_TO_PROTECT` | `(master main)` | `commit-msg`, `pre-push` |
| `COMMIT_MSG_MIN_LENGTH` | `10` | `commit-msg` |
| `MAX_FILE_SIZE_KB` | `500` | `pre-commit` |
| `PROTECTED_BRANCHES` | `(master main)` | `pre-push` |

## Testing hooks manually

Each hook can be called directly the same way git would call it:

```bash
# prepare-commit-msg / commit-msg — pass a temp file with the message
echo "" > /tmp/msg && bash hooks/prepare-commit-msg /tmp/msg && cat /tmp/msg
echo "ok" > /tmp/msg && bash hooks/commit-msg /tmp/msg          # fail: too short
echo "feat: add new thing" > /tmp/msg && bash hooks/commit-msg /tmp/msg  # pass

# pre-commit — runs against currently staged files in whatever git repo you're in
bash hooks/pre-commit

# pre-push — feed refs via stdin
echo "refs/heads/main abc123 refs/heads/main 000000" | bash hooks/pre-push origin git@github.com:org/repo.git

# post-merge — no arguments, reads ORIG_HEAD vs HEAD
bash hooks/post-merge
```

Syntax-check all scripts:
```bash
bash -n lib/common.sh && for f in hooks/*; do bash -n "$f" && echo "OK: $f"; done
```
