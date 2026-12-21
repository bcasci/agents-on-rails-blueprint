# lib/generator_todo_check.rb (excerpt; bin/generator-todo-check runs it on the repo's files)
# A Boswell generator (lib/generators/boswell/) marks each choice the writer must make with MARKER and
# the standard's rule that decides it. A marker left in the code is a choice not made, so
# bin/ci fails until the writer decides it and deletes the marker. An ordinary TODO comment stays
# allowed (Style/CommentAnnotation in .rubocop.yml).
#
# Plain Ruby with no I/O: the caller passes { path => text }. A test builds its cases from MARKER.
class GeneratorTodoCheck
  MARKER = "TODO(boswell-gen)".freeze
  # The templates hold the markers on purpose. Markdown names the marker as prose. This file defines it.
  EXEMPT = %w[lib/generators/boswell/**/templates/**/* **/*.md lib/generator_todo_check.rb].freeze

  def initialize(files)
    @files = files
  end

  # One line per marker left, with the fix.
  def problems
    @files.sort.reject { |path, _text| exempt?(path) }.flat_map do |path, text|
      text.each_line.with_index(1).select { |line, _number| line.include?(MARKER) }.map do |_line, number|
        "#{path}:#{number}: a generator #{MARKER} marker is left: decide what it asks, then delete the marker"
      end
    end
  end

  private

  def exempt?(path) = EXEMPT.any? { File.fnmatch?(it, path, File::FNM_PATHNAME) }
end
