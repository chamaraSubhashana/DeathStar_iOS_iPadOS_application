# Design Decisions

This document explains the main design choices I made in this project, why they were made, and what trade-offs were considered.

The general goal was to build something clean, testable, offline-aware, and easy to extend, without making the codebase unnecessarily abstract for a small assignment.

## Guiding Principle

The main balance in this project was:

- keep the code simple and readable
- separate responsibilities clearly
- support offline behavior properly
- leave room for future growth where it actually matters

I did not try to optimize for maximum abstraction everywhere. In a project of this size, too much indirection can make the code harder to read than the problem deserves.

## 1. Layering and Separation of Concerns

### Decision

The project is split into `Presentation`, `Domain`, and `Data` layers.

### Why

- `Presentation` handles UI and screen state
- `Domain` holds business-facing models, repository contracts, and use cases
- `Data` handles API calls, SwiftData persistence, DTOs, and repository implementation

This keeps the app easier to reason about. UI code does not need to know about API response shapes or database details.

### Trade-offs

- more folders and more files
- some extra mapping code
- slightly more setup than putting everything together in one layer

For this app, I felt the extra structure was worth it because the project already has networking, persistence, caching, mock data, and UI states.

## 2. Separate Models Per Layer

### Decision

I did not share one model across the whole app. Instead, I used separate models for:

- API DTOs
- SwiftData persistent models
- Domain entities

and connected them through mappers.

### Why

This keeps boundaries clean:

- API models represent the backend response
- persistent models represent local storage
- domain entities represent the app's business data

This prevents the UI and use cases from depending on backend structure or SwiftData implementation details.

### Trade-offs

- more boilerplate
- more mapper code
- some fields are repeated across model types

I accepted this because it gives better long-term flexibility. For example, if the API changes, the domain and UI do not need to change immediately. The same applies if local persistence changes later.

## 3. SwiftData as the Source of Truth

### Decision

SwiftData is the app's source of truth. The repository fetches remote data, maps it to persistent models, stores it, then reads from the database and maps that to domain entities.

### Why

This gives a clear and consistent data flow:

- remote data populates local storage
- local storage becomes the main place the app reads from
- cached data supports offline usage
- the app behaves consistently after first sync

This also avoids one code path for fresh API data and another code path for cached data. Everything flows through the same source.

### Trade-offs

- extra database read after a successful API call
- a little more work than directly returning the API response

I still preferred this because it simplifies correctness. With a small dataset, the extra step is negligible, and the consistency benefit is worth it.

## 4. Offline Support and Cache-Aware Behavior

### Decision

The app supports offline behavior after the first successful sync. On first launch, if there is no local data yet, the user must have internet in real API modes.

### Why

This matches the product need well:

- first launch needs data from somewhere
- after that, the app should still be usable from cache
- the behavior is explicit and understandable

This is why the splash flow checks whether cached data already exists and only blocks the first-time offline case.

### Trade-offs

- first-launch behavior is a little more complex than always trying the API
- it adds a small amount of state management during startup

I accepted that complexity because offline support is one of the more meaningful quality improvements in this assignment.

## 5. Off-the-Main-Thread SwiftData Service

### Decision

Database work is handled through a SwiftData service built with `@ModelActor`.

### Why

This keeps persistence work away from the main thread and makes the database layer concurrency-safe.

That is especially important because:

- reading and writing data should not risk blocking UI rendering
- SwiftData models should stay within their proper context
- the persistence layer should own database access rules

### Trade-offs

- more setup than using `ModelContext` directly in the UI or view model
- some extra conversion code is needed when crossing actor boundaries

This was worth it because database code is exactly the kind of work that should stay off the main thread.

## 6. Repository Pattern

### Decision

The repository is responsible for coordinating API calls, cache reads, force refresh behavior, and mapping back to domain entities.

### Why

This keeps the rest of the app simple:

- the use case asks for planets
- the repository decides whether to use cache or refresh
- the view model does not need to know persistence details

This is also where caching rules naturally belong.

### Trade-offs

- the repository implementation becomes one of the more important pieces in the app
- some people may see it as extra structure for a small project

I still chose it because once local + remote + offline logic exists, having one place that owns that behavior makes the app easier to maintain.

## 7. Async/Await and the Splash Loading Sequence

### Decision

The app uses `async/await`, and the splash screen intentionally waits during loading so the loading animation is visible.

### Why

- `async/await` keeps the networking and persistence flow easy to read
- the staged loading animation makes the launch feel intentional instead of flashing by too quickly
- the app can preload the initial dataset during startup

### Trade-offs

- the artificial delay makes launch slightly longer than the fastest possible path
- some users may prefer immediate transition when data is already cached

For this assignment, I felt the stronger launch presentation was worth the small delay.

## 8. MVVM with a Clean Architecture Leaning

### Decision

The UI is built with MVVM, while the project overall follows a clean-architecture style separation.

### Why

- views focus on layout and UI interaction
- view models handle screen-level state and async actions
- use cases express app actions in domain language
- repositories isolate data access concerns

This felt like a good middle ground: structured enough to be maintainable, but not so heavy that simple screens become difficult to follow.

### Trade-offs

