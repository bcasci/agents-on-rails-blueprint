# .githooks/pre-push (Boswell)
#!/usr/bin/env bash
# pre-commit's checks over the files each pushed ref changes: a rebase pick and a clean merge
# commit run no pre-commit. It reports and fixes nothing; the fix commit runs pre-commit. Each ref is
# judged from its merge base with origin/main, the range CI judges, so main's own changes are not
# judged after a merge or a rebase. A deleted ref is skipped, and so is a ref with no merge base, with a note.
set -e
INDEX="$(mktemp)"; trap 'rm -f "$INDEX"' EXIT
if ! git rev-parse --verify -q 'origin/main^{commit}' >/dev/null; then
  echo "[pre-push] origin/main is missing: run git fetch origin main, then push again."
  exit 1
fi
while read -r _ local _ _; do
  case "$local" in *[!0]*) ;; *) continue ;; esac
  if ! base="$(git merge-base origin/main "$local")"; then
    echo "[pre-push] $local has no merge base with origin/main; its lints are skipped."
    continue
  fi
  GIT_INDEX_FILE="$INDEX" git read-tree "$local"
  GIT_INDEX_FILE="$INDEX" LINT_BASE="$base" "$(dirname "$0")/pre-commit" </dev/null
done
