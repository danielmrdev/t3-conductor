![T3 Conductor — One thread. Independent agents. Three interwoven ribbons represent parallel agent tasks.](assets/t3-conductor.png)

# T3 Conductor

A [T3 Code](https://t3.codes) thread acts as the conductor. It splits a goal into isolated tasks, delegates each one to a child agent in its own Git worktree, verifies every commit itself, and has a separate agent review it before reporting.

## Install

Install [conductor from skills.sh](https://skills.sh/danielmrdev/t3-conductor/conductor) in the project you want to change:

```sh
npx skills add danielmrdev/t3-conductor --skill conductor
```

Select the agent you use in T3 Code when prompted. Add `-g` to make the skill available across projects.

## Use

Open the project at the branch and commit you want to start from. Agent worktrees start at that commit and do not include uncommitted changes. Then, in the thread, type `/conductor` and give it a goal and any limits:

> Act as conductor. Fix registration for email addresses that contain a plus sign (`+`). The job is done when the acceptance test passes and a separate agent has reviewed the commit. Do not push or merge.

Without a budget, the conductor uses one implementation task, up to two corrections and one review per commit. It reports the budget it used. It interrupts you only for decisions that are yours: publishing, exceeding the budget, using a model you did not allow, changing the goal, or deleting work it did not create. The full rules are in [SKILL.md](skills/conductor/SKILL.md).

[Worked example](examples/one-job.md) · [Brief and report templates](skills/conductor/templates/)

## What the conductor checks itself

Child reports are claims. Before it reports a commit as done, the conductor runs [`verify-task.sh`](skills/conductor/scripts/verify-task.sh), which checks:

- the checkout is clean and at the reported commit
- the commit descends from the base
- the changed files stay within the permitted paths
- no branch or tag on the named remote contains the commit
- the acceptance command passes in a fresh temporary checkout of that exact commit

The verifier requires Bash. It removes the temporary checkout and any build or test artifacts written there when it exits.

## Limits

- **Children inherit the thread's permissions.** The "do not push" rule is in the brief. The script checks whether the named remote still exposes the commit through a branch or tag when verification runs. Set `runtimeMode` yourself if you need prevention, at the cost of approval prompts.
- **The acceptance command runs on your machine** and executes code the agent wrote. Review the task before running it on code you do not trust.
- **Only providers that T3 Code reports as able to run child tasks** can be used. Check your provider settings if delegation is unavailable.

## Development

```sh
sh tests/docs.test.sh
sh tests/verify-task.test.sh
```

CI runs both on every push.

## Origin and licence

This is an independent adaptation of [Agent Conductor by Yonatan Gross](https://github.com/yonatangross/agent-conductor), based on [commit 211d932](https://github.com/yonatangross/agent-conductor/tree/211d93292c4731cfaca7971451a35e7c2514fba1). It keeps the original idea of task briefs, isolated worktrees, independent review and handover. T3 Code delegates the tasks and delivers their results. See the [MIT licence](LICENSE).
