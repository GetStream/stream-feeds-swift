---
name: development
description: >-
  Implement or fix behavior in Stream Feeds Swift (StreamFeeds, StreamFeedsLogsUI).
  Use for code changes in repositories, state objects, models and queries, and for OpenAPI regeneration.
---

# Development

1. Apply the rules in [AGENTS.md](../../AGENTS.md). They take precedence over this skill. Older code does not always follow them, so do not copy a neighbour that breaks one. The common case is doc comments: some internal declarations have `///`, new ones do not get it.
2. Before adding a type or a method to an existing layer (repository, state object, event, model, query), read [patterns](references/patterns.md) and follow the pattern for that layer.
3. When the change touches `Sources/StreamFeeds/generated/`, `Scripts/openapi*`, or needs a type, value or property that comes from the API, read [openapi](references/openapi.md).
4. Verify the change with the [test](../test/SKILL.md) skill before reporting it as done.

## Rule labels

The references label each rule:

- `required`: breaking it fails the build or CI, breaks users, or breaks something the layer's current code relies on.
- `convention`: the team's choice. Follow it unless the task says otherwise.
- `pitfall`: a mistake that has cost time before.
