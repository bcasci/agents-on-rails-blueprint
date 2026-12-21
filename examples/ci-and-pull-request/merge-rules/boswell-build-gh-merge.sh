# .claude/scripts/build-gh in Boswell (excerpt): the merge command. Every agent merges through it.
# The two statuses, read now: main has no GitHub setting to hold the merge. Each must be success
# on the head; pending, error, failure and missing refuse, naming the status.
gates="$(gh api "$REPO/commits/$3/status" \
  --jq '[.statuses[] | {(.context): .state}] | add // {} | "\(.["boswell/all-ci-jobs"] // "missing") \(.["boswell/review"] // "missing")"')" || exit 1
read -r ci review <<< "$gates"
for gate in "boswell/all-ci-jobs=$ci" "boswell/review=$review"; do
  [ "${gate#*=}" = success ] || { echo "build-gh: ${gate%%=*} is ${gate#*=} on $3, not success; merge once boswell/all-ci-jobs and boswell/review are both success" >&2; exit 1; }
done
# The done list is done: a checked line and no unchecked one (the same count review.yml runs).
count="$(printf '%s' "$pr" | jq -r '.body // ""' | "$ROOT/.claude/scripts/done-count" -)" || {
  echo "build-gh: PR #$2's done list is not done: $count" >&2; exit 1; }
# Only the product owner merges a PR with the label owner-merges or a change to an owner file
# (.claude/build/lib/owner_files.rb): the check is here, so no caller relies on its own judgment.
#   ... OwnerFiles.refusal(n, labels, files) ...
# The head holds its base: a head behind its base was checked against an older base.
behind="$(gh api "$REPO/compare/$base...$3" --jq .behind_by)" || exit 1
[ "$behind" = 0 ] || { echo "build-gh: PR #$2's head $3 is $behind commits behind $base; bring $base in, then merge the new head once both statuses are success on it" >&2; exit 1; }
sha="$(gh api -X PUT "$REPO/pulls/$2/merge" -f merge_method=squash -f "sha=$3" --jq .sha)" || exit 1
echo "MERGED=$sha"
