#!/usr/bin/env bash
# Verify one child commit before the conductor reports it.
# Usage: verify-task.sh --checkout DIR --base REV --commit REV [--allow PATH]... --test CMD [--remote NAME]
# An --allow value ending in "/" permits everything under that directory.
set -u

checkout= base= commit= test_cmd= remote=
allowed=()
tmp=$(mktemp -d) || exit 2
trap 'rm -rf -- "$tmp"' EXIT

usage() {
  echo "usage: $0 --checkout DIR --base REV --commit REV [--allow PATH]... --test CMD [--remote NAME]" >&2
  exit 2
}
fail() {
  echo "FAIL: $*" >&2
  exit 1
}
pass() {
  echo "PASS: $*"
}

while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || usage
  case $1 in
    --checkout) checkout=$2 ;;
    --base) base=$2 ;;
    --commit) commit=$2 ;;
    --allow) allowed+=("$2") ;;
    --test) test_cmd=$2 ;;
    --remote) remote=$2 ;;
    *) usage ;;
  esac
  shift 2
done
[ -n "$checkout" ] && [ -n "$base" ] && [ -n "$commit" ] && [ -n "$test_cmd" ] || usage

checkout=$(cd -- "$checkout" && pwd -P) || fail "cannot open checkout"
root=$(git -C "$checkout" rev-parse --show-toplevel) || fail "not a git checkout: $checkout"
[ "$checkout" = "$root" ] || fail "checkout must be at the repository root: $checkout"

dirty=$(git -C "$checkout" status --porcelain --untracked-files=all) || fail "git status failed in $checkout"
[ -z "$dirty" ] || fail "checkout has uncommitted changes:
$dirty"

want=$(git -C "$checkout" rev-parse --verify --quiet "$commit^{commit}") || fail "unknown commit: $commit"
head=$(git -C "$checkout" rev-parse HEAD)
[ "$head" = "$want" ] || fail "checkout HEAD is $head, expected $want"
pass "checkout is clean at $want"

base_full=$(git -C "$checkout" rev-parse --verify --quiet "$base^{commit}") || fail "unknown base: $base"
git -C "$checkout" merge-base --is-ancestor "$base_full" "$want" || fail "commit $want does not descend from base $base_full"
pass "commit descends from base"

git -C "$checkout" diff --no-relative --no-renames --name-only -z "$base_full" "$want" -- > "$tmp/changed" || fail "git diff failed"
[ -s "$tmp/changed" ] || fail "commit changes no files"

if [ "${#allowed[@]}" -gt 0 ]; then
  while IFS= read -r -d '' f; do
    ok=no
    for a in "${allowed[@]}"; do
      case $a in
        */) case $f in "$a"*) ok=yes ;; esac ;;
        *) [ "$f" = "$a" ] && ok=yes ;;
      esac
    done
    [ "$ok" = yes ] || fail "file outside the allowed paths: $(printf '%q' "$f")"
  done < "$tmp/changed"
  pass "changed files are within the allowed paths"
else
  echo "SKIP: no --allow paths given; scope not checked"
fi

snapshot="$tmp/checkout"
git clone --quiet --no-checkout -- "$checkout" "$snapshot" ||
  fail "could not create acceptance checkout"
git -C "$snapshot" -c core.hooksPath=/dev/null checkout --quiet --detach "$want" ||
  fail "could not check out $want for acceptance"

if [ -n "$remote" ]; then
  url=$(git -C "$checkout" remote get-url "$remote") || fail "unknown remote: $remote"
  # Resolve relative remote URLs from the original checkout and store refs in the clone.
  git -C "$checkout" --git-dir="$snapshot/.git" fetch --quiet --no-tags -- "$url" \
    'refs/heads/*:refs/verify/heads/*' 'refs/tags/*:refs/verify/tags/*' ||
    fail "could not fetch remote $remote"
  refs=$(git -C "$snapshot" for-each-ref --contains="$want" --format='%(refname)' refs/verify/) ||
    fail "could not inspect remote $remote"
  [ -z "$refs" ] || fail "commit $want is already on remote $remote"
  pass "commit is not on remote $remote"
fi

out=$(cd "$snapshot" && sh -c "$test_cmd" 2>&1)
code=$?
printf '%s\n' "$out" | tail -n 20
[ "$code" -eq 0 ] || fail "acceptance command exited $code: $test_cmd"
pass "acceptance command passed: $test_cmd"

echo "VERIFIED $want"
