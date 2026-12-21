---
description: Read when you write or change a model, a validation, a scope or a callback.
---

# Models

An example with four short rules. Yours will say what your team wants. Each rule has an ID, on the line above it, so a generator, a linter rule or a hook can point to it.

<a name="associations"></a>
## An association says what happens to the records it owns

Every `has_many` and `has_one` names its `dependent:` option, such as `dependent: :destroy` or `dependent: :restrict_with_error`. Without it, deleting a record leaves the others pointing at nothing.

<a name="validations"></a>
## What must always be true of the data is a validation

Write one validation for each such rule, in the model, so every form, job and import gets the same answer. The database enforces it too where it can: `null: false` for a value that must be present, and a unique index for one that must be unique.

<a name="scopes"></a>
## A query that has a name is a scope

A controller or a view asks for `Order.recent`; it does not build the query itself. A scope is one line, and its name says what it returns. Never use `default_scope`: it changes every query, also the ones nobody meant to change.

<a name="callbacks"></a>
## A callback changes only its own record

Use a callback to tidy the record's own values, such as removing spaces around a name. Sending mail, calling another service or changing another record goes in a method that the controller or a job calls by name.
