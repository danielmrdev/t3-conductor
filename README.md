![T3 Conductor — One thread. Independent agents. Three interwoven ribbons represent parallel agent tasks.](assets/t3-conductor.png)

# T3 Conductor

One [T3 Code](https://t3.codes) thread acts as the conductor. It assigns tasks with clear acceptance criteria, gives each implementation agent its own Git worktree and asks a separate agent to review each change. Agents can inherit the thread's provider and model or use another combination available in T3 Code. The kit does not require the Claude CLI.

## Install the skill

Install [conductor from skills.sh](https://skills.sh/danielmrdev/t3-conductor/conductor) in the project you want to work on:

```sh
npx skills add danielmrdev/t3-conductor --skill conductor
```

Select the agent you use in T3 Code when prompted. Add `-g` to make the skill available across projects for that agent.

## Your first task

1. In T3 Code, open **the project you want to change** at the branch and commit you want to start from. Agent worktrees start at that commit and do not include uncommitted changes.
2. In the parent thread, type `/conductor` and select the skill if the provider exposes it in the menu. If the provider does not support skills, attach [the skill instructions](skills/conductor/SKILL.md) to that thread instead.
3. Give the conductor a goal, a budget and explicit permissions. For example:

   > Act as conductor and delegate using the T3 Code tools. Fix registration for email addresses that contain a plus sign (`+`). The task is complete when a regression test passes and a separate agent has reviewed the commit. The budget is one implementation task and one review task. You may create local commits. Do not push or merge.

The conductor reports the result, the evidence it verified and any decisions you need to make. If the thread cannot access the delegation tools, the conductor identifies the missing capability.

[Worked example](examples/one-job.md) · [Templates for briefs, reports, reviews, status updates and handovers](skills/conductor/templates/)

## FAQ

### Can I choose a different model for each task?

Yes. Tell the conductor which model to use for a role (such as implementation, testing or review), or name a model for a single task. A task-specific choice takes precedence over the role default. Tasks without a model preference inherit the parent thread's selection. These choices do not change the conductor's own model.

To see your options before committing to a plan, ask:

> List the providers and models available for delegated tasks in this thread. Do not start any tasks yet.

Then use names from that list. For example, replace the placeholders in this brief:

> Use the current model for implementation. Use `<test model>` for test tasks and `<review model>` for reviews. For the migration review only, use `<migration review model>` instead. Ask before substituting a model.

### Can the reviewer use another provider?

Yes, if T3 Code supports delegation to that provider from the current thread. Specify the provider as well as the model. If the selection is unavailable or ambiguous, the conductor asks before starting the affected task. An independent review requires a separate agent, but it does not require a second provider or model.

### How can I limit cost?

Set a task budget in the brief, for example “one implementation and one review; ask before starting another task”. You can reserve a more expensive model for one difficult task. A task limit controls how many agents start; it is not a spending cap.

## Origin and licence

This is an independent adaptation of [Agent Conductor by Yonatan Gross](https://github.com/yonatangross/agent-conductor), based on [commit 211d932](https://github.com/yonatangross/agent-conductor/tree/211d93292c4731cfaca7971451a35e7c2514fba1). It retains the original task briefs, isolated worktrees, independent review and conductor handover. T3 Code delegates tasks and delivers their results. See the [MIT licence](LICENSE).
