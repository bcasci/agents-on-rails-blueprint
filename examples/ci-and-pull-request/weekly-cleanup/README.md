# Weekly cleanup: examples

Examples for the [Weekly cleanup](../../../docs/08-weekly.md) chapter. The files that start with `boswell-` are short excerpts from Boswell, each naming its path in Boswell on its first line.

- [weekly-cleanup](weekly-cleanup): a starter measuring script, in plain Ruby with no gems. Save it as `bin/weekly-cleanup`. It lists the tests slower than a limit, leaves out the approved exceptions, and keeps the list in one GitHub issue: it opens the issue, updates it, and closes it on a clean run. A marked place takes your own measurement, with a second one, long files, in comments. `test/weekly_cleanup_test.rb`, at the root of this repo, proves it.
- [weekly-cleanup.yml](weekly-cleanup.yml): a starter GitHub Actions workflow that runs the script every week. A person can also start it by hand. The step where an agent turns one finding into a pull request is in the file, commented out, because it needs a credential; the comment above it says how to turn it on.
- [boswell-health-sweep.yml](boswell-health-sweep.yml): Boswell's weekly workflow. The agent step runs only when the measuring step found something.
- [boswell-sensors.rb](boswell-sensors.rb): the limits Boswell measures against, how it spots a flaky test, and how it hands the week's new code to the agent to read against the standards documents.
- [boswell-health_exceptions.yml](boswell-health_exceptions.yml): the list of findings kept on purpose. Every entry has a reason. Boswell also gives each an end date, which the blueprint's starter does not use.
- [boswell-health-sweep-skill.md](boswell-health-sweep-skill.md): part of the skill the agent follows to turn findings into small changes, including what it must never do to make a test pass.
- [boswell-refusal.rb](boswell-refusal.rb): the plain-code check that refuses a cleanup change touching CI, the agent's settings or the rule files.
- [boswell-retired-claims.txt](boswell-retired-claims.txt): a list of retired sentences. A check fails when one appears in the repo, so an old rule cannot linger in a file the agent reads.
