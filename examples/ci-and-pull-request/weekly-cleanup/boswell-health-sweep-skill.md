<!-- .claude/skills/boswell-health-sweep/SKILL.md (Boswell), cut to the plan and four of the item kinds. -->

The sweep's code measured and found leads. Each lead is a question, not a
verdict: decide by reading the code and the tests.

## Plan (read only)

Pick at most 5 items, each one small PR that a person reviews in a few minutes. Group findings that one change
fixes. Leave out a lead you cannot judge from the repository.

## Make one item

- **flaky:** fix the cause that differs between runs (the clock, the order, a wait on the page). Never skip,
  retry or delete the test to go green; when no fix holds, keep it as an exception.
- **ratio, browser_share, slow_file:** remove a test only when another test proves the same outcome; name that
  test in the done line. Coverage never drops: no line a test covered goes uncovered.
- **duplication, unused_code, design_smells:** change the code only when every call site and render path is
  read (Debride cannot see dynamic calls). Behavior stays the same; the tests stay green.
- **Keep it (exception):** when the finding is right but the code should stay, add an entry to
  `config/health_exceptions.yml`: `sensor`, `subject`, `reason` (one line), `issue`, `until`.

Never change `.github/`, `.claude/`, an owner file, or `config/test_ratio.yml` other than to lower it.
