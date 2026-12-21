# lib/cop_disable_check.rb (Boswell), an excerpt. @approved is config/rubocop/approved-disables.yml, a map of
# each file to the rules the owner approved there. Only the owner merges a change to that file.

  # The directives that turn off an unapproved Boswell cop, in each Ruby file.
  def directives(sources)
    sources.flat_map do |path, text|
      next [] unless self.class.ruby?(path)

      Prism.parse_comments(text).filter_map do |comment|
        cops = boswell_cops(comment.slice) - Array(@approved[path])
        Directive.new(path:, line: comment.location.start_line, text: comment.slice.strip, cops:) if cops.any?
      end
    end
  end
