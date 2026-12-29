Guidance for AI coding agents (Copilot, Cursor, Aider, Claude, etc.) working in this repository. Human readers are welcome, but this file is written for tools.

### Repository purpose

This repo hosts Stream's Swift SDK for Activity Feeds. It provides:
- The client, models and observable state objects for the Stream Feeds API (**StreamFeeds**)
- An in-app log viewer for demo apps and debug builds (**StreamFeedsLogsUI**), built on `StreamLogsUI` from `stream-logs-ui-swift`

Prioritize backwards compatibility, API stability and high test coverage when changing code.

### Public repository

This repository is public. Every commit, and every pull request, even a closed one, can be read by anyone, and removing content once it was pushed needs GitHub Support. Never add details of Stream's private backend or internal tooling, in code, docs, scripts, agent instructions or skills:
- database names, schemas, tables and columns;
- service names, ports, topology and internal hostnames;
- names, paths and layout of private repositories, and their binaries and flags;
- internal environment variables, feature flags, test profiles and credentials;
- logs, configs or command output from those systems.

The public API, as the SDK uses it, is fine. Tooling and agent skills that need backend internals, such as running the backend locally, belong in a private repository. If a change needs such details, stop and ask instead of committing them. The few references that already exist, such as the backend checkout the OpenAPI generator uses (see "Generated code"), stay as they are: don't add detail to them.

### Skills

Skills live in `skills/`. Before changing code, read the development skill. Before writing or running tests, read the test skill. Open `SKILL.md` directly if automatic discovery is unavailable.

| Task | Skill |
| --- | --- |
| Implement or fix behavior, regenerate OpenAPI code | [development](skills/development/SKILL.md) |
| Add tests, run checks, verify a change | [test](skills/test/SKILL.md) |

### Tech & toolchain

- Language: Swift 6.0 (`swift-tools-version: 6.0`, strict concurrency)
- Primary distribution: Swift Package Manager (SPM)
- Project file: `StreamFeeds.xcodeproj` (used for builds and tests)
- Xcode: 16.x or newer
- Platforms / deployment targets: see `Package.swift`. Do not lower targets without approval
- CI: GitHub Actions + Fastlane (see `.github/workflows/smoke-checks.yml` and `fastlane/Fastfile`)
- Linting and formatting: SwiftLint (`.swiftlint.yml`) and SwiftFormat (`.swiftformat`)
- Git hooks: lefthook (`lefthook.yml`) fixes lint and format on commit, and runs SwiftLint strict on push
- Tool versions are pinned in `Githubfile`, each with the SHA-256 of its download, which `Scripts/bootstrap.sh` verifies. When changing a version, update its checksums too (`shasum -a 256 <file>`)

### Dependencies

