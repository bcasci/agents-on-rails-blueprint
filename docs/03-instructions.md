# 03 · Instructions the agent reads first

This chapter covers the first box of the agent session column: what the agent reads when its session starts. Before it writes any code, the agent reads a short instruction file at the root of the repo. That file names the stack, the commands and the rules, and points to one standards document per topic. Every later check in the grid enforces something these documents say first.

## Instructions the agent reads first
<!-- concept: instructions-first -->

**When it acts:** Session starts. The coding tool loads the root instruction file by itself when the session starts; no hook is needed. The agent opens the standards documents it needs when the task comes up.

The repo has one root instruction file, AGENTS.md, that every agent reads before it starts work. It is short. It says what the app is, which stack it uses, which commands run the app, the tests and the checks, and the few rules that apply to every change. For anything longer, it points to a standards document: a short document about one topic, such as testing or controllers, that says how this repo does it. The agent opens the standards documents its change touches before it designs anything.

### The mistake it prevents

An agent that starts with no instructions writes code the way most code it has seen is written, not the way this repo is written. It picks its own test style, puts logic in its own choice of layer, runs the tests with a command the repo does not use, and reads the output wrong. Each choice is reasonable on its own, and each is a finding in review.

The opposite mistake is just as common: one long instruction file that tries to say everything. The agent reads it once at the start, and by the middle of a task the line that mattered is far behind it. Boswell's root file grew this way before it was split. Rules that lived only in that file kept being missed, which is why they moved into standards documents that the agent opens for the topic at hand, and, where a pattern in the code can show the mistake, into checks (principle 1 in [01 · Principles](01-principles.md)).

### Keep as is

- **One root instruction file, read at the start of every session.** It names the stack, the commands and the rules that apply to every change. Keep it short enough to read in a minute.
- **The commands are exact.** Write the command the agent should run for each job: start the app, run the tests, run every check, fix style, set up the database. Say how to read the result, for example "pass or fail is the exit code".
- **One standards document per topic.** Each one is short, and says how this repo does one thing: tests, models, controllers, views, background jobs, permissions. The root file points to an index of them, and the index says when to read each one.
- **A rule that something points to has an ID.** Put a short anchor on the line above the rule, such as `<a name="scopes"></a>`. A generator, a linter rule or a hook can then cite that one rule as `docs/standards/models.md#scopes`, and the citation keeps working when the rule's heading is reworded. The [generator library](../examples/agent-session/generator-library/) stops with an error when a rule it cites does not exist.
- **The agent reads before it designs.** The root file tells the agent to read the index and open each standards document its change touches, before it writes code.
- **A rule the agent keeps missing becomes a check.** The instructions explain the reason; a hook, a linter rule or the review enforces it. Once a check exists, the instruction can shrink to one line that names the check.
- **The instruction files are rule files.** Only the owner merges a change to them (see [merge rules](07-ci-and-pull-request.md#merge-rules)), so an agent cannot rewrite the rules it is judged by.

### Set for your repo

- **Your stack.** One or two sentences: the Rails version, the database, the front end, the main gems the agent will meet. Name anything unusual, because the agent will otherwise assume the common choice.
- **Your commands.** The exact command for each job, with a comment on each. Include what not to do when the obvious command is wrong in your repo, such as "never pipe the test output; read the exit code".
- **Your rules.** Only the rules that apply to every change, written as one sentence each. Examples: "create a migration with the generator, never type a version", "build it the Rails way; a design that needs a workaround of the framework is wrong". A rule for one topic goes in that topic's standards document instead.
- **Your standards documents.** Start with the topics where review finds the most problems, usually testing and the placement of logic. Give each document a one-line description of when to read it, and list those lines in the index.

### Add your own

- **AGENTS.md files in sub-folders.** A short file in a folder, such as `app/models/AGENTS.md`, lists what to check when the change touches that folder, and points to the standards document for it. Claude Code loads a CLAUDE.md in a sub-folder once it reads or edits another file there, so Boswell links each sub-folder's CLAUDE.md to its AGENTS.md, as at the root. Boswell's instructions for writing code also tell the agent to read the AGENTS.md of each folder it changes, which works in any coding tool. Keep each one to a checklist; the explanation stays in the standards document. Start from [area-AGENTS.template.md](../examples/agent-session/instructions-first/area-AGENTS.template.md).
- **Skills.** A skill is a saved set of instructions for a task the agent repeats, such as "change the text the app shows in every language" or "write a commit message". The coding tool loads it when the task comes up, so its steps do not need to sit in the root file. Until then the agent sees only the skill's description, so the description must say when to use it. Claude Code looks for a repo's skills in `.claude/skills/<name>/SKILL.md`; for other coding tools this is to be explored. Start from [SKILL.template.md](../examples/agent-session/instructions-first/SKILL.template.md), which has the skill's name, when to use it, its steps and how to tell it worked.

### In Boswell

```markdown
<!-- AGENTS.md (excerpt; CLAUDE.md is a link to this file) -->
Stack: Rails 8, multi-database SQLite with one database per tenant, passwordless magic-link login,
Pundit, Solid Queue, Turbo and Stimulus, Basecoat with the Soft Linen theme.

bin/ci                  # every CI step (config/ci.rb)
bin/rails test          # tests: run them directly, never piped (| head, | tail); pass or fail is the exit code
bin/rubocop -A          # style auto-fix

## Every change

- Before you design or write code, always read `docs/standards/INDEX.md` and open each standard
  the change touches.
- Build it the Rails way: the default behavior and conventions of Rails 8 and Hotwire. A design
  that needs a workaround of the framework is wrong, so change the design.
- Create a migration with `bin/rails g migration <Name>`. Never type a version.
```

Notice that the commands say how to read their result, not only how to run them: an agent that pipes test output through `tail` can lose the exit code and report a failure as a pass. Boswell makes CLAUDE.md a link to AGENTS.md, so every coding tool reads the same file. Newer versions of Claude Code can read AGENTS.md without the link, but by default only when there is no CLAUDE.md in the folder it was started in or above it. Boswell generates the standards index from a one-line description at the top of each standards document, so the index never falls out of date. A new repo can write the index by hand until it has a script for that.

The folder [examples/agent-session/instructions-first/](../examples/agent-session/instructions-first/) has templates for the root AGENTS.md, a sub-folder's AGENTS.md, a standards document and a skill, a short standards document about [the harness itself](../examples/agent-session/instructions-first/harness.template.md), and excerpts of Boswell's standards index and of one sub-folder AGENTS.md.

## What follows

The next chapter, [04 · The agent's work and the acceptance checklist](04-the-agents-work.md), covers what the agent does after it has read the instructions: it writes the acceptance checklist, builds, and tests its own work.
