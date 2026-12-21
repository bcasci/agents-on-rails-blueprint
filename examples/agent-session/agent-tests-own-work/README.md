# The agent tests its own work

Examples for the concept explained in [chapter 04](../../../docs/04-the-agents-work.md#the-agent-tests-its-own-work).

| File | What it is |
| --- | --- |
| [boswell-REVIEW.md](boswell-REVIEW.md) | Part of Boswell's REVIEW.md: what blocks a merge, what does not, and the proof a finding needs. |
| [boswell-code-writer-test-steps.md](boswell-code-writer-test-steps.md) | The test and review steps from the instructions Boswell's agent follows while it writes code. |
| [repeated_query_check.rb](repeated_query_check.rb) | A starter, a check for repeated database queries: it fails every test in which one query runs once per row of a list. |
| [repeated_query_check_test.rb](repeated_query_check_test.rb) | The test of that check. It repeats a query on purpose and expects the failure. |
| [repeated-query-failure.txt](repeated-query-failure.txt) | The failure an agent sees, copied from a real run. |

## Turning on the check for repeated queries

1. Add `gem "prosopite"` to the `test` group of the `Gemfile` and run `bundle install`.
2. Copy the two Ruby files into `test/support/`, and change the models in the test to two of your own.
3. In `test/test_helper.rb`, load the check and include it in every test:

   ```ruby
   require_relative "support/repeated_query_check"

   module ActiveSupport
     class TestCase
       include RepeatedQueryCheck
     end
   end
   ```

4. Give each list page a test with at least two rows that each have the related records. With one row, no query repeats, so the check has nothing to find.

An older app may fail many tests at first. Prosopite can record those in a file and fail only on new ones; its README explains the `todo_file` setting. The check does not see queries that run in another thread, such as those of the server in a system test.

The [example repo](https://github.com/bcasci/agents-on-rails-example) runs this check in its test suite.

The REVIEW.md template is in [examples/ci-and-pull-request/review-by-second-agent/](../../ci-and-pull-request/review-by-second-agent/REVIEW.template.md). The agent's own review before a push and the review in CI read the same file, so there is one template.
