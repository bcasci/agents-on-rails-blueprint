<!-- app/models/AGENTS.md (excerpt) -->
# Model checklist (app/models)

Standard: `docs/standards/models.md`. Follow `AGENTS.md` "Tenant isolation"; the cops in
`config/rubocop/boswell-models.yml` check the model boundary.

1. A soft-delete counter or a `before_discard` guard: `models.md` "Soft delete".
2. A value object in `app/models/<plural model>/`: `models.md` "Value objects".
3. A presentation class in `app/models/view_models/`: `docs/standards/views.md`.
4. A model that `belongs_to` a discardable parent: `models.md` "Soft delete", kept through the parent.
