# Design patterns by layer

New code follows the pattern of the layer it joins. Paths are relative to `Sources/StreamFeeds/`. The rule labels are explained in the [development](../SKILL.md) skill.

A request flows through the layers like this: a public object (`Feed`, `Activity`, a list or `FeedsClient`) calls a repository, the repository calls the generated `DefaultAPI` and returns `*Data` models, and the public object updates its state or sends a `StateLayerEvent`.

## Repositories (`Repositories/`)

- `required` A repository is an internal `final class X: Sendable` that stores only injected dependencies as `let`. It is stateless. `OwnCapabilitiesRepository` holds a shared cache on purpose.
- `convention` Methods are `async throws`, make the request and return `*Data` models, converted with `toModel()`. Paginated methods return `PaginationResult`. `queryFeedMembers` and `queryDevices` return generated responses, do not copy that.
- `convention` A repository does not send state-layer events. The caller does.
- Follow: `Repositories/BookmarksRepository.swift`.

## State layer (`StateLayer/`)

- `required` A feature has an action object and a state object. The action object (`BookmarkList`) is a `public final class X: Sendable` that holds repositories and a `@MainActor private let stateBuilder`, exposes `@MainActor public var state` and has `async throws` methods.
- `required` The state object (`BookmarkListState`) is `@MainActor public final class … : ObservableObject, StateAccessing`. Its `@Published` properties are `public private(set)`.
- `required` `FeedsClient` has one public factory method per action object, such as `bookmarkList(for:)`.
- Follow: `StateLayer/PaginatedLists/BookmarkList.swift` with `BookmarkListState.swift`.

## State-layer events (`StateLayer/EventHandling/`)

- `required` After a request that changes data, send the matching `StateLayerEvent` through `StateLayerEventPublisher`. Other loaded objects show the same data, and they learn about the change only through the event. Do not update just the object the method was called on.
- `required` A new WebSocket event gets a case in `StateLayerEvent` and a mapping in `init?(event:)`. An event without a mapping never reaches the state objects.
- `convention` Event handlers run off the main actor. Do the filtering there, then change the state in one `await self?.access { state in … }`.
- `convention` When an updated item no longer matches the query, remove it from the list.
- Follow: `addActivity` in `StateLayer/Feed.swift` for sending, `ActivityListState.swift` for handling.

## Merging updates (`Models/`)

- `required` Update an existing activity, bookmark, comment, feed or poll with `merge(with:)` instead of replacing it. WebSocket events do not carry the current user's own data, such as `ownReactions` and `ownBookmarks`, so replacing the item loses it.
- `required` A new property on a model with `merge(with:)` needs a decision there: take the incoming value, keep the existing one, or keep it when the incoming value is `nil`. Check what the WebSocket event sends.
- `convention` Change lists with the helpers in `Extensions/Array+Extensions.swift` (`sortedInsert`, `sortedUpdate`, `sortedMerge`, `updateAll`), which keep the sorting and remove duplicates.
- Follow: `merge(with:)` in `Models/ActivityData.swift`.

## Own capabilities

- `required` A method that fetches feeds, or models that contain a feed, passes them to `ownCapabilitiesRepository.saveCapabilities`. When that returns changes, it sends `.feedOwnCapabilitiesUpdated`. Refetching does the same.
- `convention` Local events that carry a feed need no extra call, because `OwnCapabilitiesStateLayerEventMiddleware` saves their capabilities. A new event that carries a feed is added to its `feedDatas`.
- Follow: `queryBookmarks` and `didRefetch` in `StateLayer/PaginatedLists/BookmarkList.swift`.

## Paginated lists and reconnection (`StateLayer/PaginatedLists/`, `StateLayer/Common/`)

- `required` A paginated list calls `subscribeToReconnectionRefresh` in `init` and conforms to `PaginatedListRefetching`. Its query conforms to `CursorPaginatedQuery` and its state to `PaginatedListState`.
- `required` When `isAutomaticSyncOnReconnectEnabled` is `false`, nothing runs after a reconnection, including watching a feed again. Subscribe with `subscribeToReconnectionRefresh`, or check the flag as `Activity` does.
- `pitfall` The query for the next page is built by hand from the loaded query. A new query option must be passed on there too, or later pages are fetched without it.
- `pitfall` The id of a collection is unique only within its name. Identify collections by `reference`. This is why `CollectionList` conforms to `StateRefetching` directly.

## Queries

- `required` A filter field and a sort field have the API name and a `localValue`. The same query then filters and sorts local events. Match the backend's behavior, because a wrong `localValue` shows items the server would not return.
- `convention` Document the supported operators of each filter field.
- Follow: `StateLayer/PaginatedLists/CollectionsQuery.swift`.

## Public API

- `convention` Deprecated API and typealiases for renamed types go in `Deprecations.swift`, with a message that names the replacement or the reason.
