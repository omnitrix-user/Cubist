# Cubist

A speedcuber's cognitive timer. Every solve measured by time and physiology — so improvement isn't just about going faster, but about going calmer.

## What it does

Cubist is a WCA-compliant Rubik's cube timer for iPhone with a companion Apple Watch app. Unlike conventional speedcubing timers, Cubist pairs every solve time with live heart rate data from your Apple Watch — surfacing **Calm Potential**, a rolling projection of what your solve time could be at your calmest physiological state.

For speedcubers who've plateaued on raw practice volume, Calm Potential reframes the question: *not how fast you've solved, but how fast you could solve if your body weren't in the way.*

## Key features

### WCA-compliant timer
- Touch-and-hold-release start mechanic, matching official competition timing
- 15-second inspection phase with +2 (15–17s) and DNF (17s+) penalty zones
- Manual post-solve penalty assignment: +2, DNF, or none
- Live solve timer at 30fps

### Two session types
- **PB Attempt** — open-ended session for chasing personal bests
- **Mock Comp** — 5-solve round simulating WCA competition format, with average-of-5 calculated automatically and session-ending on the fifth commit

### Heart rate integration
- Apple Watch streams live heart rate throughout each solve via HealthKit
- Per-solve HR trace persisted alongside time, scramble, and penalty
- Mean HR, peak HR, and pressure delta surfaced per solve

### Calm Potential
A rolling linear regression over your trailing 50 solves, modeling solve time as a function of mean HR during the solve. Surfaces a projected solve time at your calmest physiological baseline.

The metric only displays after a minimum solve count is hit — Cubist won't show you a number until the regression carries real signal.

### Insight-first navigation
- **Today** — Calm Potential headline, daily trend, readiness state, recommended session, streak
- **Train** — quick-start any session type, live timer with heart rate readout, post-solve summary
- **History** — solve heatmap, session list, per-session detail with HR overlay on the solve-time curve

## Design

- Pure black background, single amber accent (`#F5A623`)
- SF Pro Display Black for numerals, SF Pro for body
- 4pt spacing grid throughout
- All touch targets ≥44pt
- Designed for one-handed operation between solves

## Architecture

### Stack
- **Swift 5.9 / SwiftUI** — UI layer across iOS and watchOS
- **SwiftData** — local persistence for sessions, solves, and embedded HR snapshots
- **HealthKit** — heart rate sampling on watchOS during active workout sessions
- **WatchConnectivity** — bidirectional session-state and HR streaming between iPhone and Apple Watch

### Project structure
```
Cubist/
├── App/
│   ├── CubistApp.swift
│   └── RootView.swift
├── Models/
│   ├── Session.swift              # SwiftData @Model
│   ├── Solve.swift                # SwiftData @Model
│   ├── HRSnapshot.swift           # embedded Codable
│   ├── SessionType.swift
│   └── Penalty.swift
├── Services/
│   ├── TimerEngine.swift                # touch-and-hold-release state machine
│   ├── SessionManager.swift             # session lifecycle, commit/end
│   ├── Scrambler.swift                  # WCA-style move generator
│   ├── PhoneConnectivityManager.swift   # iPhone-side WCSession
│   └── CalmPotentialEngine.swift        # rolling regression
├── Views/
│   ├── Today/
│   ├── Train/
│   ├── History/
│   └── Components/
├── DesignSystem/
│   ├── CubistTheme.swift
│   ├── CubistTypography.swift
│   ├── CubistSpacing.swift
│   └── CardModifiers.swift
└── Cubist Watch App/
    ├── CubistWatchApp.swift
    ├── ContentView.swift
    ├── WatchConnectivityManager.swift
    └── HealthKitManager.swift
```

## Requirements

- iOS 17.0+
- watchOS 10.0+
- Apple Watch Series 4 or later with HealthKit
- Xcode 15.0+
- Apple Developer account (free tier sufficient for personal device testing)

## Setup

1. Clone the repo:
   ```
   git clone https://github.com/<your-username>/cubist.git
   ```
2. Open `Cubist.xcodeproj` in Xcode.
3. Set your development team under both targets — the iOS app and the Watch App.
4. Verify HealthKit capability is enabled on both targets.
5. Verify Background Modes → Workout processing is enabled on the Watch target.
6. Connect your iPhone, pair it with an Apple Watch.
7. Build and run to your iPhone — the Watch app installs automatically as the companion.

On first launch, Cubist will request HealthKit read permissions for heart rate.

## Roadmap

- **iPad** — adaptive layouts, side-by-side session + history
- **macOS** — Catalyst port with keyboard-driven timer
- **Algorithm reference** — searchable OLL / PLL / F2L library with practice mode
- **Additional puzzle types** — 2×2, 4×4, Pyraminx, Skewb
- **Multi-device sync** — solve history across Apple devices via iCloud

## Acknowledgments

Inspired by the WCA Regulations and the speedcubing community's relentless pursuit of marginal improvements. Built on Apple's HealthKit and SwiftData frameworks.

## License

MIT — see [LICENSE](LICENSE).

---

Built by Ayush Srivastava · 2026
