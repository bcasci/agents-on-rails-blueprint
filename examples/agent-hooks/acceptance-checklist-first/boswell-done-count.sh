# .claude/scripts/done-count (excerpt)
# Is a done list done? It reads the block between `<!-- done:start -->` and `<!-- done:end -->`
# in a file (a PR body, or a session's done list) and counts the lines that start with
# `- [ ]` or `- [x]`. The CI review, the finish check, the push command and the merge command run it.
# Exit: 0 when the block exists, a box is checked and none is unchecked; else 1 with why.
text=$(cat "$1") || exit 2
grep -qE '^<!-- done:end -->[[:space:]]*$' <<<"$text" || { echo "no done list"; exit 1; }
block=$(sed -nE '/^<!-- done:start -->[[:space:]]*$/,/^<!-- done:end -->[[:space:]]*$/p' <<<"$text")
[ -n "$block" ] || { echo "no done list"; exit 1; }
open=$(grep -cE '^[[:space:]]*- \[ \]' <<<"$block")
checked=$(grep -cE '^[[:space:]]*- \[[xX]\]' <<<"$block")
[ "$open" -eq 0 ] || { echo "$open unchecked: $(grep -m1 -E '^[[:space:]]*- \[ \]' <<<"$block" | sed -E 's/^[[:space:]]+//')"; exit 1; }
[ "$checked" -gt 0 ] || { echo "nothing checked"; exit 1; }
echo "done: $checked checked"
