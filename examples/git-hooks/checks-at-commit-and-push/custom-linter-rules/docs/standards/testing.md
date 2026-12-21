---
description: Read when you write, plan or review a test.
---

# Testing

Your testing standard says more than this. These are the rules that the linter rule here needs it to have.

## Rules

1. A test never calls `sleep`. A sleep makes the suite slow, and the test still fails on a slow day. Wait for the result itself, such as `assert_text "Saved", wait: 5`, or move the clock with `travel`. The custom linter rule `Custom/NoSleepOrSkipInTest` refuses it.
2. A test is never skipped. A skipped test proves nothing, and nobody turns it back on. Fix the test or the code it tests; if the behavior is gone, delete the test. The same linter rule refuses `skip`.