- more moving parts than placing all logic directly in SwiftUI views
- for a very tiny app, this can feel like overhead

I tried to reduce that overhead by keeping UI-only state local to the views when reuse was not needed.

## 9. Coordinator Pattern for Navigation

### Decision

Navigation is handled with a coordinator rather than having navigation logic scattered across screens.

### Why

This gives a clearer app-level navigation flow, especially around startup and screen transitions.

It also helps avoid tightly coupling one screen to another.

### Trade-offs

- a coordinator can be more structure than a tiny app strictly needs
- simple apps can often get away with direct `NavigationStack` state in the view layer

I still used it because the app already has a splash-to-home flow and growing screen transitions. A coordinator keeps that cleaner as the app grows.

## 10. Dependency Injection Focused on the Use Case

### Decision

Dependency injection is used, but the container only registers the use case protocol that the app actually consumes. Lower-level services are composed inside the registration flow.

### Why

This keeps DI simple:

- the app resolves the use case it needs
- the container does not become a long list of internal implementation details
- lower-level pieces still remain swappable inside composition

### Trade-offs

- less flexibility if some lower-level dependency needs to be resolved directly later
- some teams prefer fully registering every service

For this project, I preferred a smaller DI surface area because it improves readability and matches how the app is actually used.

## 11. Protocol-Oriented Boundaries for Testability

### Decision

Protocols are used at key boundaries such as:

- repository
- use case
- API client

### Why

This makes testing easier and keeps boundaries explicit. It is the main reason the project can support focused unit tests and a stable `MOCK` scheme.

### Trade-offs

- too many protocols can make a small app feel over-engineered
- protocol indirection can make code navigation slower if overused

I tried to keep protocols only where they provide real value: around replaceable boundaries and test seams.

## 12. Network Layer Scalability

### Decision

The networking layer was designed to be scalable even though the app currently has only one GET request.

### Why

I still introduced:

- an `APIClient` protocol
- a default real client
- a mock client
- endpoint definitions
- central API error handling

This gives a reasonable foundation for future endpoints without needing to redesign the layer later.

I also left room in the API client structure for future authentication handling and request interception if the API grows.

### Trade-offs

- it is more setup than calling `URLSession` directly in one place
- for only one endpoint, it may feel slightly heavier than necessary

I accepted that because networking is one of the places where a small amount of structure pays off quickly.

## 13. Mock Client and Mock Responses

### Decision

The app includes a dedicated `MockAPIClient` and bundled JSON mock responses, activated by the `MOCK` scheme.

### Why

This improves development speed and reliability:

- UI can be built without depending on live internet
- tests become more predictable
- demos become safer
- startup behavior can be verified with stable data

### Trade-offs

- mock data can drift away from real API responses if not maintained
- one more code path must be kept healthy

Even with that cost, the productivity benefit was worth it.

## 14. Scheme-Based Build Configuration

### Decision

The app uses separate `DEV`, `MOCK`, and `PROD` schemes and config files.

### Why

This gives clear runtime modes:

- `DEV` for real API development
- `MOCK` for predictable local runs and tests
- `PROD` for production-like behavior

It also keeps environment decisions out of ad-hoc code branches.

### Trade-offs

- more project configuration to maintain
- developers need to understand which scheme to use

I felt this was a worthwhile trade because scheme-based separation is clear and practical.

## 15. Local Search and Local Sorting

### Decision

Search and sorting are implemented on the client side.

### Why

The API does not support search or filtering, and the dataset is small enough that local operations are fast and simple.

This gives a better user experience without introducing unnecessary backend assumptions.

### Trade-offs

- this would not scale well for very large datasets
- results are only as fresh as the locally stored list

For this assignment, local search and sorting were the right trade-off because they are simple, responsive, and fully sufficient for the dataset size.

## 16. No Pagination

### Decision

I intentionally did not implement pagination.

### Why

- the API does not provide pagination support
- the dataset is small
- client-side pagination would add complexity without real benefit

### Trade-offs

- if the dataset becomes much larger later, this decision would need to be revisited

For the current app, pagination would have been unnecessary engineering.

## 17. Simplicity Over Unnecessary Abstraction

### Decision

Not every possible extension point was abstracted. In several places, I preferred readability over creating extra reusable helpers.

### Why

This is a small assignment project, and code is often better when it is direct and easy to follow.

That means:

- keeping some UI state local to the screen
- avoiding generic abstractions that are only used once
- keeping DI registration focused
- only adding structure where it clearly supports testing, offline behavior, or future growth

### Trade-offs

- some duplication can remain
- certain future refactors may still be needed if the app grows significantly

I accepted that trade-off because over-engineering too early can hurt clarity more than it helps.

## Future Growth Paths

If this app grows, the current design leaves space for:

- more endpoints in the existing API layer
- authentication interceptors or token handling
- more repository methods and use cases
- server-driven filtering and sorting if the backend adds support
- pagination if the API and dataset size justify it
- more screens using the same coordinator and DI approach

## Summary

The main design direction was:

- clean boundaries
- offline-aware data flow
- testable architecture
- practical use of DI and protocols
- enough structure to scale
- but not so much abstraction that the project becomes hard to read

That balance was the main trade-off throughout the project.
