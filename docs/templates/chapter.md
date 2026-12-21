<!--
Chapter template. Copy this file to docs/NN-<chapter id>.md, using the path that grid.yml
gives the chapter, and set the chapter's status in grid.yml to written in the same pull request.
Replace every line in [square brackets]. Delete these comments.
Read docs/CONVENTIONS.md first.
-->

# [NN] · [Chapter title]

[Two or three sentences: what this chapter covers, which column of the grid it belongs to, and which moments it acts at. Name each moment by its plain name with its Claude Code event, for example "before a tool runs (Claude Code: PreToolUse)".]

<!-- One section per concept that grid.yml assigns to this chapter, in the order of grid.yml. -->

## [Concept name, exactly as in grid.yml]
<!-- concept: [concept id from grid.yml] -->

**When it acts:** [moment plain name] · Claude Code: [event]. [For a moment outside the agent's tool, write the git hook or CI trigger instead, for example "At commit · git's pre-commit hook".]

[One short paragraph: what the concept does, in full sentences.]

### The mistake it prevents

[What goes wrong without it. If Boswell has a real case, describe it without names of customers, products, people or issue numbers.]

### Keep as is

[The idea, which is the same in every repo. Start from keep_as_is in grid.yml.]

### Set for your repo

[The values each repo chooses. One bullet per item of set_for_your_repo in grid.yml, with a sentence on how to choose.]

### Add your own

[Where the repo's own checks and tools fit at the same moment. One bullet per item of add_your_own in grid.yml.]

### In Boswell

[A short excerpt from the file named in boswell_example, in a code block, with its path as a comment on the first line. Under 30 lines. Then one or two sentences on what to notice. Link to the example folder if there is one: examples/<column id>/<concept id>/.]

## What follows

[One sentence pointing to the next chapter, with a link.]
