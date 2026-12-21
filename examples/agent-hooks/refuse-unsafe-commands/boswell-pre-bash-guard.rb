# .claude/hooks/pre-bash-guard.rb (excerpt: the patterns of the hook-skip check)
# Read this for its shape, and build from RULE.md and cases.yml, not from this file. It fails three
# cases: it blanks all quoted text, so a quoted `-c 'core.hooksPath=...'` or `"--no-verify"` slips
# through, and it does not check a heredoc fed to a shell. Its `it` block parameter needs Ruby 3.4;
# on older Ruby the hook crashes, and a crashed hook lets the command run.
# Refused: --no-verify or a prefix of it as an option of git, not after -- or in git grep; commit -n,
# also bundled (-an); a change of core.hooksPath (git -c, --config-env, GIT_CONFIG_KEY_<n> or
# _PARAMETERS, git config set or unset). A read passes. Quoted text and a heredoc body are blanked
# (a message may name a flag); a bash -c or sh -c script is not.
W = /[^\s;&|]/ # a character of a word; S is the space between the words of one command
S = /[ \t]/
HP = /(?i:core\.hookspath)\b/
GIT = /\bgit(?>#{S}+(?:-[Cc]|--(?:git-dir|work-tree|namespace|config-env))#{S}+#{W}+|#{S}+-#{W}+)*+#{S}+/o
SKIP = Regexp.union(
  /#{GIT}(?!grep(?!#{W}))#{W}+(?:#{S}+(?!--(?!#{W}))#{W}+)*?#{S}+--no-v(?:e(?:r(?:i(?:fy?)?)?)?)?(?!#{W})/o,
  /#{GIT}commit(?!#{W})(?:#{S}+#{W}+)*?#{S}+-[aeiopqsvz]*n/o,
  /\bgit\b[^;&|\n]*(?:#{S}-c#{S}*|--config-env(?:=|#{S}+))#{HP}/o,
  /\bgit\b[^;&|\n]*#{S}config(?!#{W})[^;&|\n]*(?:\bunset\b[^;&|\n]*#{HP}|#{HP}#{S}+(?!\.githooks(?:\s|\z))\S)/o
)
ENV_KEY = /\bGIT_CONFIG_(?:KEY_\d+=['"]?|PARAMETERS=[^;&|\n]*)#{HP}/o # read before the blanking
SCRIPT = /\b(?:ba)?sh#{S}+(?:-#{W}+#{S}+)*?-\w*c#{S}+(?:'([^']*)'|"([^"]*)")/o
HEREDOC = /(<<-?[ \t]*(['"]?)(\w+)\2[^\n]*\n).*?^[ \t]*\3$/m

def skip(command)
  scripts = command.scan(SCRIPT).flatten.compact
  command = command.gsub(HEREDOC, '\\1')
  command[ENV_KEY] || command.gsub(/'[^']*'|"[^"]*"/, "''")[SKIP] || scripts.filter_map { skip(it) }.first
end
