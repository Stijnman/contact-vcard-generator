#!/usr/bin/env bash
# Refuse to report a successful secret scan when the event does not supply an
# existing, non-empty commit range ending at the checked-out revision.
set -euo pipefail

fail() { printf '%s\n' "$1" >&2; exit 1; }
base=${1:-}
head=${2:-}
[[ $base =~ ^[0-9a-f]{40}$ && $head =~ ^[0-9a-f]{40}$ ]] ||
  fail "Secret scan requires complete commit SHAs"
[[ $base != "$head" ]] || fail "Secret scan commit range is empty"
git cat-file -e "$base^{commit}" 2>/dev/null ||
  fail "Secret scan base commit is unavailable"
git cat-file -e "$head^{commit}" 2>/dev/null ||
  fail "Secret scan head commit is unavailable"
[[ $(git rev-parse HEAD) == "$head" ]] ||
  fail "Secret scan head does not match the checkout"
git merge-base "$base" "$head" >/dev/null ||
  fail "Secret scan commits have no shared history"
[[ $(git rev-list --count "$base..$head") -gt 0 ]] ||
  fail "Secret scan commit range has no new commits"
