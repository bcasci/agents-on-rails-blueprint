# .claude/hooks/pre-edit-create-block.rb (excerpt)
# An error takes the safe path: an unreadable input, or a missing or malformed config, refuses each
# new file in a repository, because the hook cannot judge it. An existing file and a path outside any
# repository need no config, so they pass.
def refuse(message)
  warn "create-block: #{message}"
  exit 2
end

input = JSON.parse($stdin.read)
path = input.dig("tool_input", "file_path").to_s
refuse "the tool input has no file_path, so it cannot judge the write" if path.empty?

path = File.expand_path(path, input["cwd"] || Dir.pwd)
exit 0 if File.exist?(path)

relative = repository_path(path) # the path from the root of the file's own git repository
exit 0 if relative.nil?

entry = match(relative) # the first entry of create-blocks.yml whose glob matches
exit 0 unless entry

refuse <<~MESSAGE
  a new #{entry["name"]} starts from its generator, not a hand-written file (#{relative}).
  Run: #{entry["generator"]}
  Why: #{entry["why"].strip}
  Editing an existing file stays allowed. The blocked paths are in .claude/create-blocks.yml.
MESSAGE
