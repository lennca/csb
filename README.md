# csb: Claude Sandbox

`csb` starts [Claude Code](https://code.claude.com) inside a [Docker Sandbox](https://docs.docker.com/ai/sandboxes/) for the current directory. One command, secrets handled by Docker's host proxy, safe defaults for Claude.

## Install

Read [`install.sh`](install.sh) first, then:

```bash
curl -fsSL https://raw.githubusercontent.com/lennca/csb/main/install.sh | bash
```

This puts `csb` in `~/.local/bin/` and default Claude settings in `~/.config/csb/settings.json`, and sets a GitHub secret with `sbx secret set github --command 'gh auth token'`. Re-running the command updates everything.

Prerequisites: [`sbx`](https://docs.docker.com/ai/sandboxes/install/) and [`gh`](https://cli.github.com/), both logged in (`sbx login`, `gh auth login`). On apt-based systems the installer offers to install them (it asks before using `sudo`). On other distros it stops and points to the docs. It never runs `sbx login`, sets up KVM, or logs you in; it prints those as next steps.

## Use

```bash
cd ~/code/myrepo
csb                          # sandbox for the current directory
csb ~/code/other             # sandbox for another directory
csb -- --model sonnet        # everything after -- goes to Claude
```

- **One sandbox per directory.** Running `csb` again in the same directory re-attaches, so several terminal tabs can share one sandbox.
- **Several features at once:** ask Claude to work in git worktrees. They are created inside the sandbox under `.claude/worktrees/`, one per feature. `csb` adds that folder to `.git/info/exclude` so it stays out of `git status`.
- **Claude login:** on first run type `/login` once. The token stays on the host. For a fully automatic API-key setup instead, see `sbx secret set anthropic --command '...'` in the [credentials docs](https://docs.docker.com/ai/sandboxes/configuration/credentials/).

## Safety defaults

`settings.json` denies `sudo`, `rm -rf`, and reading `.env` files and `~/.ssh`, and a hook blocks `git push` to `main`/`master` and `curl | sh`. The hook only inspects the command text, so it is a guardrail, not a wall.

**Real protection for `main` has to be on GitHub:** enable a branch ruleset or protection on `main` with "include administrators" turned on. Without it your own token can bypass protection as repo owner.

## Not in v1

Network allowlist, a `csb rm` cleanup command, and an update notice. Running `csb` from a worktree created on the host is unsupported (the worktree's `.git` points outside the mount).
