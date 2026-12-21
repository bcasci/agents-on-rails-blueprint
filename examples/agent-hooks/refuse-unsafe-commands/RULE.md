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
- names `config/master.key`, any other key file under `config/`, also through a wildcard such as `config/*.key`, or the `RAILS_MASTER_KEY` variable;
- runs `kamal secrets`, or names `.kamal/secrets`, the file where Kamal, Rails' deploy tool, reads the key;
- touches the encrypted credentials file (`*.yml.enc`), unless the whole command is a single git command that only stages, commits, moves or removes it (`git add`, `git commit`, `git mv`, `git rm`, `git status`), with no redirect to a file. Git may stage and commit the encrypted file, because it holds only encrypted text. Refuse `git diff`, `git show`, `git log -p` and other git commands that print a file's content: a new Rails app sets `diff=rails_credentials` in `.gitattributes`, and once a person runs `bin/rails credentials:diff --enroll`, these commands print the credentials decrypted.

Do not enroll the credentials diff driver for an agent's checkout. Once it is enrolled, `git log -p` or `git show` with no path also print the credentials, and no check on the command's text can tell.

A *single git command* is one command whose first word is `git`, with nothing joined to it by `&&`, `;`, `|` or a newline.

This list cannot catch every way to read a file: `grep -r . config` names no key. The sure protection is to keep the keys off the agent's machine.

This check reads the whole command, quoted text included, because a secret is often read through a quoted snippet of Ruby.

### 2. Skipping the git hooks

Refuse any git command that skips the git hooks:

- the `--no-verify` option, or any shortening of it from `--no-v` up, such as `--no-verif` or `--no-v`, given as an option of a git command. Refuse every such shortening, even one git would reject as unclear for a given command;
- `git commit -n`, alone or bundled with other short options, such as `-an` or `-nm`;
- any change of the `core.hooksPath` setting: through `git -c`, `--config-env`, the `GIT_CONFIG_KEY_<n>` or `GIT_CONFIG_PARAMETERS` variables, or `git config` that sets or unsets it.

These are allowed:

- reading the setting, such as `git config core.hooksPath` or `git config get core.hooksPath`;
- setting it to the repo's own hooks folder, written `.githooks` or `./.githooks`, through `git config` or `git -c`, such as `git config core.hooksPath .githooks`;
- a flag after `--`, which git reads as a file name, and a flag that `git grep` or `git log --grep` searches for;
- other options that start the same way, such as `git push --no-verbose` or `git commit -uno`;
- `-n` in other git commands, such as `git log -n 3`.

Read each command the way the shell does. The shell removes quotes before git sees the words, so a quoted word is still an option: `git -c 'core.hooksPath=/dev/null' commit` and `git commit '--no-verify'` both skip the hooks. Text in quotes is safe only when it is the value of an option that takes one, such as the message after `-m` or `--message`, or the file after `-F` or `--file`; that is how a commit message can mention a flag. When you are not sure an option takes a value, treat the quoted word as an option: a wrong refusal is safer than a skip that gets through. Do not blank out all quoted text: that is how a quoted `-c` setting slips through.

Also check every script that runs:

- the script inside `bash -c '...'` or `sh -c "..."`;
- the body of a heredoc fed to a shell, such as `bash <<'SH'`, and a string fed to one, such as `bash <<< '...'`;
- a command inside `$(...)`, backticks or `( ... )`, and the arguments of `eval` and `xargs`;
- a command after a word of the shell, such as `then`, `do`, `!` or `{`, or after a program that runs another one, such as `env`, `nohup` or `timeout`.

The body of a heredoc fed to a command that only reads text, such as `git commit -F - <<'MSG'`, is a message, not a script.

Every other command is allowed.

## The message it gives

A refusal message says what was refused, why, and what to do instead, and quotes the part of the command that matched:

- For a secret: "secret-guard: agents may not read, decrypt or edit the Rails credentials or their keys. Ask the owner to change them. Matched: `<the matching text>`"
- For a skip: "skip-guard: agents may not skip the git hooks. Run the command again without the skip, and fix what the git hook's own message names. Matched: `<the matching text>`"

Word the messages for your repo, but keep the three parts, and keep the name of the check (`secret` or `skip`) in the message: the cases check for it.

## When the hook cannot decide

If the hook cannot read its input, or its own code fails, it refuses. In Claude Code an error that is not a refusal lets the command run, so a crash must never be the hook's answer.
