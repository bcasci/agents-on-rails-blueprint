# Weekly cleanup: examples

Examples for the [Weekly cleanup](../../../docs/08-weekly.md) chapter. The files that start with `boswell-` are short excerpts from Boswell, each naming its path in Boswell on its first line.

- [weekly-cleanup.template.yml](weekly-cleanup.template.yml): a starting workflow for GitHub Actions with blanks to fill in. It keeps the order that matters: measure with code, write one issue, then let an agent open a few small pull requests.
- [boswell-health-sweep.yml](boswell-health-sweep.yml): Boswell's weekly workflow. The agent step runs only when the measuring step found something.
- [boswell-sensors.rb](boswell-sensors.rb): the limits Boswell measures against, how it spots a flaky test, and how it hands the week's new code to the agent to read against the standards documents.
- [boswell-health_exceptions.yml](boswell-health_exceptions.yml): the list of findings kept on purpose. Every entry has a reason and an end date, after which the finding counts again.
- [boswell-health-sweep-skill.md](boswell-health-sweep-skill.md): part of the skill the agent follows to turn findings into small changes, including what it must never do to make a test pass.
- [boswell-refusal.rb](boswell-refusal.rb): the plain-code check that refuses a cleanup change touching CI, the agent's settings or the rule files.
- [boswell-retired-claims.txt](boswell-retired-claims.txt): a list of retired sentences. A check fails when one appears in the repo, so an old rule cannot linger in a file the agent reads.
