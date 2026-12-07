#!/usr/bin/env bash
# Re-export the local-only patch set from a checkout of the fork.
#
# Usage:
#   scripts/sync-patches.sh <path-to-fork-checkout> [base-ref]
#
# The base defaults to the merge base of origin/main and the local-only
# branch. After it runs, update BASE_REF in
# .github/workflows/build.yml if the printed base differs.
set -euo pipefail

source_repo=${1:?usage: scripts/sync-patches.sh <path-to-fork-checkout> [base-ref]}
branch=${FORK_BRANCH:-local-only-no-account}
base_ref=${2:-$(git -C "$source_repo" merge-base origin/main "$branch")}

repo_root=$(cd "$(dirname "$0")/.." && pwd)
rm -f "$repo_root"/patches/*.patch
git -C "$source_repo" format-patch --no-signature -o "$repo_root/patches" "$base_ref..$branch"

echo
echo "Wrote patches to $repo_root/patches"
echo "BASE_REF for .github/workflows/build.yml: $base_ref"
