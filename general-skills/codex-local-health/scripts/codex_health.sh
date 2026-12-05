#!/usr/bin/env bash
set -u

failures=0
warnings=0

note() {
    printf '%s\n' "$*"
}

fail() {
    failures=$((failures + 1))
    printf 'FAIL: %s\n' "$*" >&2
}

warn() {
    warnings=$((warnings + 1))
    printf 'WARN: %s\n' "$*" >&2
}

run_check() {
    label=$1
    shift

    note
    note "== $label =="
    "$@"
    status=$?
    if [ "$status" -ne 0 ]; then
        fail "$label exited with status $status"
    fi
}

expected_codex="$HOME/.local/bin/codex"
expected_bwrap="$HOME/.local/bin/bwrap"

codex_path="$(command -v codex 2>/dev/null || true)"
bwrap_path="$(command -v bwrap 2>/dev/null || true)"

note "Codex health check"
note "HOME=$HOME"
note "codex=$codex_path"
note "bwrap=$bwrap_path"

if [ "$codex_path" != "$expected_codex" ]; then
    fail "expected codex first on PATH at $expected_codex"
fi

if [ "$bwrap_path" != "$expected_bwrap" ]; then
    fail "expected bwrap first on PATH at $expected_bwrap"
fi

if [ ! -x "$expected_codex" ]; then
    fail "$expected_codex is not executable"
fi

if [ ! -x "$expected_bwrap" ]; then
    fail "$expected_bwrap is not executable"
fi

note
note "All codex entries on PATH:"
which -a codex 2>/dev/null || fail "could not enumerate codex on PATH"

note
note "All bwrap entries on PATH:"
which -a bwrap 2>/dev/null || fail "could not enumerate bwrap on PATH"

if command -v snap >/dev/null 2>&1; then
    if command -v timeout >/dev/null 2>&1; then
        snap_output="$(timeout 10s snap list codex 2>/dev/null)"
        snap_status=$?
    else
        snap_output="$(snap list codex 2>/dev/null)"
        snap_status=$?
    fi
    if [ "$snap_status" -eq 0 ] && [ -n "$snap_output" ]; then
        snap_version="$(printf '%s\n' "$snap_output" | awk 'NR == 2 {print $2}')"
        warn "snap codex is still installed at version ${snap_version:-unknown}; remove it with: sudo snap remove codex"
    fi
fi

run_check "codex version" codex --version
run_check "bwrap version" bwrap --version
run_check "codex doctor" codex doctor --summary --ascii
run_check "codex sandbox" codex sandbox /bin/echo sandbox-ok

note
if [ "$failures" -eq 0 ]; then
    note "OK: Codex path and sandbox checks passed with $warnings warning(s)."
else
    fail "$failures failure(s), $warnings warning(s)"
fi

exit "$failures"
