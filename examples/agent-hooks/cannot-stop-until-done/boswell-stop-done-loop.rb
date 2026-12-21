# .claude/hooks/stop-done-loop.rb (excerpt: before it checks anything)
# It opens the state of the job of the checkout's branch. With none it does nothing, so a session on
# another branch is never blocked by a job.
#
# While a subagent of the session runs (a file in the job's agents/ younger than AGENT_TTL, written by
# subagent-mark.rb) it does nothing: in a cloud session every Agent call runs in the background, so the
# turn ends while a coder still writes. The age limit keeps a crashed agent from turning the hook off for good.
#
# While a command the session started runs (a background Bash command, such as a 4-minute full test run)
# it does nothing too: the command's end wakes the session, so waiting on it is not a block.
AGENT_TTL = 2 * 60 * 60

input = begin
  JSON.parse($stdin.read)
rescue JSON::ParserError
  exit 0
end
dir = input["cwd"] || Dir.pwd
root, status = Open3.capture2("git", "rev-parse", "--show-toplevel", chdir: dir)
exit 0 unless status.success?
path = DoneState.path(root.strip, DoneState.branch(dir))
exit 0 unless path && File.exist?(path)

exit 0 if Dir[File.join(File.dirname(path), DoneState::FILES[:agents], "*")].any? { running?(it) }
exit 0 if RunningCommand.any?(File.basename(__FILE__), AGENT_TTL)
