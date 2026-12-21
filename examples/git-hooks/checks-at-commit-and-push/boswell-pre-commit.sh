# .githooks/pre-commit (Boswell, excerpt: the RuboCop and Herb part)
# RuboCop and the Herb linter read the file on disk, and an unstaged change must not pass or fail the
# commit. So both run in a temporary tree of the staged index: the staged files, and the staged
# configs and custom cops and rules. The index copy takes under a second.
RB=()
while IFS= read -r -d '' f; do RB+=("$f"); done < <("${STAGED[@]}" --name-only -z --diff-filter=ACMR -- '*.rb' '*.erb')
ERB=()
while IFS= read -r -d '' f; do ERB+=("$f"); done < <("${STAGED[@]}" --name-only -z --diff-filter=ACMR -- '*.erb')
# ...
STAGED_TREE="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$STAGED_TREE"' EXIT
git checkout-index -a --prefix="$STAGED_TREE/"
# ...
if [ ${#RB[@]} -gt 0 ]; then
  if ! (cd "$STAGED_TREE" && bin/rubocop --force-exclusion --fail-level=convention -- "${RB[@]}"); then
    echo "[pre-commit] RuboCop found offenses in the staged content. Run bin/rubocop -A, then $FIX."
    exit 1
  fi

  # The Herb linter checks the HTML of the staged ERB (.herb.yml). Only an error-level offense fails it.
  if [ ${#ERB[@]} -gt 0 ] && ! (cd "$STAGED_TREE" && npx --yes @herb-tools/linter@0.11.1 "${ERB[@]}"); then
    echo "[pre-commit] The Herb linter found offenses in the staged ERB. Fix them, then $FIX."
    exit 1
  fi
fi
