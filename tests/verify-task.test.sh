#!/bin/sh
set -eu

here=$(cd "$(dirname "$0")" && pwd)
script="$here/../skills/conductor/scripts/verify-task.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.org
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.org

repo="$tmp/repo"
git init -q -b main "$repo"
cd "$repo"
mkdir src tests
echo base > src/normalize.txt
git add -A
git commit -qm base
base=$(git rev-parse HEAD)

git checkout -q -b child
echo change >> src/normalize.txt
echo test > tests/normalize.test.txt
git add -A
git commit -qm change
commit=$(git rev-parse HEAD)

git checkout -q -b sibling "$base"
echo other > other.txt
git add -A
git commit -qm sibling
sibling=$(git rev-parse HEAD)

wt="$tmp/wt"
git worktree add -q --detach "$wt" "$commit"

expect() {
  want=$1
  label=$2
  shift 2
  set +e
  sh "$script" "$@" > "$tmp/out" 2>&1
  got=$?
  set -e
  if [ "$got" -ne "$want" ]; then
    echo "FAIL: $label (exit $got, expected $want)"
    cat "$tmp/out"
    exit 1
  fi
  echo "ok: $label"
}

accept="grep -q change src/normalize.txt"

expect 0 "valid commit passes" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept"

expect 0 "exact file paths pass" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/normalize.txt --allow tests/normalize.test.txt --test "$accept"

expect 1 "failing acceptance command fails" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "false"

expect 1 "file outside allowed paths fails" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --test "$accept"

expect 1 "commit not descending from base fails" \
  --checkout "$wt" --base "$sibling" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept"

expect 1 "checkout not at the reported commit fails" \
  --checkout "$wt" --base "$base" --commit "$base" \
  --allow src/ --test "$accept"

echo "dirty" >> "$wt/src/normalize.txt"
expect 1 "uncommitted changes fail" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept"
git -C "$wt" checkout -q -- src/normalize.txt

expect 0 "no --allow skips scope check" \
  --checkout "$wt" --base "$base" --commit "$commit" --test "$accept"

git init -q --bare "$tmp/remote.git"
git remote add origin "$tmp/remote.git"

expect 0 "unpublished commit passes remote check" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept" --remote origin

git push -q origin "$commit:refs/heads/child"

expect 1 "commit pushed to remote fails" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept" --remote origin

echo "all verify-task tests passed"
