# .claude/build/lib/owner_files.rb in Boswell (excerpt): the rule files. A pull request that changes
# one gets the label owner-merges, and the merge command refuses it for every caller.
module OwnerFiles
  PATTERN = Regexp.union(
    %r{(?:\A|/)(?:CLAUDE|AGENTS)\.md\z}, /\AREVIEW\.md\z/, %r{\A\.claude/rules/}, %r{\A\.claude/build/ceilings\.yml\z},
    %r{\Aconfig/rubocop/approved-disables\.yml\z} # the product owner's approved cop disables
  )
  LABEL = "owner-merges".freeze

  module_function

  # The changed files that are owner files.
  def among(files) = Array(files).grep(PATTERN)

  # Why the PR may not be merged by a script, or nil. labels are the PR's label names, files its changed files.
  def refusal(number, labels, files)
    return "PR ##{number} has the label #{LABEL}: only the product owner merges it" if Array(labels).include?(LABEL)

    owned = among(files)
    "PR ##{number} changes #{owned.join(", ")}: only the product owner merges it (#{LABEL})" if owned.any?
  end
end
