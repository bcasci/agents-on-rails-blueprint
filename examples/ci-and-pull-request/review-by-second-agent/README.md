# Review by a second agent

Examples for the section [Review by a second agent](../../../docs/07-ci-and-pull-request.md#review-by-a-second-agent) of chapter 07.

| File | What it is |
| --- | --- |
| [review.yml](review.yml) | A starter GitHub Actions workflow. It counts the acceptance checklist, runs a reviewing agent, and posts one status named `review`. It takes its rules from the base branch. |
| [count-checklist](count-checklist) | A starter script, with no AI model, that confirms every line of the acceptance checklist in a pull request description is ticked. |
| [prompt.template.md](prompt.template.md) | A template for the reviewing agent's instructions: judge each line, then review against REVIEW.md, then end with a verdict line the workflow reads. |
| [REVIEW.template.md](REVIEW.template.md) | A template for REVIEW.md, the file that says which problems block a merge. |
| [boswell-review-rules.yml](boswell-review-rules.yml) | An excerpt from Boswell's review workflow: the two checkouts that keep the rules on the base branch. |

To use the starter, put `count-checklist` and `prompt.md` in `.github/review/`, REVIEW.md at the root, and `review.yml` in `.github/workflows/`. Add an `ANTHROPIC_API_KEY` secret, or change the review step to run your own coding tool.
