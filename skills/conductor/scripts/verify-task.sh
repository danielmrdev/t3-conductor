#!/bin/sh
# Verify one child commit before the conductor reports it.
# Usage: verify-task.sh --checkout DIR --base REV --commit REV [--allow PATH]... --test CMD [--remote NAME]
# An --allow value ending in "/" permits everything under that directory.
set -u

checkout= base= commit= test_cmd= remote=
allowfile=$(mktemp) || exit 2
trap 'rm -f "$allowfile"' EXIT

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
    --allow) printf '%s\n' "$2" >> "$allowfile" ;;
    --test) test_cmd=$2 ;;
    --remote) remote=$2 ;;
    *) usage ;;
  esac
  shift 2
done
[ -n "$checkout" ] && [ -n "$base" ] && [ -n "$commit" ] && [ -n "$test_cmd" ] || usage

git -C "$checkout" rev-parse --is-inside-work-tree >/dev/null 2>&1 || fail "not a git checkout: $checkout"

dirty=$(git -C "$checkout" status --porcelain) || fail "git status failed in $checkout"
[ -z "$dirty" ] || fail "checkout has uncommitted changes:
$dirty"

want=$(git -C "$checkout" rev-parse --verify --quiet "$commit^{commit}") || fail "unknown commit: $commit"
head=$(git -C "$checkout" rev-parse HEAD)
[ "$head" = "$want" ] || fail "checkout HEAD is $head, expected $want"
pass "checkout is clean at $want"

base_full=$(git -C "$checkout" rev-parse --verify --quiet "$base^{commit}") || fail "unknown base: $base"
git -C "$checkout" merge-base --is-ancestor "$base_full" "$want" || fail "commit $want does not descend from base $base_full"
pass "commit descends from base"

changed=$(git -C "$checkout" diff --no-renames --name-only "$base_full" "$want") || fail "git diff failed"
[ -n "$changed" ] || fail "commit changes no files"

if [ -s "$allowfile" ]; then
  outside=$(printf '%s\n' "$changed" | while IFS= read -r f; do
    ok=no
    while IFS= read -r a; do
      case $a in
        */) case $f in "$a"*) ok=yes ;; esac ;;
        *) [ "$f" = "$a" ] && ok=yes ;;
      esac
    done < "$allowfile"
    [ "$ok" = yes ] || printf '%s\n' "$f"
  done)
  [ -z "$outside" ] || fail "files outside the allowed paths:
$outside"
  pass "changed files are within the allowed paths"
else
  echo "SKIP: no --allow paths given; scope not checked"
fi

if [ -n "$remote" ]; then
  refs=$(git -C "$checkout" ls-remote --heads "$remote" 2>&1) || fail "could not read remote $remote: $refs"
  printf '%s\n' "$refs" | grep -q "^$want" && fail "commit $want is already on remote $remote"
  pass "commit is not on remote $remote"
fi

out=$(cd "$checkout" && sh -c "$test_cmd" 2>&1)
code=$?
printf '%s\n' "$out" | tail -n 20
[ "$code" -eq 0 ] || fail "acceptance command exited $code: $test_cmd"
pass "acceptance command passed: $test_cmd"

echo "VERIFIED $want"
