<img src="assets/icon.svg" width="64" height="64" alt="">

# Agent Conductor for T3 Code

One [T3 Code](https://t3.codes) thread acts as the conductor. It assigns tasks with clear acceptance criteria, gives each implementation agent its own Git worktree and asks a separate agent to review each change. Agents can inherit the thread's provider and model or use another combination available in T3 Code. The kit does not require the Claude CLI.

## Your first task

1. In T3 Code, open **the project you want to change** at the branch and commit you want to start from. Agent worktrees start at that commit and do not include uncommitted changes.
2. Attach [CONDUCTOR.md](CONDUCTOR.md) to a thread in that project, or paste its contents into the thread. Give these instructions only to the conductor. If you install them globally, implementation agents may also try to delegate.
3. Give the conductor a goal, a budget and explicit permissions. For example:

   > Follow CONDUCTOR.md and delegate using the T3 Code tools. Fix registration for email addresses that contain a plus sign (`+`). The task is complete when a regression test passes and a separate agent has reviewed the commit. The budget is one implementation task and one review task. You may create local commits. Do not push or merge.

The conductor reports the result, the evidence it verified and any decisions you need to make. If the thread cannot access the delegation tools, the conductor identifies the missing capability.

[Worked example](examples/one-job.md) · [Templates for briefs, reports, reviews, status updates and handovers](templates/)

## Origin and licence

This is an independent adaptation of [Agent Conductor by Yonatan Gross](https://github.com/yonatangross/agent-conductor), based on [commit 211d932](https://github.com/yonatangross/agent-conductor/tree/211d93292c4731cfaca7971451a35e7c2514fba1). It retains the original task briefs, isolated worktrees, independent review and conductor handover. T3 Code delegates tasks and delivers their results. See the [MIT licence](LICENSE).
