# lib/health_sweep.rb (Boswell), cut to the check that runs on each cleanup change before it is pushed.
# The agent made the change; plain code decides whether it may go out.
HARNESS = %r{\A(?:\.github|\.claude)/}

# Why a cleanup PR's changed files may not go out, or nil. owner_files is OwnerFiles::PATTERN.
def refusal(files, owner_files)
  return "the change is empty" if files.empty?

  forbidden = files.grep(Regexp.union(HARNESS, owner_files))
  "it changes #{forbidden.join(", ")}, which a cleanup PR may not change" if forbidden.any?
end
