# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Command rules (read first)

- Build and test freely to check your own work: `xcodebuild`, `swift build`/`swift test`, `xcrun simctl` and the Simulator tools are all fine (changed 2026-11-27, Workflow rule 7). Git is limited to committing steps (see Workflow).
- Don't change Xcode settings, signing or the active developer directory (`xcode-select -s`) without asking.
- **Tools on this Mac** (set up by the user 2026-11-28):
  - `xcode-select` points at `/Applications/Xcode.app`, so there's no more `DEVELOPER_DIR=` prefix.
  - Build: `xcodebuild -workspace Battlecruiser.xcworkspace -scheme Battlecruiser -destination 'platform=iOS Simulator,name=iPhone 18 Pro' build`.
  - Package tests: from `BattlecruiserKit/`, the `BattlecruiserKit-Package` scheme, `test`.
  - Run: `xcrun simctl install booted <app>`, then `launch` and `io booted screenshot`.
  - Touch (tap, swipe, drag, reading the screen's layout): **AXe** (`axe`). Use it to check gestures and animations: record with `simctl io recordVideo` and look at the frames with `ffmpeg`.
    For a slow drag that SwiftUI sees move by move, use `axe swipe --duration 1 --delta 10`. Held `axe touch --down` moves don't reach SwiftUI gestures. `axe describe-ui` gives frames (the sheet's grabber is labelled by detent).
  - The **XcodeBuildMCP** server is registered too (`mcp__XcodeBuildMCP__*`), but it still failed to connect on 2026-11-28. Use `xcodebuild`.
  - If `axe` or the MCP tools are missing, say so in the log and the reply. Don't install them yourself.
  - `.claude/settings.json` allows the read-only ones without a prompt.

## Workflow: one step, one commit, a handoff log (read first)

Changed on 2026-11-27 at the user's request. The user drives sessions from a phone and
clears them often to save usage, so any agent must be able to pick up where the last
one died.

1. Work from the checklist in `docs/handoff.md` (the handoff log). Do the next unticked
   step. Read `docs/parity-plan.md` only when the step needs the plan behind it.
2. Each step is **one commit** on the current feature branch (today
   `feature/ux-feedback-1127`): the code, the ticked box and a dated line in that log (move finished steps and old log lines to `docs/handoff-archive.md` as it grows), all in
   the same commit. The message explains the work. No `Co-Authored-By` trailer.
3. Claude may run the git commands this needs: `git status`, `git diff`, `git log`,
   `git add`, `git commit`. **Not** without asking: push, branch, merge, rebase, reset,
   checkout of other branches, amend of a commit already made in an earlier session,
   or anything that discards work.
4. Carry on to the next step after committing, unless the step needs a decision only
   the user can make. Then
   stop and say so in the log and the reply.
5. Keep steps small enough that a session dying mid-step loses little. Never leave
   uncommitted work across steps.
6. **New requests go into the log first.** When the user asks for several things at
   once, write each as its own unticked step in the handoff log (with a line on what
   "done" means) and commit that before starting, then do them one by one, a commit
   each. A new agent with no context must be able to carry on from the log alone.
7. **Build and test each step before committing it** (changed 2026-11-27: the user drives from a phone, so a ban on building was a blocker). Use `xcodebuild` on the workspace (scheme `Battlecruiser`, an iPhone Simulator destination) and the package's tests; the Simulator tools are fine too. Fix what breaks within the step. Each log line says what was built and tested, and what still needs a person (signed-in flows against production, how it looks and feels). Not without asking: changing build settings, signing, the deployment target, or `xcode-select`.

Why push and branch changes still need asking: see `docs/repo-layout.md`, *Workflow history*.

## Project overview

Battlecruiser is a native iOS app written in Swift and SwiftUI: the PubDB web client's features on the iPhone (docs/parity-plan.md). A map of pubs with a bottom sheet (list or pub panel), and tabs for Social, Lists and Me.

