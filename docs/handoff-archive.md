# Handoff archive

Finished steps and older log lines from [handoff.md](handoff.md), word for word. Nothing here is open.

## Finished steps

1. [x] **X1 · Sheet bug.** Searching with the sheet at peek raises the sheet to full,
   but its content stays hidden as if still at peek. The results must show at the new
   detent. (`DesignSystem/Sheet`, `PubsFeature/Search`.)
2. [x] **H0** · fixtures and decoding tests for the new fields (all optional).
3. [x] **H7** · writes use what comes back. The plumbing every editor below sits on.
4. [x] **H8** · Fix-panel editors from `editable` and meta (`section`, `order`,
   `placeholder`, `maxLength`, `status`, `weekday`, `parts`). Likely two or three steps:
   (a) models and the panel's layout by `section`/`order`; (b) the simple kinds;
   (c) `status`, `weekday` and `parts`.
5. [x] **H10** · hours editor. See "Time pickers" below.
6. [x] **H9** · night forms (last orders, kicked out, garden). **Not the web's form**,
   which the user finds a poor experience: build them as the hours editor's
   sibling, the same day rows and the same picker, but with a closing time only (no
   open time). The night comes from `session`; post `{ at }`.
- [x] **U2 · List keeps its place.** Scroll the results, open a pub, go back: the list
  is where it was.
- **U3 · Owner → Operator.** Renamed everywhere the user sees it. The editor lists
  the known operators with counts ("Wetherspoons (132)", "Young's (52)"), most first;
  typing filters them, and if nothing matches, what was typed (trailing spaces
  stripped) can be saved as a new one. The `brand` field's label ("Owner") comes from
  `/meta`, and `/brands` already lists names with counts. Three steps:
  - [x] **U3a** · `Brand` model, `GET /brands` in the client, fixture and tests.
  - [x] **U3b** · `OperatorEditor` in the Fix panel for the `brand` field, fed by
    `/brands` through `PubWriteSource`.
  - [x] **U3c** · the label: server ask S24 (`brand` labelled "Operator" with its own
    kind), and the app says "Operator" until it lands.
- [x] **U4 · Sheet spacing.** The gap between the filters and the sheet matches the gap
  between the search box and the filters.
- [x] **U5 · Score words.** Wherever a 1–10 review score is picked (and shown beside it
  while picking), it has its word: 1 actual shithole (and not in a good way), 2 awful,
  3 bad, 4 poor, 5 meh, 6 fair, 7 good, 8 great, 9 superb, 10 le epic. Read aloud too.
- [x] **U6 · Keyboard closes.** After searching, tapping a pub (in the list or on the
  map) or anywhere outside the box closes the keyboard.
- [x] **U7 · Kicked out says 26:00.** Night times past midnight show as clock times
  (02:00), wherever they're shown, not the server's 24h+ form.
- [x] **U8 · Clearing a search refreshes the map.** Tapping X on the search drops the
  old result dots and shows the map's normal dots again.
- [x] **U9 · Irish pub is a type, not an amenity.** (Widened 2026-11-28.) Today the
  server keeps `irish_pub` as a feature and also folds it into the type label
  ("Irish pub", kind `pub`). The user wants it a type only, and **no hiding rule in the
  app**. That is server work: S25 (a venue kind, the feature retired, its data moved).
  The app draws kinds from `/meta`, so it needs no change. Blocked on S25.
- [x] **U10 · Levels say whose.** The levels text says "your" on your own card and
  "their" on someone else's profile.
- [x] **U11 · XP on other profiles.** (Covered by U21: the profile already showed it.) Someone else's profile shows their XP, as yours does.
- [x] **U21 · Leaderboard is XP-forward.** XP is the number each row leads with and
  what it ranks by (today it ranks on `total`, contributions plus reviews). Server:
  rank `/leaderboard` by `xp`; app: XP shown first, the counts after. Replaces L3.

## Log (oldest first)

- 2026-11-27 · plan · This section added; Leaderboard row layout fixed beforehand
  (`Social/LeaderboardRow.swift`).
