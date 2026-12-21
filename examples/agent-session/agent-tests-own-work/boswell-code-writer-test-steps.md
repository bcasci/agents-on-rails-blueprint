<!-- .claude/skills/boswell-code-writer/SKILL.md (excerpt: the test steps the agent follows) -->

After each change, run the tests of the files you changed (`bin/rails test <file>`, never piped:
its exit code is the pass or fail).

**Find the tests that assert what you changed, before your last commit.** An old test in another
file can assert the text or output you changed. Search the tests for each string, translation key,
selector and output line that your diff changes or removes, old and new, and run every file
the search finds, the `test/system` and `test/integration` hits included:

```bash
git grep -l -F -e '<old text>' -e '<new text>' -- test/
bin/rails test <each file it found>
```

Fix each failure the change causes, and run that file again. Run no full suite: `bin/ci` runs it
once on the final head.

<!-- .claude/skills/boswell-review/SKILL.md (excerpt) -->

Before every push, run `.claude/scripts/review-before-push` in this checkout: the review GitHub runs,
on HEAD. It writes the mark that the push command asks for, naming HEAD; a new commit needs a new run.
The review and a full test run never run at once in one checkout: they share its test databases.
Run one after the other. Fix each Important finding it printed, and commit.
