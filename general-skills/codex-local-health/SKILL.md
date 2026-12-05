---
name: codex-local-health
description: Diagnose and repair local Codex CLI installation, PATH, bubblewrap/bwrap, sandbox, shell startup, stale snap/package conflicts, and codex doctor health issues. Use when Codex shows startup warnings, bubblewrap path errors, sandbox failures, wrong Codex versions, duplicate/stale PATH entries, or the user asks to verify a fresh Codex window.
---

# Codex Local Health

## Quick Start

Run the bundled verifier first:

```bash
~/.codex/skills/codex-local-health/scripts/codex_health.sh
```

If `~/.local/bin/codex-health` exists, it should provide the same checks and may be used as the user's installed shortcut.

## Workflow

1. Verify the active paths:
   - `command -v codex`
   - `command -v bwrap`
   - `which -a codex bwrap`
   - Expected user-local paths are `~/.local/bin/codex` and `~/.local/bin/bwrap`.

2. Verify runtime health:
   - `codex --version`
   - `bwrap --version`
   - `codex doctor --summary --ascii`
   - `codex sandbox /bin/echo sandbox-ok`

3. Verify fresh-window behavior with a clean login shell:

```bash
env -i HOME="$HOME" USER="$USER" LOGNAME="$USER" SHELL=/bin/bash PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin bash -lci '~/.codex/skills/codex-local-health/scripts/codex_health.sh' 2>&1
```

4. If the active Codex path is wrong, inspect shell startup files before editing:
   - `~/.profile`
   - `~/.bashrc`
   - `~/.bash_profile` if present
   - Codex shell snapshots under `~/.codex/shell_snapshots`

5. If stale package managers appear in `which -a codex`, identify but do not remove them silently:
   - Snap: `snap list codex`
   - npm/bun/package managers only if `codex doctor --json` or PATH evidence points there.
   - Use package removal only after it is clearly the stale/conflicting install and the user has approved any privilege-requiring action.

## Repair Patterns

- Prefer the standalone Codex install under `~/.codex/packages/standalone/current`.
- Keep `~/.local/bin` first in interactive and login shells.
- Make PATH edits idempotent with `case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) ... ;; esac`.
- Link `~/.local/bin/bwrap` to `~/.codex/packages/standalone/current/codex-resources/bwrap` when the standalone resource exists.
- Link `~/.local/bin/codex` to `~/.codex/packages/standalone/current/bin/codex` when the standalone binary exists.
- After changes, rerun both normal and clean-login health checks.

## Interpreting Failures

- A `codex doctor` network or websocket failure inside a restricted tool sandbox may not reflect the user's real terminal. Re-run from an unrestricted/local terminal context before changing network settings.
- A `bwrap` netlink or operation-not-permitted failure inside an execution sandbox may be caused by the outer sandbox. Confirm with `codex sandbox /bin/echo sandbox-ok` from the user's normal Codex environment.
- Duplicate `~/.local/bin` entries in an already-running nested Codex session are noisy but less important than a clean login shell resolving the correct first path.
- Treat `codex doctor --summary --ascii` with `0 warn | 0 fail` and `sandbox-ok` from a clean login shell as the strongest evidence that a fresh window is healthy.
