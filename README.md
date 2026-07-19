# dribble 🏀

A two-target iOS + watchOS app that detects basketball dribbles using the Apple Watch accelerometer and syncs session records to the iPhone for review.

## Features

- **Real-time dribble detection** — Uses CoreMotion `userAcceleration` at 50 Hz with a dynamic threshold algorithm (sliding-window mean + 2.5× standard deviation, floor 1.0)
- **Haptic feedback** — A click is played on each detected dribble via `WKInterfaceDevice`
- **Background session** — `WKExtendedRuntimeSession` keeps the watch app alive while you play
- **Wireless sync** — Sessions transfer from watch to phone via `WCSession.transferUserInfo`, deduplicated by UUID
- **Session history** — SwiftData-backed local storage on iPhone, grouped by calendar day with a 7-day history view

## Screenshots

### Apple Watch

| Start | Detecting | Finished |
|:-----:|:---------:|:--------:|
| <img src="screenshots/watch/start.png" width="160" alt="Watch idle state"> | <img src="screenshots/watch/doing.png" width="160" alt="Watch detecting dribbles"> | <img src="screenshots/watch/finish.png" width="160" alt="Watch finished session"> |

### iPhone

| Empty history | Session list |
|:-------------:|:------------:|
| <img src="screenshots/iphone/empty.png" width="240" alt="iPhone empty history"> | <img src="screenshots/iphone/list.png" width="240" alt="iPhone session list"> |

## Architecture

```
Watch: CoreMotion → DribbleDetector (count) → ContentView → WatchConnectivityManager
                                                                     ↓ transferUserInfo
Phone:                                          PhoneConnectivityManager → SwiftData (DribbleSession)
                                                                              ↓ @Query
Phone:                                          ContentView (history display)
```

### Key components

| Component | Target | Role |
|-----------|--------|------|
| `DribbleDetector` | watchOS | `ObservableObject` wrapping `CMMotionManager`; peak detection with refractory period (300 ms) |
| `ContentView` (Watch) | watchOS | Three-phase state machine: `idle` → `running` → `finished` |
| `WatchConnectivityManager` | watchOS | Sends session results as `UserInfo` via `WCSession` |
| `DribbleSession` | iOS | SwiftData `@Model` — `id`, `date`, `count`, `duration` |
| `PhoneConnectivityManager` | iOS | `WCSessionDelegate` singleton; receives and persists sessions |
| `ContentView` (iOS) | iOS | Today summary card + 7-day history list via `@Query` |

## Requirements

- iOS 18.6+
- watchOS 10.6+
- Xcode 16+
- Swift 5.0

## Build

```bash
# Both targets
xcodebuild -project dribble.xcodeproj -scheme dribble \
  -destination 'platform=iOS Simulator,name=Apple Watch Series 10 (46mm)' build

# iOS only
xcodebuild -project dribble.xcodeproj -scheme dribble \
  -destination 'platform=iOS Simulator,name=iPhone 17' build

# watchOS only
xcodebuild -project dribble.xcodeproj -scheme "dribble Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 10 (46mm)' build
```

## Test

```bash
xcodebuild -project dribble.xcodeproj -scheme dribble \
  -destination 'platform=iOS Simulator,name=iPhone 17' test

xcodebuild -project dribble.xcodeproj -scheme "dribble Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 10 (46mm)' test
```

## How detection works

1. Accelerometer reads `userAcceleration` at **50 Hz**
2. Each sample's magnitude is computed: `√(x² + y² + z²)`
3. A sliding window of **50 samples** maintains a running mean and variance
4. The dynamic threshold is `mean + 2.5 × σ`, with a floor of **1.0**
5. A dribble is registered when magnitude exceeds the threshold and at least **300 ms** have passed since the last peak (refractory period)

## License

MIT
