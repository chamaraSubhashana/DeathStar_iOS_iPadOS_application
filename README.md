# DeathStar

Small iOS app built with SwiftUI, SwiftData, and a simple clean-ish separation between `Domain`, `Data`, and `Presentation`.

The app shows Star Wars planets, caches them locally with SwiftData, and supports a mock mode for local/demo/testing runs.

## What This Project Does

- Loads a list of planets
- Stores the planets in SwiftData
- Uses SwiftData as the source of truth after data is saved
- Supports pull-to-refresh to force a fresh API fetch
- Supports a mock mode that reads local JSON instead of calling the real API
- Includes unit tests and one UI smoke test

## Screenshots

Here are a few sample screens from the app. you can find more in Screenshot folder. There are screen recordings as well.

| Splash | Home |
| --- | --- |
| <img src="ScreenShots/IMG_2441.PNG" alt="iPhone splash screen" width="260"> | <img src="ScreenShots/IMG_2442.PNG" alt="iPhone home screen" width="260"> |

| Detail Overlay | iPad Grid |
| --- | --- |
| <img src="ScreenShots/IMG_2443.PNG" alt="iPhone planet detail overlay" width="260"> | <img src="ScreenShots/IMG_0052.PNG" alt="iPad home screen grid" width="420"> |

## Requirements

You need:

- macOS with Xcode installed
- A recent Xcode version that supports the project settings and iOS 26.2 simulators
- An iPhone or iPad simulator

There are no external package dependencies to install for this project.

## Project Structure

High-level folders:

- `DeathStar/`
  - Main app source
- `DeathStarTests/`
  - Unit tests
- `DeathStarUITests/`
  - UI tests
- `DeathStar.xcodeproj/`
  - Xcode project

Important pieces:

- `DeathStar/App`
  - App entry, DI registration, app view
- `DeathStar/Domain`
  - Entities, repository protocol, use case
- `DeathStar/Data`
  - API layer, repository implementation, SwiftData persistence
- `DeathStar/Presentation`
  - Splash screen, home screen, shared view model
- `DeathStar/Resources/Mocks/ApiResponses/PlanetsResponse.json`
  - Local mock response used by the `MOCK` scheme

## Schemes

This project has 3 shared schemes:

- `DEV`
- `MOCK`
- `PROD`

### DEV

Use this when you want to run the real app against the real API in a debug-style setup.

What it does:

- Uses the real API client
- `DEBUG_ENABLED=YES`
- Reads `SCHEMA=DEV`
- If the local database is empty on the very first launch, the app needs internet to populate the cache

Good for:

- normal development
- checking the real networking flow
- verifying caching behavior with real responses

### MOCK

Use this when you want predictable local behavior and easy test runs.

What it does:

- Uses `MockAPIClient`
- Loads `PlanetsResponse.json` from the app bundle
- `DEBUG_ENABLED=YES`
- Reads `SCHEMA=MOCK`
- Skips the “Need internet for very first time” launch blocker

Good for:

- demos
- UI work
- running tests
- working offline

This is the safest scheme for smoke testing because it does not depend on live network access.

### PROD

Use this when you want production-like behavior.

What it does:

- Uses the real API client
- `DEBUG_ENABLED=NO`
- Reads `SCHEMA=PROD`

Good for:

- final behavior checks
- making sure the app runs without debug-only assumptions

## Important Note About the API

`DEV` and `PROD` both point at the real API configuration.

`MOCK` keeps the same base URL setting in config, but it does not actually use the real network client. The dependency injection setup swaps in `MockAPIClient`, so data comes from bundled JSON instead.

## First Run Behavior

The app has a splash screen and intentionally shows a fake loading delay so the animation is visible.

What happens on launch:

1. Splash screen appears
2. Planet data is requested through the use case
3. If data is fetched, it is saved into SwiftData
4. The app reads from SwiftData and moves to the home screen

In `DEV` and `PROD`:

- if this is the first run and the database is empty, internet is required
- if data is already cached locally, the app can continue using the cached data

In `MOCK`:

- the app uses bundled mock JSON
- first launch does not require internet

## How To Open and Run the App in Xcode

