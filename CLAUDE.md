# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

**dribble** is a two-target iOS + watchOS app that detects basketball dribbles using the Apple Watch accelerometer and syncs session records to the iPhone for review.

## Build & run

```bash
# Build both targets
xcodebuild -project dribble.xcodeproj -scheme dribble -destination 'platform=iOS Simulator,name=Apple Watch Series 10 (46mm)' build

# Build just the iOS app
xcodebuild -project dribble.xcodeproj -scheme dribble -destination 'platform=iOS Simulator,name=iPhone 17' build

# Build just the watch app
xcodebuild -project dribble.xcodeproj -scheme "dribble Watch App" -destination 'platform=watchOS Simulator,name=Apple Watch Series 10 (46mm)' build

# Run tests (both targets)
xcodebuild -project dribble.xcodeproj -scheme dribble -destination 'platform=iOS Simulator,name=iPhone 17' test
xcodebuild -project dribble.xcodeproj -scheme "dribble Watch App" -destination 'platform=watchOS Simulator,name=Apple Watch Series 10 (46mm)' test
```

Targets: `dribble` (iOS 18.6+), `dribble Watch App` (watchOS 10.6+). Swift 5.0.

## Architecture

### Data flow

```
Watch: CoreMotion → DribbleDetector (count) → ContentView → WatchConnectivityManager
                                                                     ↓ transferUserInfo
Phone:                                          PhoneConnectivityManager → SwiftData (DribbleSession)
                                                                              ↓ @Query
Phone:                                          ContentView (history display)
```

### Key components

**`dribble/` (iOS app)**
- `DribbleSession.swift` — SwiftData `@Model` with `id` (UUID, unique), `date`, `count`, `duration`. This is the single source of truth for session records.
- `PhoneConnectivityManager.swift` — Singleton `WCSessionDelegate`. Receives `UserInfo` dicts from the watch, deduplicates by `id`, and inserts into the shared SwiftData `ModelContainer`. The container is injected via `configure(with:)` at app init.
- `ContentView.swift` — Reads sessions via `@Query` (sorted by date descending), groups by calendar day, and displays a today summary card + a 7-day history list. Uses SwiftUI `ContentUnavailableView` when empty.

**`dribble Watch App/` (watchOS app)**
- `DribbleDetector.swift` — `ObservableObject` that wraps `CMMotionManager`. Reads `userAcceleration` at 50 Hz, computes magnitude, and uses a sliding-window (50 samples) mean + variance to set a dynamic threshold (`mean + 2.5 × σ`, floor 1.0). A dribble is registered when magnitude exceeds the threshold and at least 300 ms have passed since the last peak (refractory period). Plays a haptic click on each count via `WKInterfaceDevice.current().play(.click)`.
- `ContentView.swift` — Three-phase state machine: `idle` → `running` → `finished`. On start, creates a `WKExtendedRuntimeSession` to keep the app alive in the background. On finish, sends results to the phone via `WatchConnectivityManager.sendSession()`. Shows a live count with `.contentTransition(.numericText())` and a `TimelineView` timer.
- `WatchConnectivityManager.swift` — `ObservableObject` singleton. Sends session results as `UserInfo` (`id`, `count`, `duration`, `date`) via `WCSession.transferUserInfo`. Tracks `lastSyncSucceeded` for UI feedback.
