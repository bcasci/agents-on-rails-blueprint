# Merge rules

Examples for the section [Merge rules](../../../docs/07-ci-and-pull-request.md#merge-rules) of chapter 07.

| File | What it is |
| --- | --- |
| [merge](merge) | A starter merge script. It merges a pull request only when every required status passes on its latest commit, its acceptance checklist is finished, it changes no rule file, and its branch holds the latest base. Then it merges that exact commit. It never deploys. A marked place takes your own conditions. Save it as `bin/merge`, and tell the agent in AGENTS.md to merge only through it. `test/merge_test.rb`, at the root of this repo, proves each refusal. |
| [boswell-build-gh-merge.sh](boswell-build-gh-merge.sh) | An excerpt from Boswell's merge command, which every agent merges through. |
| [boswell-owner-files.rb](boswell-owner-files.rb) | An excerpt from Boswell: the list of rule files, and the refusal for a pull request that changes one. |

GitHub's branch protection can enforce the status rule on GitHub's side as well. A script still helps, because it gives the agent a clear reason when it refuses, and it can check things GitHub's setting cannot, such as the list of rule files.
