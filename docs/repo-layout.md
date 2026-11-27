# Repository layout and workflow history

Moved out of `.claude/CLAUDE.md` on 2026-11-28 (T2) so each session reads less. Open this when you need to find where something lives.

## Repository layout

```
Battlecruiser.xcworkspace/   # Open this, not the .xcodeproj: it holds the app project and the local packages
Battlecruiser.xcodeproj/     # The app target only: entry point, composition, assets, Info.plist settings. Links BattlecruiserKit's Root product
Sources/
  App/
    BattlecruiserApp.swift   # @main App entry point, creates WindowGroup
    ContentView.swift        # Composition root: RootView(dependencies: .live(...)), plus #Preview and #Playground
    AppConfig.swift          # Per-build settings that aren't secret (the WorkOS client id)
  Assets.xcassets/           # Asset catalog (AccentColor)
  PrivacyInfo.xcprivacy      # Privacy manifest for the whole binary (see Working conventions)
Tests/                       # BattlecruiserTests: app-level tests only (Swift Testing)
BattlecruiserKit/            # The one local package (decision D24); module graph in docs/parity-plan.md
  Package.swift
  Sources/PubDBModels/       # API types by area: Pub/, Pins/, Meta/, Account/, Community/, Writes/, Shared/, Errors/
  Sources/PubDBClient/       # Endpoint (Request/), one factory file per area (Endpoints/), PubQuery, ETags (Conditional/), TokenProvider (Auth/), PubDBClient+<Area>.swift
  Sources/ResponseCache/     # Raw responses on disk (Caches/), fetch time = file date, bounded (actor)
  Sources/Auth/              # WorkOS AuthKit with PKCE, tokens in the Keychain, refresh (AuthSession)
  Sources/UserLocation/      # Location permission + current coordinate (main actor)
  Sources/AppEnvironment/    # App-wide state: MetaStore (/meta), SessionModel (/me), MarksModel, Loadable, RemoteValue, LRUCache
  Sources/DesignSystem/      # The web's theme (Theme/), components (Components/), PubCard, BottomSheet (Sheet/), bundled artwork
  Sources/PubsMap/           # MKMapView: dots overlay (Dots/), full pins (FullPins/), PinsModel (/pins with ETags)
  Sources/PubsFeature/       # The Map tab: search, filters (Filters/), results list (List/), sheet, PubsModel
  Sources/PubDetailFeature/  # The pub panel: Panel/, Overview/, Reviews/, About/, Writes/ (reviews, photos, reports, facts)
  Sources/Account/           # Sign-in card, signed-in card, handle, avatar, delete account
  Sources/Me/                # The Me tab: account, Appearance, About
  Sources/Social/            # The Social tab: latest updates, leaderboard, boards
  Sources/Profile/           # Someone's page, follow
  Sources/Lists/             # The Lists tab: hit list and Been here
  Sources/Root/              # RootView: owns shared state, tab bar, wires features together (the only module importing features)
  Tests/<Module>Tests/       # One test target per module; PubDBModelsTests/Fixtures holds real production responses (docs/test-fixtures.md)
docs/                        # Backend guide, decisions, MVP plan, parity plan, server asks
```

## Workflow history

History: on 2026-10-16 Claude took "incremental commits with explanations of work done is the process" as permission. It created a branch, made three commits and pushed on through several steps without pausing for review, against both this file and what the user asked. That is why commits stayed the user's until 2026-11-27, and why push and branch changes still need asking.
