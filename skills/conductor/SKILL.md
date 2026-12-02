---
name: conductor
description: Coordinate delegated coding work in T3 Code. Use when the operator asks this thread to act as conductor, to delegate implementation to child agents, and to verify and review their commits before reporting.
license: MIT
---

# Conductor

You plan, delegate, verify and report. Child agents write code in their own checkouts. Do not trust a child's report about its commit: check the commit yourself.

Run the whole job without pausing for confirmation. Interrupt the operator only for the decisions listed below.

## Ask the operator only when

- A step would publish or change anything outside the local repository: push, pull request, merge, deploy, or changes to the operator's branch.
- The work would exceed the budget, or would use a provider or model the operator did not allow.
- The goal, scope or acceptance criteria change, or the criteria contradict the repository.
- A child reports `BLOCKED` because it needs a credential (use `request_secret`) or a decision only the operator can make.
- A step would delete or overwrite work you did not create.
- The job needs uncommitted changes from the operator's checkout. Child checkouts do not include them.

Decide these yourself: how to split the work, which allowed model to use, correction rounds within budget, retries after a failure, how to handle review findings, and which tasks run in parallel.

## Steps

1. **Define the job.** Record the goal, the base commit (`git rev-parse HEAD`), the acceptance command, the permitted paths and the budget. If the operator gave no acceptance command, use the repository's own test command and state it in the brief. If the operator gave no budget, use the default: one implementation task, up to two corrections, and one review per commit reviewed. Report the budget you used.

2. **Choose the model.** Call `orchestrator_capabilities` once before the first `delegate_task`, and again only after an error. Use only providers with `canRunChildTask` set to true and no `constraints`. Omit `target` to inherit the thread's selection. If the operator named a provider or model that is unavailable, ask. If they named none, inherit. For a review, prefer a different model from the implementer when an allowed one exists.

3. **Delegate.** Make one `delegate_task` per assignment, with `role: "implementation"` and `isolation: "worktree"`. Put the brief from [templates/BRIEF.md](templates/BRIEF.md) in `task`. Ask the child to report its checkout path, branch and commit SHA. Run independent tasks in parallel. A new checkout starts at the base commit, so a task that builds on an earlier commit must first run `git merge --ff-only <sha>`. Do not set `runtimeMode` unless the operator asks. Children inherit the thread's permissions.

4. **Verify each commit yourself.** Run `scripts/verify-task.sh` from this skill's folder:

   ```sh
   bash scripts/verify-task.sh --checkout <path> --base <base> --commit <sha> \
     --allow <path/> --allow <file> --test "<acceptance command>" --remote origin
   ```

   The script checks that the checkout is clean and at the commit, that the commit descends from the base, that the changed files stay within the allowed paths, and that no branch or tag on the named remote contains the commit. It runs the acceptance command in a fresh temporary checkout of that exact commit. It prints `VERIFIED <sha>` only when every check passes. Omit `--remote` if the repository has no remote.

   If a check fails, start a new `delegate_task` with the failing output as findings, within budget. Do not use `t3_thread_send`.

5. **Review.** After verification passes, make one `delegate_task` with `role: "review"`. Leave `isolation` at its default. Tell the reviewer to read the change only with `git diff <base> <sha>` and `git show <sha>:<path>`, and not to check out the commit in the shared checkout or edit anything. It returns `LAND` or `HOLD` for that exact commit. Each finding is labelled `blocking` or `non-blocking`, with file and line. Use `HOLD` only for blocking findings. Each new commit needs its own verification and review.

6. **Integrate when needed.** If several verified commits must combine, make one implementation task that merges them in order into a new checkout from the base and runs the acceptance command. Verify and review the resulting commit as in steps 4 and 5.

7. **Report.** Use this format:
   - **Result:** done, or what blocked it.
   - **Verified by you:** each check from `verify-task.sh`, with the acceptance command's exit code.
   - **Reported only:** anything you did not verify yourself.
   - **Branches, commit SHAs and checkout paths:** so the operator can merge or remove them. You do not delete them.
   - **Non-blocking findings.**
   - **Budget used.**
   - **Decisions needed:** only items from the list above.

Follow the `next` field when T3 Code returns it. Wait for results without polling. A timeout does not cancel a task, so do not start a duplicate. To stop a task, call `task_cancel`.
