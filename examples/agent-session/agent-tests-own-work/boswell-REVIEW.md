<!-- REVIEW.md (excerpt) -->
# Review instructions

## What Important means here

Only an Important finding blocks the merge. Report every instance of each rule the diff breaks, with its rule, not one example. A finding is Important when the diff causes one of these:

- a break in production, or a bug the change introduces, such as a broken boundary case or a data-loss migration;
- a data leak across tenants: a breach of any invariant in `AGENTS.md` "Tenant isolation";
- a wrong result, such as one that contradicts a criterion or a requirement of the spec;
- a missing Pundit authorization on a production route;
- a behavior change with no test, or with a test that passes without the change;
- a new test that repeats what an existing test proves: the same outcome of the same behavior, at any tier. Cite both tests;
- a broken rule in `docs/standards/code-style.md`.

Nit is for preference: a point you cannot settle by a written rule. Wording, style, naming and a refactor you merely prefer are Nit at most. A Nit never blocks.

## Do not report

- What `bin/ci` catches: RuboCop offenses, Brakeman warnings, failing tests.
- A "dead code" claim you cannot prove by tracing every call site and render path.

## Verification bar

A behavior claim needs a `file:line` citation in the source, not an inference from a name. Quote the line that could disprove the finding too.
