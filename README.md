# Agents on Rails: a blueprint

This repo describes one way to set up a Rails application so that AI coding agents can do most of the development work safely. It describes the overall design. It is not a tool to install.

It comes from Boswell, a product I run by myself, with AI agents. This repo covers the engineering. [How I run the rest](https://www.brandoncasci.com/about.html).

The main idea is simple. At many moments during a change, automated checks run: when the agent's session starts, before it uses a tool such as a file edit, when it tries to finish, when it commits, when it pushes, on every push to a pull request, and once a week. These checks guide the agent, stop it when something is wrong, and decide when the work is finished. The agent does not decide on its own that it is done.

I wrote about the background and the reasons in a blog post: [How I configure a Rails app to be managed by AI](https://www.brandoncasci.com/2026/12/16/how-i-configure-a-rails-app-to-be-managed-by-ai.html).

## Where this comes from

The blueprint is extracted from my work on [Boswell](https://www.boswell.io), case management software for food pantries and shelters. AI agents build and maintain it. Boswell is the example throughout. The tools it uses are examples, not requirements.

This is not a complete solution, and it will not fit every repo as written. Each team will need to do the last part of the work in its own repo. Contributions are welcome: event mappings for other coding tools, fixes, and examples from other repos. See [CONTRIBUTING.md](CONTRIBUTING.md). I am open to working with others to formalize it further.

## The design at a glance

![The grid: four places where checks run, the eight steps of one change, and a weekly job](docs/grid.svg)

The diagram is a grid. Each column is a place where checks can run: the agent session (the agent's own work), agent hooks, git hooks, and CI and the pull request. Each row is a step in the life of one change: 1 session starts, 2 write the acceptance checklist, 3 build, 4 check, 5 commit, 6 push and open a pull request, 7 wait for the checks, and 8 merge. A weekly job sits at the bottom, outside any one change. Each box says what happens at that place and step, gives an example tool in grey, and has a dashed box where you can add your own check. [The grid chapter](docs/02-the-grid.md) explains each part.

The "Tries to finish" box, in the agent hooks column at step 7, is the center of the design. Each time the agent tries to end its work, at any step from 2 to 7, a hook checks for uncommitted work, an unticked line on the acceptance checklist, a missing or unpushed pull request, and a failed status. CI posts two statuses on the pull request: one for the automated checks and one for the review by a second agent. If anything is unfinished, the hook sends the agent back to work.

[grid.yml](grid.yml) holds the same grid as data, so that an agent can read it.

## A few terms

The full list is in [docs/terms.md](docs/terms.md). These five come up on every page.

- An **agent** is an AI model working inside a coding tool, such as Claude Code, that reads, edits and runs code in a repo.
- A **hook** is a small script that a tool runs automatically at a set moment. Agent hooks run inside the coding tool. Git hooks run when git commits or pushes.
- A **check** is any automated test of the work, such as a hook, a linter, a test suite or a review. A check that fails stops the work, unless the repo marks it as advice only.
- The **acceptance checklist** is the list of results a change must deliver, one per line. The agent writes it before editing any code, and ticks each line with proof when the result is delivered.
- **CI** (continuous integration) is the service that runs the checks on every push to a pull request, for example GitHub Actions. It posts a pass or fail **status** on the pull request. The blueprint uses two statuses: one for the automated checks and one for the review by a second agent.

## How to read this repo

If you are a person, read the chapters in order. Each one is short.

1. [Principles](docs/01-principles.md): the five ideas behind the design, and the mistakes that led to them.
2. [The grid](docs/02-the-grid.md): how to read the diagram, the plain name of each moment, and the concepts placed on it.
3. [Instructions the agent reads first](docs/03-instructions.md): the short instruction file every agent reads when its session starts, and the standards documents it points to.
4. [The agent's work and the acceptance checklist](docs/04-the-agents-work.md): the acceptance checklist the agent writes before any edit, a separate agent for each task of a large change, and how the agent tests its own work before pushing.
5. [Agent hooks](docs/05-agent-hooks.md): the hooks that refuse unsafe commands, require generators for chosen new files, and keep the agent working until the pull request is finished.
6. [Git hooks](docs/06-git-hooks.md): the checks that run when the agent commits and pushes, and numbers that only improve.
7. [CI and the pull request](docs/07-ci-and-pull-request.md): one command for every check, the review by a second agent, and the rules for merging.
8. [The weekly cleanup](docs/08-weekly.md): the scheduled job that finds slow decay across the repo, and how the rules stay current.
9. [One change from start to merge](docs/09-one-change.md): one real change from Boswell followed through every column, with each refusal the agent met and what it did next.
10. [Getting started](docs/10-getting-started.md): which parts to build first, what the owner does, and how to tell the design is working.

Chapters 03 to 08 describe the concepts. A concept is one idea of the blueprint, placed in a box of the grid, such as "the agent cannot stop until done". Each concept has the same sections: when it acts, the mistake it prevents, how Boswell does it, and these three, so you can see what to keep and what to change:

- **Keep as is**: the idea, which is the same in every repo.
- **Set for your repo**: the values you choose.
- **Add your own**: where your own checks and tools fit at the same moment.

If you are an AI agent, start with [AGENTS.md](AGENTS.md). It sends you to one of two guides: [applying the blueprint to a Rails repo](docs/agents/apply-the-blueprint.md), or [maintaining this repo](docs/agents/maintain-this-repo.md).

## What is in the repo

| Path | What it holds |
| --- | --- |
| [README.md](README.md) | This page, for people |
| [AGENTS.md](AGENTS.md) | For AI agents: which of the two guides below to read |
| [docs/agents/apply-the-blueprint.md](docs/agents/apply-the-blueprint.md) | For AI agents: how to apply the blueprint to a Rails repo |
| [docs/agents/maintain-this-repo.md](docs/agents/maintain-this-repo.md) | For AI agents: how to change this repo itself |
| [grid.yml](grid.yml) | The grid as data, one entry per box, with stable IDs |
| [docs/](docs/) | The chapters, the terms list, the diagram and the two agent guides |
| [examples/](examples/) | Excerpts, templates, configuration snippets, and rules with example inputs, grouped by column |
| [CHANGELOG.md](CHANGELOG.md) | What each version holds |
| [VERSION](VERSION) | The current version. When it changes on `main`, a workflow creates the tag and the release |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to help |
| [bin/check-blueprint](bin/check-blueprint) | The repo's self-check, which keeps the documents consistent; CI runs it on every pull request |

## Versions and the example

The blueprint is versioned with git tags. [CHANGELOG.md](CHANGELOG.md) lists what each version holds.

[agents-on-rails-example](https://github.com/bcasci/agents-on-rails-example) is an example. It shows what a new Rails repo can look like once this blueprint has been applied to it. It is released after the blueprint, with the same version number. Your own repo will look different, with the standards and tools you choose.

## License

MIT. See [LICENSE](LICENSE). The short excerpts from Boswell are shared under the same license, with private details removed.
