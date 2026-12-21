# lib/rubocop/cop/boswell/no_validate_false.rb (Boswell)
module RuboCop
  module Cop
    module Boswell
      # Flags `validate: false` passed to `save`, `save!`, `update`, `update!` or `valid?`. It skips every
      # validation, also the rules the process must keep. A rule that a process may skip is a validation with
      # `except_on:` a named context, and the process saves with that context (docs/standards/models.md
      # "Skipped rule").
      class NoValidateFalse < Base
        MSG = "Do not pass `validate: false`: it skips every rule. Give the skipped rule a named context " \
              "(`validate ..., except_on: :import`) and save with it (docs/standards/models.md " \
              "\"Skipped rule\").".freeze

        RESTRICT_ON_SEND = %i[save save! update update! valid?].freeze

        def_node_matcher :validate_false, <<~PATTERN
          (call _ _ ... (hash <$(pair (sym :validate) false) ...>))
        PATTERN

        def on_send(node)
          pair = validate_false(node)
          add_offense(pair) if pair
        end
        alias on_csend on_send
      end
    end
  end
end
