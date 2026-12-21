# Rule: refusing unsafe commands

This rule belongs to [Refusing unsafe commands](../../../docs/05-agent-hooks.md#refusing-unsafe-commands). Build it as a hook that runs before every shell command, in your repo's language. Then run every case in [cases.yml](cases.yml) through it; each must give the expected answer.

## What the hook receives

The text of one shell command, exactly as the agent wrote it. The command can hold several commands joined by `&&`, `;` or `|`, quoted text, a heredoc, or a script passed to `bash -c` or `sh -c`.

## What it decides

The hook answers **allow** or **refuse**. It makes two checks, in this order, and refuses at the first match.

### 1. Secret files

Refuse any command that could read, decrypt or edit a secret. For a Rails app, that is a command that:

- runs `credentials:show`, `credentials:edit` or `credentials:diff`;
- reads `Rails.application.credentials` (for example through `bin/rails runner`);
- names `config/master.key`, a `config/credentials/*.key` file, or the `RAILS_MASTER_KEY` variable;
- touches the encrypted credentials file (`*.yml.enc`), unless the whole command is a single git command, such as `git add` or `git diff`, with no redirect to a file. Git may stage and commit the encrypted file, because it holds only encrypted text.

This check reads the whole command, quoted text included, because a secret is often read through a quoted snippet of Ruby.

### 2. Skipping the git hooks

Refuse any git command that skips the git hooks:

- the `--no-verify` option, or any shortening of it that git accepts, such as `--no-verif` or `--no-v`, given as an option of a git command;
- `git commit -n`, alone or bundled with other short options, such as `-an` or `-nm`;
- any change of the `core.hooksPath` setting: through `git -c`, `--config-env`, the `GIT_CONFIG_KEY_<n>` or `GIT_CONFIG_PARAMETERS` variables, or `git config` that sets or unsets it.

These are allowed:

- reading the setting, such as `git config core.hooksPath` or `git config get core.hooksPath`;
- setting it to the repo's own hooks folder, such as `git config core.hooksPath .githooks`;
- a flag after `--`, which git reads as a file name, and a flag that `git grep` or `git log --grep` searches for;
- other options that start the same way, such as `git push --no-verbose` or `git commit -uno`;
- `-n` in other git commands, such as `git log -n 3`.

Before this check, blank out quoted text and the body of a heredoc, so that a commit message can mention a flag. Still check the script inside `bash -c '...'` or `sh -c "..."`, because it runs.

Every other command is allowed.

## The message it gives

A refusal message says what was refused, why, and what to do instead, and quotes the part of the command that matched:

- For a secret: "Agents may not read, decrypt or edit the Rails credentials. Ask the owner to change them. Matched: `<the matching text>`"
- For a skip: "Agents may not skip the git hooks. Fix what the hook reports and run the command without the skip. Matched: `<the matching text>`"

Word the messages for your repo, but keep the three parts.