- Bundle target: `Battlecruiser` (application), scheme `Battlecruiser`
- Project: `Battlecruiser.xcodeproj`, opened through `Battlecruiser.xcworkspace`
- Deployment target: iOS 18.0 (lowered from 27.0 on 2026-10-16; newer APIs need `if #available`)
- Devices: iPhone only for now (`TARGETED_DEVICE_FAMILY = 1`); iPad support is planned later
- Swift language version in the project: 5.0
- License: see `LICENSE`

## Repository layout

Open `Battlecruiser.xcworkspace`. The app target (`Sources/App`) is wiring only; all code is
in modules of `BattlecruiserKit/` (one test target each, `Tests/<Module>Tests/`); `docs/`
holds the plans. What each module holds: `docs/repo-layout.md`.

## Modularisation (decision D24)

The app is modular from the outset. **Code lives in local Swift packages inside the workspace. The app target stays light.**

- New code goes in a module of the local package `BattlecruiserKit/` (at the repository's top level), which is part of `Battlecruiser.xcworkspace`. It never goes straight into the app target, unless it is app wiring: the `@main` entry point, composing modules together, assets and Info.plist settings.
- Each module has one clear job and declares its dependencies explicitly. Lower-level modules (models, networking, caching) must not import higher-level ones (features, UI).
- A module's API for other modules is `public`. Everything else stays `internal`.
- Each module gets its own test target in its package.
- **Local packages are our own code, so they are not "adding dependencies".** Creating or changing modules inside `BattlecruiserKit/` is normal work, done one piece at a time under the Workflow rules. Adding a **third-party** package still needs the user's explicit approval (decision D8: first-party only).
- The module layout is in `docs/parity-plan.md` ("Target architecture").

## Environment

- Building and running requires Xcode with the iOS 27 SDK. The command-line tools alone are not enough. If `xcodebuild` reports that it "requires Xcode", the active developer directory is wrong.
- Xcode project files are the source of truth for build settings. Do not change deployment target, bundle identifier, or signing settings unless asked.
- Do not hand-edit `project.pbxproj` unless necessary. Prefer adding files through Xcode or by placing them in folders the project already references, and check that they appear in the target.

## Working conventions

- Use SwiftUI for UI. Keep views small and composable; split a view into its own file once it stops being trivial.
- Accessibility is part of done: custom controls get a VoiceOver label (and a hint if tapping does something), layouts stack at accessibility text sizes (`dynamicTypeSize.isAccessibilitySize`), animations respect Reduce Motion, and colour never carries meaning alone. Where server text reads badly aloud, rephrase it for VoiceOver only (see `Spoken` in PubDetailFeature); the screen still shows the server's label.
- Keep `Sources/PrivacyInfo.xcprivacy` in step with the code, in the same change: it declares every required-reason API used anywhere in the binary (today file timestamps, in ResponseCache, and UserDefaults, for settings) and every kind of data sent off the device (today location, and with sign-in a user ID, email address and photos). Adding `UserDefaults`, sign-in, analytics or anything similar means updating it.
- Follow standard Swift API design guidelines: `UpperCamelCase` for types, `lowerCamelCase` for everything else, and clear argument labels.
- Prefer Swift's modern concurrency (`async`/`await`, `@MainActor` for UI state) over callbacks.
- Build to check that code compiles (Workflow rule 7).
- Keep changes minimal and focused on the request. Do not add third-party dependencies, packages or libraries without asking first. Local packages of our own code are expected (see Modularisation).
- Commit each step (Workflow). Do not push unless asked.

## Testing

- Use Swift Testing (`import Testing`). Add tests for new logic where practical.
- Module tests live in each local package's own test target. The app's `BattlecruiserTests` target (in `Tests/`, wired into the `Battlecruiser` scheme) is for app-level tests only.
- Fixtures are real production responses (see `docs/test-fixtures.md`). Test shapes and chosen cases, not exact numbers that drift.
- Run the tests for the modules a step touches before committing it (Workflow rule 7). Say in the log what passed and what still needs checking by hand.

## Things to avoid

- Do not remove the `#Preview` or `#Playground` blocks in `ContentView.swift` unless asked; they are used for quick iteration.
- Do not modify `xcuserdata/` files. They are per-user Xcode state and are ignored by git.
- Do not edit `LICENSE`.
