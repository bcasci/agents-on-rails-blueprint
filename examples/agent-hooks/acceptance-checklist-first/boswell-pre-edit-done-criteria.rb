# .claude/hooks/pre-edit-done-criteria.rb (excerpt)
# Runs before Write, Edit, MultiEdit and NotebookEdit (Claude Code: PreToolUse).
# While a job is open for this branch and its done list has no task line, it refuses a write
# anywhere in the checkout but the job's state file. A path outside the checkout passes.
input = begin
  JSON.parse($stdin.read)
rescue JSON::ParserError
  exit 0
end
dir = input["cwd"] || Dir.pwd
root, status = Open3.capture2("git", "rev-parse", "--show-toplevel", chdir: dir)
exit 0 unless status.success?

root = File.realpath(root.strip)
path = DoneState.path(root, DoneState.branch(dir)) # tmp/build/jobs/<branch>/state.json
exit 0 unless path && File.exist?(path)
done = File.join(File.dirname(path), DoneState::FILES[:done])
exit 0 if File.exist?(done) && File.read(done).match?(/^[ \t]*[-*] \[[ xX]\]/)

tool = input["tool_input"] || {}
target = File.expand_path(tool["file_path"] || tool["notebook_path"] || "", dir)
exit 0 if target == path || !target.start_with?("#{root}/")

puts JSON.generate({ hookSpecificOutput: {
  hookEventName: "PreToolUse", permissionDecision: "deny",
  permissionDecisionReason: "Write the done list first: the issue's criteria, plain text " \
    "(`.claude/scripts/check-done criteria \"<one>\" \"<two>\" ...`)"
} })