1. Open `DeathStar.xcodeproj`
2. In the top toolbar, choose a scheme:
   - `DEV`
   - `MOCK`
   - `PROD`
3. Choose a simulator
4. Press `Command-R`

Recommended first run:

- Use `MOCK`

That gives you the most predictable startup and avoids needing real internet for the first launch.

## How To Build From Terminal

### Build With MOCK

```bash
cd /path/to/DeathStar

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild build \
-scheme MOCK \
-project DeathStar.xcodeproj \
-destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
```

### Build With DEV

```bash
cd /path/to/DeathStar

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild build \
-scheme DEV \
-project DeathStar.xcodeproj \
-destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
```

### Build With PROD

```bash
cd /path/to/DeathStar

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild build \
-scheme PROD \
-project DeathStar.xcodeproj \
-destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
```

If `iPhone 17, OS 26.2` does not exist on your machine, replace it with any installed simulator.

## Testing Overview

The project uses:

- unit tests in `DeathStarTests`
- UI tests in `DeathStarUITests`
- a shared test plan at:
  - `DeathStarTests/TestPlans/DeathStarTestPlan.xctestplan`

Current test coverage added for this project:

- 4 unit tests
- 1 UI smoke test

### What The Unit Tests Cover

- repository returns cached data without hitting the API when cache already exists
- repository force refresh replaces cached data with fresh remote data
- use case forwards the correct `forceRefresh` value
- view model refresh path force fetches and keeps current data if refresh fails

### What The UI Smoke Test Covers

- app launches in `MOCK` mode
- splash completes
- home screen appears
- search field is visible

## How To Run All Tests In Xcode

Recommended way:

1. Open the project in Xcode
2. Select the `MOCK` scheme
3. Choose a simulator
4. Press `Command-U`

Why `MOCK` is recommended:

- it avoids live network dependency
- it is more stable for repeatable test runs
- the smoke test is meant to run in mock mode

## How To Run One Test From Xcode

If you only want one test:

1. Open the Test navigator with `Command-6`
2. Expand the test target you want
3. Click the run button next to a single test method

Examples:

- run all unit tests from `DeathStarTests`
- run only `testHomeScreenAppearsInMockMode`

## How To Run Tests From Terminal

### Run All Tests

```bash
cd /path/to/DeathStar

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild test \
-scheme MOCK \
-project DeathStar.xcodeproj \
-destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
```

### Run Only Unit Tests

```bash
cd /path/to/DeathStar

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild test \
-scheme MOCK \
-project DeathStar.xcodeproj \
-destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2' \
-only-testing:DeathStarTests
```

### Run Only The UI Smoke Test

```bash
cd /path/to/DeathStar

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild test \
-scheme MOCK \
-project DeathStar.xcodeproj \
-destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2' \
-only-testing:DeathStarUITests/DeathStarUITests/testHomeScreenAppearsInMockMode
```

## Where The Tests Live

- Unit tests:
  - `DeathStarTests/DeathStarTests.swift`
- UI smoke test:
  - `DeathStarUITests/DeathStarUITests.swift`
- Shared test plan:
  - `DeathStarTests/TestPlans/DeathStarTestPlan.xctestplan`

## Troubleshooting

### The app says it needs internet on first launch

That is expected in `DEV` and `PROD` when the local SwiftData database is still empty.

Use `MOCK` if you want to avoid that during local development or testing.

### The UI smoke test feels slow

That is normal.

The splash screen intentionally includes a visible fake loading delay, so the smoke test waits a few seconds for the home screen to appear.

### `xcodebuild` says it cannot find developer tools

Set `DEVELOPER_DIR` in the command like this:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
```

### The simulator name in the command does not exist

Open Xcode and check the available simulators in the device dropdown, then replace the destination name in the command.

You can also inspect destinations with:

```bash
cd /path/to/DeathStar

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild -scheme MOCK \
-project DeathStar.xcodeproj \
-showdestinations
```

## Recommended Daily Workflow

For normal coding:

1. Run the app with `MOCK`
2. Build UI and behavior safely
3. Use `DEV` when you want to verify real API integration
4. Run tests with `MOCK`

This keeps local development stable while still letting you check the real network path when needed.