- 2026-11-27 · X1 · Cause: the keyboard's height went into the sheet's bottom inset, so
  at peek the sheet grew to the keyboard while its content stayed hidden (detent still
  `.peek`). `BottomSheet` now ignores the keyboard and scrolling dismisses it; typing a
  search raises the sheet to `.full`. Not built. Check: search from peek, half and an
  open pub; results show above the keyboard; scrolling hides the keyboard.
- 2026-11-27 · H0 · Fresh `-1127` fixtures beside the old ones (docs/test-fixtures.md) and
  `ServerAsksFixtureTests`, which decodes them with today's models. New fields are
  modelled by the step that uses them, not here. `/me` and `/me/blocks` not captured
  (need sign-in). Not run. Check: PubDBModelsTests pass.
- 2026-11-27 · H7 · `WriteResult.pub` (decoded leniently); contribution and review POSTs
  send `at`/`lat`/`lon` (`PanelContext.location`, from the root); `PubDetailModel.apply`
  shows the returned pub, falling back to `refresh()` when absent (removals, 202s). The
  disk copy of the pub isn't updated by a write (next GET does it). `entry` not modelled:
  the pub already holds it. Not built or run. Check: add a fact and a review signed in;
  the panel updates with one request; WriteEndpointTests and ServerAsksFixtureTests pass.
- 2026-11-27 · H8a · Models only: `FieldKind.weekday` (unknown kinds are now meant to
  get a text editor, per the spec; the UI change is H8b), `ContributableField.section`,
  `order`, `placeholder`, `maxLength`, `parts` (`FieldSection`, `FieldPart`),
  `PubDetail.editable` (`EditableValue`) and `session` (`NightSession`). All optional.
  Not built or run. Check: PubDBModelsTests pass. **Next: H8b**, the Fix panel laid out
  from `section`/`order` and prefilled from `editable`; read `PubDetailFeature/Writes`
  and the Fix-mode views first.
- 2026-11-27 · H8b · iOS had no Fix mode, so this adds it read-only: a Fix/Done round
  button (signed in, once the detail has loaded) swaps the tabs for `FixPanel`, laid
  out by `FixLayout` (`PubDetailFeature/Writes/Fix/`) from meta's `section`/`order`,
  each row showing `editable[key].display`. Unknown sections go last, under their key;
  fields with no section go in Details. History is left out (it's H11, on the
  timeline). Leaving the pub or signing out ends Fix mode. **Design call for the
  user:** the web keeps Name/Type/Status/Owner under the title and the rest inside the
  tabs; on the phone the whole Fix panel replaces the tabs instead. Not built or run.
  Check: Fix and Done on a signed-in pub, sections in order (Details, What's there,
  Tonight, Listing), current values shown; FixLayoutTests pass. **Next: H8c**, editors
  for `tri`, `text`, `url`, `phone`, `price`, `amenity` and unknown kinds (text), one
  file each, sending through `FactWriter`, prefilled from `editable[key].value`, with
  `placeholder` and `maxLength`. Then **H8d**: `status`, `weekday` and `parts`. `hours`
  and `night` rows stay read-only until H10 and H9.
- 2026-11-27 · H8c · Editors by kind in `Writes/Fix/Editors/`, chosen in `FixRow` by
  `kind` only: `TriEditor` (Yes / No / Not sure), `TextValueEditor` (`text`, `url`,
  `phone` and unknown kinds; prefilled from `editable[key].value`, `placeholder`,
  capped at `maxLength`, Save only once it differs), `PriceEditor` (£, the field's own
  `min`/`max`, "Report" when it corroborates) and `AmenityEditor` (meta's venue kinds,
  note read as a hint). All send through `FactWriter`; a saved value comes back in the
  pub and resets the box. `status`, `weekday`, `hours` and `night` show the current
  value read only. The Overview's old price report and feature answers are untouched.
  Not built or run. Check: rename a pub, set a website and phone (keyboards), answer a
  feature, change the type, report a price out of range then in range; the box shows
  the new value after saving; FixLayoutTests pass. **Next: H8d**, `status` (state chips
  plus `parts`: year and what it became, sent as a JSON object) and `weekday` (meta's
  `weekdays` as chips).
