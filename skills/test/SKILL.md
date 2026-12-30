---
name: test
description: >-
  Add or change tests and verify a change in Stream Feeds Swift.
  Use for writing tests, running lint and unit tests, and checking a change before handoff.
---

# Test

Tests live in `Tests/StreamFeedsTests/`, which mirrors the source tree. Mocks, helpers and test data live in its `TestTools/` folder. The rule labels (`required`, `convention`, `pitfall`) are explained in the [development](../development/SKILL.md) skill.

## Test design

- `convention` Use Swift Testing: a `struct X_Tests` with `@Test` functions and `#expect`. New tests go into the existing test file of the type.
- `convention` Test through the public objects (`Feed`, `Activity`, the lists) with a mocked client, and assert on the returned value and on `state`.
- `convention` A method that changes data gets a test that another loaded object updates too, because it should send a state-layer event.
- `convention` A new paginated list gets tests for the first page, the next page, a refetch after reconnection and each event it handles.
- `convention` Do not add a test that repeats an existing one, or that covers logic-free code or a mock.

## Mocks and test data

- `FeedsClient.mock(apiTransport:)` creates a client without a network. `APITransportMock.withPayloads` returns the payloads in order. `withMatchedResponses` picks them by path prefix. Use it when requests run in parallel or in an unknown order.
- `pitfall` Every request consumes one response. A request without one throws, and so does a payload of the wrong type. When the code under test starts to make an extra request, add its response.
- Assert on the sent requests with `APITransportMock.requests`.
- `convention` Create generated responses and events with the `dummy()` helpers in `TestTools/*+Testing.swift`. Add a helper there when a type lacks one.
- Send WebSocket events with `client.eventsMiddleware.sendEvent(…)`. Trigger a refetch with `client.simulateReconnection()`.
- `convention` State that changes after an event or a reconnection is awaited with `waitUntil`. Do not add fixed sleeps.

## Documentation snippets

`Tests/StreamFeedsTests/Docs/` holds the code samples of the public docs. They are compiled and never run. A public API change that breaks one breaks an app the same way.

## Running checks

- Run the tests of the types you changed (`RunSomeTests`, or `-only-testing:` on the command line). Run the whole `StreamFeeds` plan when the change touches event handling, merging, refetching, generated code or a helper used across the SDK. CI runs everything.
- Lint and format the changed Swift files. The commands are in AGENTS.md, and lefthook runs both tools on commit.
- `required` A run that executed 0 tests is not a pass, and a run that was cancelled or timed out is incomplete. Report the executed test count.
- With the Xcode MCP tools, use the project inside the current checkout, because results from another worktree prove nothing about this change. Opening the project can reorder entries in `project.pbxproj`. Keep that change and tell the user.
- After a public API change, build `DemoApp`.
- CI posts the public interface report on the PR. It does not see computed properties declared in extensions. It compares members by position, so one member added in the middle of a type shows the later ones as removed and added.

## Commands

Use these when the Xcode MCP tools are not available. Take the device and the OS version from `IOS_SIMULATOR_DEVICE` in `.github/workflows/smoke-checks.yml`, or use another booted simulator.

Build:

```
xcodebuild \
  -project StreamFeeds.xcodeproj \
  -scheme StreamFeeds \
  -destination 'platform=iOS Simulator,name=<device>,OS=<version>' \
  -configuration Debug build
```

Run one test type:

```
xcodebuild \
  -project StreamFeeds.xcodeproj \
  -scheme StreamFeeds \
  -testPlan StreamFeeds \
  -destination 'platform=iOS Simulator,name=<device>,OS=<version>' \
  -only-testing:StreamFeedsTests/<TestType> test
```
