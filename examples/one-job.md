# Example: preserve the plus sign in an email address

The operator's prompt: "Fix registration for addresses with a plus sign. The job is done when the acceptance test passes and a separate agent has reviewed the commit. Do not push or merge."

1. The conductor records the base commit and finds the repository's test command for registration. The operator gave no budget, so the default applies. It calls `orchestrator_capabilities`, then `delegate_task` with `role: "implementation"` and `isolation: "worktree"`, inheriting the thread's model.
2. The child commits locally and reports `DONE`, its checkout path, its branch, its commit SHA and the test output.
3. The conductor runs `verify-task.sh` with `--allow` set to the normaliser and its test file. The script confirms the checkout, the base, the scope and the remote, then runs the test on that commit. It prints `VERIFIED`. The conductor reports the test's exit code as its own evidence, not the child's count.
4. The conductor starts a review task. The reviewer reads `git diff <base> <sha>` and returns `LAND`, with one `non-blocking` finding about a naming choice. The conductor records the finding without requesting a correction.
5. The conductor reports the branch, the commit SHA, the verified checks, the non-blocking finding and the budget used: one implementation, one review. The job needed no decisions from the operator.
