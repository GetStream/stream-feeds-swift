# OpenAPI code generation

`Scripts/openapi_generate.sh` regenerates `Sources/StreamFeeds/generated/feeds` from the backend spec. The helpers live in `Scripts/openapi_generate_helpers.sh` and the lists in `Scripts/openapi-allowed.json`. Never edit the output by hand. Change the script or the lists and rerun it. The rule labels are explained in the [development](../SKILL.md) skill.

## Running it

- The script needs the backend repo checked out at `../chat` (override with `CHAT_DIR`), plus `jq` and `swiftformat`.
- `required` The checked-in output can be older than the spec, so bring the backend checkout up to date first. Check its status and branch before touching it. When it has uncommitted changes or is not on its default branch, ask the user.
- `pitfall` Do not build while the script runs. It deletes and recreates the generated folder.
- `required` A second run must produce identical output, and the build and the tests must pass.
- `convention` A run also picks up unrelated spec changes. Keep the ones the task needs and leave the rest for their own change.

When the API has something the generated code lacks, regenerate. Do not add the missing piece by hand in an extension or a hand-written type. Stop and ask only when the up-to-date spec still lacks it, or the backend checkout cannot be updated.

## Lists in `openapi-allowed.json`

- `allowedEndpoints` lists the exposed endpoints and the script drops the rest. To expose one, add it and rerun. Its models come back automatically, and models that `DefaultAPI` and `FeedsEvent` no longer reach are deleted.
- `encodableOnlyModels` (requests), `decodableOnlyModels` (responses and events) and `codableModels` (both): every generated model is in exactly one of them, or the script fails.
- `removedProperties` strips properties that feeds clients cannot use. Each entry is `{ "<property>": "<reason>" }` with a short reason: Unused (not exposed), Chat only, Video only, Server-side only, Webhooks only, Deprecated (name the replacement), Moderation tooling or dashboard, or Legacy Feeds v2 model. The script fails when an entry lacks a reason, when a listed endpoint or property is missing from the generated code, or when a listed model is pruned.
- `removedPropertiesFromAllModels` strips a property from every model that declares it with the exact type. Each entry is `{ "<property>: <type>": "<reason>" }`. The script fails when no model declares it.

## Rules

- `required` Before exposing a new property, check that client-side requests accept or receive it. Expose the ones that work for feeds clients and list the rest in `removedProperties`.
- `required` Generated models are public. When two of them are identical, keep the redundant name as a `public typealias` in hand-written code and add the model to the list of files the script deletes. `UserResponseCommonFields` in `Extensions/OpenAPI+Extensions.swift` is the example.
- `convention` A changed initializer of a generated model needs no deprecated shim and no CHANGELOG entry. Hand-written public API still gets a deprecation first.
- `pitfall` The API sends empty collections as `[]` or `{}`, not `null`. Confirm a suspected `null` in a required field with a captured response before making the field optional.
- `convention` A workaround for a spec bug gets a comment with its ticket ID, as the `CHA-6288` one in the script.
