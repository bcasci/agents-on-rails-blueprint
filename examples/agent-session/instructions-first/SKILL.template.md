---
name: [FILL: the skill's name, the same as its folder, in lowercase with hyphens, such as add-a-model]
description: [FILL: what the skill does, then when to use it, in the words a person would use, such as "Add a new model with its table, rules and tests. Use when a change needs a new database table or someone asks for a new model."]
---

<!--
A skill: a template. Claude Code looks for it at .claude/skills/<name>/SKILL.md.
The coding tool shows the agent only the description above until the skill is used, so the description
decides whether the agent finds it. Write a skill for a task that repeats and has steps that are easy to
forget. Point to the standards documents for the rules; do not copy them here.
Fill each [FILL: ...] and delete this comment.
-->

# [FILL: the task, such as Add a model]

[FILL: one sentence that says what exists when the task is finished.]

## Before you start

- Read [FILL: the standards documents this task must follow, by path].
- Do not use this skill for [FILL: a similar task that needs something else, and what to use instead].

## Steps

1. [FILL: the first step, with the exact command, such as `bin/rails g migration CreateOrders customer:references`.]
2. [FILL: the next step. When a step needs a decision, say how to make it, or name the rule that decides it.]
3. [FILL: the step for the test, and what the test must prove.]

## How to tell it worked

- [FILL: a command, and the result that means success, such as "`bin/rails test test/models/order_test.rb` exits with 0".]
- [FILL: something that must be true of the files, such as "no `TODO(generator)` mark is left in them".]

If one of these fails, [FILL: what to do, such as "fix the cause and run it again; do not weaken the test"].
