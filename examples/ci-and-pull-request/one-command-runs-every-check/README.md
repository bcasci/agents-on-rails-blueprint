# One command runs every check

Examples for the section [One command runs every check](../../../docs/07-ci-and-pull-request.md#one-command-runs-every-check) of chapter 07.

| File | What it is |
| --- | --- |
| [ci.rb](ci.rb) | A starter `config/ci.rb`: the list of checks that `bin/ci` runs. Rails 8.1 and later generate a file like it. |
| [ci.yml](ci.yml) | A starter GitHub Actions workflow. It runs `bin/ci` on every push to a pull request and posts one status named `ci` on the latest commit. |
| [boswell-ci-result.yml](boswell-ci-result.yml) | An excerpt from Boswell's workflow: the last job, which waits for every group of checks and then posts the single status. |