- 2026-11-27 · H8d (part) · `WeekdayEditor`: meta's `weekdays` as chips, sending the
  short form ("Tue"). Not built or run. Check: set a quiz night day and karaoke night
  day in Fix mode. **Stopped for a decision on `status`:** meta doesn't publish the list
  of states (`open`, `temporarily_closed`, `closed`, `demolished`, `converted`,
  `duplicate`, `broken`); the spec only names them in prose, and says more will be
  added. Either (1) a new server ask, S21, for `meta.statuses` (`key`, `label`,
  `symbol`, `serving`, `permanent`, plus whether it's a listing error), or (2) copy the
  web's seven states and labels into the app for now. The rest of the status editor
  (the `year` and `became` parts, sent as a JSON object, and only once the pub isn't
  serving) doesn't depend on which.
- 2026-11-27 · S21 · User chose both: ask the server for `meta.statuses` (S21 in
  server-asks.md, roadmapped above as step 15) and copy the web's seven states for now.
  Docs only. **Next: finish H8d** with the copied list.
- 2026-11-27 · H8d · `StatusEditor`: "Still there?" and "Listing problem" chips from
  `StatusStates` (the web's seven, copied until S21), the pub's `status.key` picked;
  a tap sends the state. Once it isn't serving (and isn't a listing error), meta's
  other `parts` (year, what it became) are asked for and sent as one JSON object
  (`StructuredValue`, year as a number, empty optional parts null). No parts from the
  server, no form. H8 done: every kind but `hours`, `night` (H10, H9) and
  `previous_name` (history, H11) has an editor. Not built or run. Check: mark a pub
  closed, add "2019" and "flats", and see the panel's status update; StructuredValueTests
  pass. **Next: H10**, the hours editor (read "Time pickers" above and the web's
  `panel/HoursEditor.tsx` first).
- 2026-11-27 · build · Agents now build and test (CLAUDE.md). Xcode's at
  `/Applications/Xcode.app` but `xcode-select` points at the command-line tools, so
  commands run with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` (the
  system setting is left alone). Commands: from the repo, `xcodebuild -workspace
  Battlecruiser.xcworkspace -scheme Battlecruiser -destination 'platform=iOS
  Simulator,name=iPhone 18 Pro' build`; from `BattlecruiserKit/`, `xcodebuild -scheme
  BattlecruiserKit-Package -destination <same> test` (the per-module schemes have no
  test action). H8a–H8d checked: **the app builds and all 253 package tests pass**,
  including FixLayoutTests and StructuredValueTests. Still unchecked by hand: Fix mode
  on a signed-in pub against production. Order reordered for the UX test build (above).
  **Next: H10.**
- 2026-11-27 · H10 · Hours editor. `WeekRow` gains `state` (`DayState`) and `sessions`
  (`HoursSession`), both optional. In Fix mode the opening-hours row lists the week
  (`doorSays`) with Edit, which opens `HoursEditorSheet`: a row a day with Open /
  Closed / Don't know, every session's open and close on the shared `TimeStepPicker`
  (`Writes/Time/`, 5-minute steps, hour and minute wheels, an off-step server time kept),
  "Late" for no fixed close, add/remove a session, and "Same every day". Save sends
  `{ "days": [...] }` (`WeekHours.value`) through `FactWriter`; a `400` shows the
  server's message as a toast. `garden_closes` is also `kind: hours` but a single time,
  so the week editor is picked **by key** for now (`FixRow.weekHoursKey`) and garden
  keeps a text box; server ask S22 asks for a `time` kind. **Built; all package tests
  pass** (new WeekHoursTests and a fixture check). Not checked by hand: it needs a
  signed-in account. Check: edit a pub's hours, a split shift, a late close, Same every
  day, and that the panel's week updates after Save. **Next: H9**, night forms, as the
  hours editor's sibling with `TimeStepPicker`.
- 2026-11-27 · H9 · Night forms. `night` rows (last orders, kicked out) open
  `NightFormSheet`: "It just happened" for tonight (`session`), sending `{ "at": <now> }`,
  then a row per night starting from tonight, each a closing time on `TimeStepPicker`
  and Report, sending `"Thu 23:15"` (meta's short weekday for the night the session
  started; the spec's string form for a picked night). No 06:00 maths on the device.
  `garden_closes` (single time) gets `SingleTimeEditor` on the same picker; a non-time
  value such as "With the pub" is shown above it. The web's form was not copied.
  **Built; all package tests pass** (new NightReportTests). Not checked by hand (needs
  sign-in). Check: report last orders "just now" and for another night, kicked out
  past midnight, and a garden time. **Next: H11**, history editing (`timeline[]`'s
  `contributionId`/`canRemove`/`hideValue`; read the web's `panel/History.tsx` first).
- 2026-11-27 · TestFlight · The user asked for a TestFlight build of H0–H10 (H11 and
  the 🎲 handle wait). The Release archive builds and signs (`xcodebuild ... -configuration
  Release -destination 'generic/platform=iOS' -allowProvisioningUpdates archive`), and is
  in Xcode's Organizer (Archives, 27 Nov 15:08). **Upload failed:** "App Store Connect
  access for FMN472KPDF is required", so Xcode has no Apple account with App Store
  Connect access for that team. The upload waits for the user: a paid Developer Program
  team signed in under Xcode → Settings → Accounts, and an app record for
  `wtf.outerlimits.BattlecruiserZach` in App Store Connect. Or an App Store Connect API
  key (`.p8`, key id, issuer id), which lets an agent upload with `-exportArchive
  -authenticationKeyPath`. Export options used: `app-store-connect`, `upload`, automatic
  signing, `manageAppVersionAndBuildNumber`. Build number in the project is still 1.
- 2026-11-27 · release · The user asked for a proper release instead (git-flow,
  docs/branching-and-release.md). `feature/web-parity` went into `develop` as #16
  (squash, CI green); `release/0.2.0` sets `MARKETING_VERSION` 0.2.0 and adds
  `docs/release-notes.md`. Its merge into `main` runs the Deploy workflow to TestFlight
  (paid team `CT75TQXWJP`, `wtf.outerlimits.Battlecruiser`, from the CI secrets). After
  this, new work goes on a new `feature/*` branch from `develop`. **Next: H11.**
- 2026-11-27 · feedback · The user asked for U1–U4 (above, before H11) and put review
  replies on the roadmap, blocked by notifications. Docs only. Making a feature branch
  was refused by the permission check, so these commits sit on local `develop`
  (unpushed); move them to a `feature/*` branch before a PR. **Next: U1.**
- 2026-11-27 · U1 · Blocked: the spec says a contribution's time is the server's and no
  date is read from the body, so the app can't backdate a price without the server.
  Asked as S23 (`observedOn`, server-asks.md); U1 moved to step 16b. Docs only.
  **Next: U2.**
- 2026-11-27 · U2 · The results list was rebuilt from the top each time the pub panel
  left the sheet. `ResultsList` now binds `.scrollPosition(id:)` (anchor top) to
  `PubsMapScreen.listScrolledID`, which outlives the panel; a new query clears it.
  **Built; all package tests pass.** Not checked by hand: scroll down at full, open a
  pub, go back (and at half: the list shows where it was, scrolling waits for full).
  **Next: U3.**
- 2026-11-27 · U3a · Split U3 into a–c (above). `Brand`/`BrandList` (PubDBModels/Meta),
  `Endpoint.brands` and `PubDBClient.brands()`, fixture `brands-1127.json`,
  BrandDecodingTests and BrandsEndpointTests. **Next: U3b.**
- 2026-11-27 · U3b · `OperatorEditor` (`Writes/Fix/Editors/`): a box prefilled with the
  current operator; while it has focus, rows below list `/brands` as "Wetherspoon (109)",
  biggest first, filtered as you type (case and accents ignored, `OperatorMatches`, up
  to 8); a tap saves that name. A name not in the list gets "Use “…”" (and Return),
  saving the trimmed text. Picked by key in `FixRow` (`operatorKey`, like
  `weekHoursKey`) until S24. `PubWriteSource` gains `brands()`. **Built; all package
  tests pass** (new OperatorMatchesTests). Not checked by hand (needs sign-in): pick
  an operator, filter, save a new one with trailing spaces. **Next: U3c.**
- 2026-11-27 · U3c · "Owner" now reads "Operator": `OperatorLabel` swaps that exact
  label on decode for `brand` and `previous_name`'s `owner` part, so it switches itself
  off once the server relabels. Asked as S24 (label and an `operator` kind; also the
  web's picker bug); cleanup roadmapped with step 16. **Built; all package tests pass**
  (new OperatorLabelTests). The web still says "Owner" until S24. **Next: U4.**
- 2026-11-27 · U4 · At full the sheet stopped `Metrics.xl` (24) below the filters; the
  search box and filters are `Metrics.s` (8) apart, so the sheet now uses `Metrics.s`
  too (`PubsMapScreen+Sheet.swift`). **Built; all package tests pass.** Not checked by
  eye: raise the sheet to full and compare the two gaps; check the grabber is still
  easy to catch without hitting a filter pill. UX feedback done but U1 (waits on S23).
  **Next: H11.**
- 2026-11-27 · branch · With the user's go-ahead, the commits above moved off `develop`
  onto `feature/ux-feedback-1127`, which is pushed; `develop` is back at origin. Keep
  committing there. **Next: H11.**
- 2026-11-27 · feedback · Second batch of UX notes written up as U5–U18 (above,
  before H11). Docs only. **Next: U5.**
- 2026-11-27 · U5 · `ScoreWord` (`PubDetailFeature/Writes`) gives each score its word
  (1 "Actual shithole (and not in a good way)" … 10 "Le epic"); `ReviewComposer` shows
  the picked score's word under the chips ("Pick a score" before) and VoiceOver reads
  "7 out of 10, Good". **Package tests pass** (new ScoreWordTests). Not checked by eye:
  the word line under the chips. **Next: U6.**
- 2026-11-27 · U6 · The keyboard closes on any tap on the map (dot, pin or empty),
  when the person starts moving the map, and on tapping a result row (`Keyboard.dismiss`
  in DesignSystem; `window.endEditing` in the map coordinator). Scrolling the list
  already closed it (X1). **Package tests pass.** Not checked by hand: search, then tap
  a row, a dot, empty map. **Next: U7.**
- 2026-11-27 · U7 · The server writes times past midnight as "26:00" on purpose; the
  app now shows them as clock times ("02:00") via `ClockLabel.wrapped`
  (PubDetailFeature): tonight's facts, the week table (door, bell, out), what VoiceOver
  reads, and Fix-mode current values. Sorting and what's sent are untouched.
  **Package tests pass** (new ClockLabelTests; SpokenTests updated). Not checked by eye:
  a pub kicked out after midnight. **Next: U8.**
- 2026-11-28 · U8 · Cause: the client keeps an ETag per URL, so clearing a search went
  back to the unfiltered `/pins` URL, got a `304`, and the map kept the search's dots.
  `PinsModel` now remembers which query its pins came from and asks in full
  (`ifChanged: false`, new on `PinsSource`, `pins(matching:ifChanged:)` and
  `sendConditional`) when that differs; the minute refresh stays conditional.
  **App builds; package tests pass** (new PinsModelTests case). Not checked by hand:
  search, tap X, the normal dots come back. **Next: U9.**
- 2026-11-28 · feedback · The user widened U9 (Irish pub a type only; server ask S25 to
  follow in that step) and added U19 (latest-close filter) and U20 (times in English).
  Docs only. U9's code is in the tree, uncommitted. **Next: U9.**
- 2026-11-28 · U9 · A first try hid a feature whose label matched the type; the user
  turned it down (no hiding rule, make it a type), so it was dropped uncommitted.
  Asked as S25 (server-asks.md); the app needs nothing once it lands. Docs only.
  **Next: U10**, unless the user wants S25 done in pubdb first.
- 2026-11-28 · U9 · S25 done in pubdb (`3efde71`) and deployed with the user's go-ahead,
  after a backup (`deploy/backup.sh`): Irish pub is a venue kind, the feature is gone
  from `/meta`, and 20 pubs moved over. Checked against production: `/meta`'s kinds
  list `irish_pub`, the Mayfair Tavern reads "Irish pub" with only pool and darts
  as features. No iOS code change: kinds and their chips come from `/meta`. The
  iOS fixtures still hold the old feature (real responses from 1127; left as is).
  The user's own levels.ts line went in as pubdb `b36f2ef`. **Next: U10.**
