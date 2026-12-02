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
  bash "$script" "$@" > "$tmp/out" 2>&1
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

printf '/fixture\n' >> "$(git rev-parse --git-path info/exclude)"
touch "$wt/fixture"
expect 0 "acceptance checkout excludes ignored files from the child checkout" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --test "$accept && test ! -e fixture"

git init -q --bare "$tmp/remote.git"
git remote add origin "$tmp/remote.git"

expect 0 "unpublished commit passes remote check" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept" --remote origin

git push -q origin "$commit:refs/heads/child"

expect 1 "commit pushed to remote fails" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept" --remote origin

git -C "$wt" commit -q --allow-empty -m descendant
git -C "$wt" push -q origin HEAD:refs/heads/child
git -C "$wt" checkout -q --detach "$commit"
expect 1 "ancestor of a remote branch tip fails" \
  --checkout "$wt" --base "$base" --commit "$commit" \
  --allow src/ --allow tests/ --test "$accept" --remote origin

git -C "$wt" push -q origin HEAD:refs/tags/published :refs/heads/child
expect 1 "commit published only as a tag fails" \
  --checkout "$wt" --base "$base" --commit "$commit" --test "$accept" --remote origin

newline_path=$(printf 'src/first\nsecond.txt')
touch "$wt/src/é.txt" "$wt/$newline_path"
git -C "$wt" add src/
git -C "$wt" commit -qm "add paths Git would quote"
expect 0 "directory allowance accepts quoted paths" \
  --checkout "$wt" --base "$commit" --commit HEAD --allow src/ --test "$accept"
expect 0 "exact allowance accepts quoted paths" \
  --checkout "$wt" --base "$commit" --commit HEAD \
  --allow src/é.txt --allow "$newline_path" --test "$accept"
expect 1 "a newline in one allowance does not create two allowances" \
  --checkout "$wt" --base "$commit" --commit HEAD \
  --allow "$(printf 'src/é.txt\nsrc/')" --test "$accept"

echo "all verify-task tests passed"
