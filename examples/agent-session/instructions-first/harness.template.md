---
description: Read when you add, change or test a hook, a script in bin/, a custom linter rule or config/harness.yml.
---
<!--
The standards document about the harness itself: a template. Save it as docs/standards/harness.md and
list the description above in the standards index.
Fill the [FILL: ...] and delete this comment.
-->

# The harness

1. The harness is the agent hooks and git hooks, the scripts in `bin/` that run or act on the checks, the custom linter rules and `config/harness.yml`.
2. Test the parts that always give the same answer for the same input: hooks, scripts and custom linter rules. Run the real thing with an input, and check its exit code and message. The tests are in [FILL: the folders, such as `test/hooks/`, `test/bin/` and `test/lib/rubocop/`].
3. For each rule, test one input it refuses and one it allows. Add a case when a real mistake gets through.
4. Do not test Rails, the linter, GitHub, the wording of instructions, or what a model decides.
5. When an agent repeats a mistake, fix the instruction first. If the mistake keeps happening and code can detect it, add a check.