- **StreamCore** and **StreamAttachments** from [`stream-core-swift`](https://github.com/GetStream/stream-core-swift): networking, WebSocket, filters, logging, attachment uploads
- **StreamLogsUI** from [`stream-logs-ui-swift`](https://github.com/GetStream/stream-logs-ui-swift), used only by StreamFeedsLogsUI

Do not add third-party dependencies without approval.

### Project layout (high level)

```
Sources/
  StreamFeeds/
    Extensions/            # Array, sorting and OpenAPI helpers
    Models/                # Public *Data models and hand-written requests
    Repositories/          # API requests, mapped to *Data models
    StateLayer/            # Feed, Activity and their state objects
      EventHandling/       # StateLayerEvent and its publisher
      PaginatedLists/      # Query, list and state per paginated list
    WebSocket/             # Event middlewares
    generated/             # Generated from the OpenAPI spec, do not edit
  StreamFeedsLogsUI/       # In-app log viewer
Tests/
  StreamFeedsTests/        # Unit tests
    Docs/                  # Documentation snippets, compiled with the tests
    TestTools/             # Mocks and test data
DemoApp/                   # Demo app
Integration/               # SPM integration sample
Scripts/                   # Bootstrap and OpenAPI generation
```

### New files & target membership

`Sources/`, `Tests/` and `DemoApp/` are synchronized folders in `StreamFeeds.xcodeproj`. Adding, moving or deleting a file there needs no `project.pbxproj` change.

The exception is `Sources/StreamFeedsLogsUI/`, because `Sources/` belongs to the StreamFeeds target. Add a new file there to two `membershipExceptions` lists in `project.pbxproj`: the one for the StreamFeeds target, which leaves the file out, and the one for the StreamFeedsLogsUI target, which includes it.

### Schemes and demo app

Shared schemes: `StreamFeeds` builds the library and runs its tests, `DemoApp` builds the demo app. The commands are in the [test](skills/test/SKILL.md) skill.

Run `DemoApp` to validate changes that are visible in an app. Do not hardcode credentials. Use placeholders such as `YOUR_STREAM_KEY`.

### Linting & formatting

```
swiftlint lint --config .swiftlint.yml --strict
swiftformat --config .swiftformat --lint .
```

Leave out `--lint` to fix the formatting. Do not broadly disable rules. Scope exceptions and justify them in the PR.

### Generated code

Do not manually edit:
- `Sources/StreamFeeds/generated/`: produced by `Scripts/openapi_generate.sh`. See [openapi](skills/development/references/openapi.md).
- `Sources/StreamFeeds/Utils/SystemEnvironment+Version.swift`: updated during releases.

### Development guidelines

Public API

- Follow semantic versioning. Avoid source-breaking changes. When one is needed, deprecate first and offer a replacement.
- Update doc comments and the snippets in `Tests/StreamFeedsTests/Docs/` when public API changes.

Code documentation

- Write doc comments (`///`) only for `public` declarations. Do not add them to `internal`, `private` or test code.
- Keep doc comments concise: a one-line summary. Add parameter and return docs only when they are not obvious from the signature.
- Put a caveat, such as when a value is set or what is not supported, in an `- Important:` callout after a blank `///` line.
- Do not add inline comments narrating what the code or a change does. Comment only non-obvious constraints or reasoning.

Security & credentials

- Never commit API keys or customer data.
- Never commit details of Stream's private backend or internal tooling (see "Public repository").
- Redact tokens and sensitive headers in logs.
- If you add scripts, ensure they fail closed on missing env vars.

### Branching & changelog

- The default integration branch is `develop`. Feature branches are merged into `develop`.
- Name branches with a type prefix and a short kebab-case description, e.g. `add/collections-query`, `fix/reconnection-refetch`. Do not use personal name prefixes or ticket IDs.
- Update `CHANGELOG.md` under `# Upcoming` for client-facing changes, with the file's existing subsections, such as `### ✅ Added`, `### 🐞 Fixed` and `### 🔄 Changed`.
- Write one bullet per model or function, each with the PR link: ``- Add `language` to `BookmarksQuery` [#104](…)``. List the models first, sorted by name, then the functions, sorted by name.
- After a release, `# Upcoming` holds only an empty `### 🔄 Changed` placeholder. When adding the first entry, remove that empty placeholder, unless the new entry belongs under `### 🔄 Changed`.
- Add the entry after the PR has been opened, so it can include the PR link.

### Commits

- Start commit subject lines with a capital letter and do not end them with a period.
- Keep the subject line concise (ideally under 72 characters). Put additional context in the body.
- Do not include ticket IDs in commit subjects. Link tickets from the PR instead.

### Pull Requests

- Use the GitHub CLI to create a PR against `develop`, and link the relevant Linear issue.
- Follow `.github/PULL_REQUEST_TEMPLATE.md`. Do not mention things that were done and then reverted in the same PR.
- Keep PRs small and focused, and include tests.
- Do not add agent attribution, such as "Made with Cursor", to the PR description.

### Review comments

When asked to reply to review comments on GitHub:

- Keep replies clear and concise: state the outcome and the fact that decides it in a sentence or two, without restating the comment.
- A reply that says a change was made must let the reviewer see it without searching a larger diff: link the commit when it holds only this fix; otherwise link the exact lines in the commit's diff as a bare URL, `https://github.com/GetStream/<repo>/commit/<full sha>#diff-<sha256 of the file path>R<start>-R<end>` (`L` instead of `R` for removed lines), or quote the changed lines. Don't mention the plain SHA as well, since GitHub turns it into a link to the whole commit.
- Commit each review fix separately, so its reply can link the whole commit.
- A no-action reply explains the reason with the facts found, and links no commit.
- To correct a posted reply, edit it with `gh api -X PATCH repos/GetStream/<repo>/pulls/comments/<id>` instead of adding another.

### Maintain the skills

Each rule lives in one place: here, or in one skill when it matters only for that task.

- When a file path, name, command, version or described behavior here or in a skill no longer matches the code, correct it as part of the current change. This includes guidance that your own change makes outdated. Check the correction against the code, keep it to the outdated lines, and mention it in your summary.
- Adding, removing or changing a rule is the team's decision. Tell the user and propose the text. Code that breaks a rule does not make the rule outdated.
