#!/usr/bin/env bash
set -euo pipefail
validator=$(cd "$(dirname "$0")/.." && pwd)/scripts/validate_scan_range.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
git init -q
git config user.name "Synthetic CI Fixture"
git config user.email "fixture@example.invalid"
git commit -qm "Initial" --allow-empty
initial=$(git rev-parse HEAD)
git commit -qm "Base" --allow-empty
base=$(git rev-parse HEAD)
git commit -qm "Push" --allow-empty
head=$(git rev-parse HEAD)

reject() {
  if bash "$validator" "$1" "$2" >/dev/null 2>&1; then
    printf '%s\n' "Unexpected scan range acceptance" >&2
    exit 1
  fi
}
bash "$validator" "$base" "$head"
reject "$head" "$head"
reject "$head" "$base"
reject "$initial" "$base"
reject "" "$head"
reject "$(printf '%040d' 0)" "$head"
reject "$(printf '%040d' 1)" "$head"
# A range whose base is a descendant of the checked-out head has no new commits.
git checkout -q --detach "$base"
reject "$head" "$base"
# Diverged PR histories are valid when the base and head share an ancestor.
git checkout -q --detach "$initial"
git commit -qm "PR branch" --allow-empty
pr_head=$(git rev-parse HEAD)
bash "$validator" "$base" "$pr_head"
printf '%s\n' "Secret scan range: 9 synthetic checks passed"
