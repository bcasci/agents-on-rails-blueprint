# Review by a second agent

Examples for the section [Review by a second agent](../../../docs/07-ci-and-pull-request.md#review-by-a-second-agent) of chapter 07.

| File | What it is |
| --- | --- |
| [review.yml](review.yml) | A starter GitHub Actions workflow. It counts the acceptance checklist and posts one status named `review`. The step that runs a reviewing agent is in the file, commented out, because it needs a credential; the comment above it says how to turn it on. It takes its rules from the base branch. |
| [pull_request_template.md](pull_request_template.md) | A starter pull request template. It holds the acceptance checklist, between the two markers the script looks for. |
| [count-checklist](count-checklist) | A starter script, with no AI model, that confirms every line of the acceptance checklist in a pull request description is ticked. |
| [prompt.template.md](prompt.template.md) | A template for the reviewing agent's instructions: judge each line, then review against REVIEW.md, then end with a verdict line the workflow reads. |
| [REVIEW.template.md](REVIEW.template.md) | A template for REVIEW.md, the file that says which problems block a merge. |
| [boswell-review-rules.yml](boswell-review-rules.yml) | An excerpt from Boswell's review workflow: the two checkouts that keep the rules on the base branch. |

To use the starter, take two pull requests, because the workflow reads its script from the base branch:

1. `pull_request_template.md` in `.github/`, `count-checklist` in `.github/review/`, and REVIEW.md at the root.
2. `review.yml` in `.github/workflows/`, and that path under `owner_files` in `config/harness.yml`. This pull request is the first one the workflow judges.

The count then runs on every pull request, and the status says that no agent reviewed the code. To add the reviewing agent, follow the four steps in `review.yml`. `test/review_workflow_test.rb`, at the root of this repo, runs the workflow's own steps against a stand-in for GitHub.
