# Handoff log

The Battlecruiser work queue: rules, open steps and the latest log lines. The plan
behind it, and the Phase H table the step names come from (H0–H13), is in
[parity-plan.md](parity-plan.md#phase-h-picking-up-the-server-asks). Finished steps and
older log lines are in [handoff-archive.md](handoff-archive.md); move them there when this
file grows (keep about five log lines). Split out of parity-plan.md on 2026-11-28 (T1).

Decided with the user on 2026-11-27. **Any agent picking this up: read this file
first, then do the next unticked step** (CLAUDE.md Workflow). Each step is one commit
holding the code, its ticked box and a dated log line. The agent builds and tests each
step before committing (from 2026-11-27); each log line says what passed and what still
needs a person to check. If the last
log line says a step was started but not committed, check `git status` first.

**Roadmapped, not now:**
- **H1 (block a user) is an App Store blocker**, parked with the others: see
  [App Store blockers](parity-plan.md#app-store-blockers). The app isn't going to the App Store yet,
  so it waits until those are tackled together.
- **Replies to reviews.** Reply under a review, shown threaded on the pub's Reviews.
  **Blocked by notifications:** a reply is only useful if the reviewer hears about it,
  so it waits for notifications to work end to end (the reply kind in S15b's feed and
  push, which needs the Push Notifications capability: see App Store blockers). Needs
  a server ask for reply endpoints and a `replies` field on reviews. Added 2026-11-27.
- **An "Others" group** beside pubs and bars, for social clubs, oddities and kinds
  like them (asked 2026-11-28). A third `amenity` group in pubdb `src/lib/types.ts`
  and `/meta`, a third chip in the app's Type panel, and a choice of which kinds move.
  Best done with S18 (C below), since that reworks the same kind filter.

**Working order** (pub editing first, as asked):

**Asked 2026-11-29 (second batch), in priority order.** Bugs first, then the review
form, then feel. Server asks are S29–S32 in [server-asks.md](server-asks.md); pubdb is
on `main` again, but deploys still wait for the user's go-ahead (with a backup first).

- [x] **B3 · "Take me there" goes to the wrong Brixton.** Place suggestions from the
  search only offer places where we have pubs (near a pin from `/pins`), so "Brixton"
  is south London, never South Hams. App only. Done: searching Brixton in the
  Simulator offers only the London one, and tapping it goes there.
- [x] **B4 · Anyone can delete other people's reviews** (an admin sees Delete on every
  review). Nobody should, admins included. **S30** (server: `canRemove` and the
  `DELETE` only for the author). App: the menu reads "Delete my review". Done: S30 live,
  and Delete only on your own.
- [x] **B5 · A rename back to a former name loses the current one.** Oberon (formerly
  Graveney And Meadow, before that A Bar Too Far) renamed back to Graveney And Meadow:
  Oberon vanished from the history. Cause (pubdb `src/db/index.ts`
  `mergePreviousNames`): a `name` contribution only overrides the name; the old name is
  never added as a former name, and the scraped "Graveney And Meadow" stop is then
  dropped by `isTagEdit` as matching the current name. **S29** (server). Done: the
  timeline reads A Bar Too Far → Graveney And Meadow → Oberon → Graveney And Meadow
  (now), Oberon's end year blank unless known.
- [x] **B7 · The review form doesn't fit on an iPhone 13** (the score numbers need a
  scroll). Done: 1–10 fit on one screen at 390 pt wide, and stack at accessibility sizes.
- [x] **U31 · The review form says what's needed.** Post is greyed until a score is
  picked; the words field says "(optional)"; your own review has Delete beside Edit;
  dates read "2 days ago" (**S31**, server `createdAtLabel` relative while recent).
  Done: each seen in the Simulator (Delete and dates signed in, by a person).
- [x] **B6 · Swiping the photo carousel at half barely works.** The tap-vs-drag fix
  (a vertical drag no longer counts as a tap) also eats horizontal swipes. Done: a
  horizontal swipe at half pages the photos; a vertical one still moves the sheet and
  opens nothing.
- [x] **B8 · ~~Swiping half → full also scrolls the content~~** Not a bug: the
  sheet was already at full (a pub opened from a search opens at full), so the swipe
  scrolled the content as it should. See the B8 log line.
- [x] **U32 · Half → peek shrinks the photo into the thumbnail** instead of fading to a
  new layout (matched geometry between the panel's photo and the peek row's thumb).
  Done: recorded in the Simulator and looked at frame by frame; Reduce Motion fades.
- [x] **U33 · A "Reopened" badge** on a pub that went from closed to open in the last
  two months ("Reopened Nov 2026"), on cards and the panel header. **S32** (server says
  so, and the label). Done: S32 live and the badge on Graveney And Meadow.

- [x] **B9 · Search can't find a pub by a name a drinker gave it** (found 2026-11-29
  checking U33): "Graveney" finds nothing, "Oberon" finds Graveney and Meadow, because
  the server's search matches OSM's name. **S33** (server). Done: "Graveney" and
  "Meadow" find it (and "Oberon" still does, as a former name).

**Asked 2026-11-29 (third batch), in this order.** Server asks S34–S35 in
[server-asks.md](server-asks.md); pubdb deploys wait for the user's go-ahead (backup first).

- [x] **U35 · Fewer filters.** Remove the "Open now" pill (the list already puts open
  pubs first) and the "Only pubs we know the hours of" toggle in the Hours panel
  (`openNow` and `hasHours` leave `PubQuery`). App only. Done: neither shows, the
  package tests pass and the row is checked in the Simulator.
- [x] **B10 · The list acts like every pub is loaded.** Today the app asks for 200
  (`PubDBClient.defaultLimit`) and stops, so zoomed out over London it looks like
  there are only 200 pubs. **S34** (server: `offset` on `/pubs`; a paged request's
  `headerLabel` counts every match, "4,123 pubs · 136 open", not "200 of 4,123").
  App: sends `offset=0`, loads the next page as the last cards come into view, and the
  footer only says "that's the lot" at the real end. Done: in pubdb's tests, and once
  S34 is live, scrolling past 200 in the Simulator keeps going.
- [x] **U34 · Sort, apart from the filters.** A "Sort ▾" menu beside the filter pills:
  the default (open first, nearest), Latest open, Highest rated, Lowest rated,
  Cheapest, Most expensive, Distance. **S35** (server: `sortBy` keys `rating_desc`,
  `rating_asc`, `price_asc`, `price_desc`, and `meta.sorts` with key and label). App:
  `PubQuery.latestClose` becomes `sort: String?`, the menu is drawn from `meta.sorts`
  (a built-in list as the fallback), and "Latest closing first" leaves the Late panel.
  Done: each sort reorders the list in the Simulator once S35 is live.

**Roadmap from this batch (not now):**
- **An opening date to come.** Put in "reopens 3 December" for a pub; it shows on the
  pub and, later, notifies people nearby. Builds on S32; needs push.
- **Notifications for your pubs:** a pub you've been to closes, or reopens. Needs push
  (App Store blockers) and a server notification kind.
- **Add a pub.** No flow today for a brand-new pub. A server `POST /pubs` proposal
  (name, kind, position, address), held for review before it shows, and an "Add a pub"
  entry in the app (from the map's long-press or the end of an empty search).
- **Other venues** (widens the "Others" group above): live music venues and social
  clubs move out of pubs and bars into an "Other venues" group, with comedy clubs and
  similar. At the end of the list: "That's all the pubs. These venues are open too",
  drawn from that group rather than a button to search them, most useful when few
  pubs match. Needs the server's kind groups (S18 follow-up) and a list footer.


**Asked 2026-11-29, in this order:**

- [x] **T3 · Archive the handoff.** Finished steps and all but the last few log lines
  move word for word to `handoff-archive.md`. Done: this file holds the rules, open
  steps and about five log lines.
- [x] **B1 · Profile opens under the leaderboard.** Opening a profile from the
  leaderboard (and similar lists) shows the profile, then the leaderboard is pushed on
  top of it, so Back is needed to see the profile. Done: one tap shows the profile,
  checked in the Simulator from the Social tab's leaderboard card and the full page.
- U30 (below): deploy pubdb (the user's go-ahead, 2026-11-29: "do u30"), then check.
- H12a (below).

**Still open from the UX batches** (the finished ones are in the archive):

- [x] **U1 · Guinness price "when".** Adding a price has a When row, today by default;
  tapping it picks an earlier date (never the future). **Blocked on S23** (the server
  stamps every contribution with its own time and reads no date from the body), so it
  moves to after the UX build: step 16b.
- [x] **U20 · Times read as English.** "Garden closes at 2am", "Last orders at
  11:15pm", "Kicked out at 12:30am" rather than "02:00" in a labelled cell. Builds on
  U7's `ClockLabel`; everywhere a closing time is shown and read aloud.

- [x] **U30 · The edit panel, like the web's** (asked 2026-11-28: "kinda sucks"). The
  Fix panel's rows come in the same order as the web's edit panel (meta's `section` and
  `order`, as the web draws them; compare with pubdb's edit component), and the pub's
  reviews preview is hidden while the panel is open. Done: side by side with the web,
  the sections and rows match, and no reviews show under the panel, checked in the
  Simulator.

8. [x] **H12a** · the 🎲 random handle (S14) in the handle editor. The limits half of
   H12 waits (step 14).
9. [x] **UX build** · shipped via R1 (PR #20).

**After the UX build** (technical; the user sees little or no change). Asked
2026-11-29: "go through all of them apart from sources", sources last of all.

- [x] **R1 · Release the UX build.** PR #19 (feature → `develop`) auto-merges; then a
  PR `develop` → `main` ("Release 0.2.0, UX build"); merging it starts Deploy, which
  waits for the user's approval on `testflight` (they approve it). Then `main` back
  into `develop`, as #18 did. Don't push the feature branch while #19 is open.
  Done: the run is waiting for approval and the user is told.

- [x] **B2 · The grabber covers the About tab.** Found 2026-11-29 in the Simulator: with
  the pub panel at full, the sheet's grabber (`overlaysGrabber`) sits over the "About"
  tab label, so tapping About cycles the sheet instead. Done: About opens with one tap
  at every detent, and the grabber still drags.

10. [x] **H2** · the list from the server: `headerLabel`, `scopeLabel`, `counts`,
    `truncated`; delete `PubOrdering` and `openCount` (check S1 is live first).
11. [ ] **H3** · labels from the server (S7, live), one area per step (split 2026-11-29):
    - [x] **H3a** · `ratingLabel` and `addressLine` on every pub (cards, panel header).
    - [x] **H3b** · About: `osmFacts`, `contributorLabel`, `checkedAtLabel`,
      `lastScrapedAtLabel` (the footer and "everything else").
    - [x] **H3c** · dates on reviews, contributions and the timeline (`createdAtLabel`,
      `fieldLabel`, `spanLabel`/`fromLabel`/`untilLabel`).
    - [x] **H3d** · profile and coverage: `joinedAtLabel`, `percentLabel`.
    - [ ] **H3e** · hours: `hours.sourceLabel`; with **S27 + U20** (times as English).
12. [x] **H4** · price graph from `priceHistory` (`band`, `window`, `ticks`,
    `summaryLabel`, `change`).
14. [x] **H12b** · limits from meta (report note, avatar size, handle rules, page
    sizes; `Retry-After` on the photo 429).
15. [x] **H6** · conditional GETs for `/pubs/{id}` and `/meta`, keyed by account.
16. [x] **Server asks, built in pubdb then the app** (2026-11-29: pubdb's checkout is
    on the user's `feat/map-clusters`, so asked the user before touching it; H3e waits
    with S27) (a commit in each repo; pubdb's
    deploys wait for the user's go-ahead, batched, with a backup first):
    - [x] **S21** · status states in `/meta`; the app draws the chips from them and
      keeps `StatusStates` only as the fallback.
    - [x] **S22** · `garden_closes` as `kind: time`; drop `FixRow.weekHoursKey` and
      give `time` the shared `TimeStepPicker`.
    - [x] **S24** · `brand` labelled "Operator" with kind `operator`; delete
      `OperatorLabel` (PubDBModels) and `FixRow.operatorKey`, pick `OperatorEditor`
      by kind.
    - [x] **S23 + U1** · when a price was paid: `observedOn` on price writes; the When
      row on both price forms (Overview's report and `PriceEditor`).
    - [x] **S27 + U20** · times as English labels from the server; the app draws them
      (with H3's hours area).
17. [x] **H13** · ~~sources~~ Dropped 2026-11-29 at the user's request (licences are
    already on Me → About and under photos).

**Time pickers (H9, H10):** closing times are picked in **5-minute steps**. Every
time picker in the hours editor and the night forms uses the same shared control, so
the step lives in one place.

Done so far (details in the archive): X1, H0, H7, H8, H10, H9, U2–U19, U21–U29, H5, H11, S18, the S26 and S27 asks, T1, T2.

**Log** (newest last; one line per step: date, step, what changed, what wasn't verified;
older lines in the archive):

- 2026-11-28 · U17 app · Your own review (`canEdit`) has an Edit button under it (and
  "Edit my review" in its menu and VoiceOver actions) that swaps the row for
  `ReviewComposer` filled in, with Save and Cancel; Save sends `PATCH …/reviews/{id}`
  (`Endpoint.editReview`, `PubDBClient.editReview`, `PubWriteSource.changeReview`) with
  both keys, `body: null` clearing the words, plus `at` and the location like a new
  review. The answer's `pub` is swapped in as for a post. Rows read "11 Sept 2026 ·
  edited 2h ago" once changed. `Review` gains `canEdit`, `editedAt`, `editedLabel`
  (optional, so older servers still decode). New endpoint and decoding tests (from the
  spec; no live fixture yet); package tests pass, app builds. **Not checked in the
  Simulator:** production doesn't have S28 until pubdb is deployed, and it needs a
  signed-in session. **Needs a person:** after the deploy, edit a review signed in, and
  refresh the fixtures to carry the new fields. (U30 was already built, in `a8612c4`
  and pubdb `0d1c7a2`, and waits on the deploy.) **Next: H11** (history editing).
- 2026-11-28 · H11a · `TimelineStop` gains `contributionId`, `canRemove` and `hideValue`
  (S6, live on production: the 1127 fixtures carry them) and `removal`: `.delete` for
  your own drinker's stop, `.hide(value:)` for an OSM one, nil for the current name or
  someone else's. New decoding tests; PubDBModels tests pass. Nothing drawn yet.
  **Next: H11b.**
- 2026-11-28 · H11b · Fix mode ends on a History section (`HistoryFix`): the former
  names with Remove where `removal` allows (`FactWriter.remove` deletes the
  contribution; an OSM stop posts its `hideValue` as `previous_name_removed`, the key
  the spec names), and "Add a former name" from meta's `previous_name` parts
  (`PartsForm`: name, year, owner, sent as S5 JSON; the boxes clear once it went).
  `FactWriter.submit` now says whether a write went. **Built; package tests pass.**
  **Not checked in the Simulator:** it isn't signed in, so Fix mode can't be opened.
  **Needs a person:** add, then remove, a former name signed in; hide an OSM stop.
  **Next: H11c** (edit a stop).
- 2026-11-28 · H11c · A former name you added (`removal` is `.delete`) has Edit beside
  Remove: the add form opens in its place, filled in (`HistoryEdit.values`: name, the
  year from the end of the span, owner), with Save and Cancel. Save sends nothing when
  unchanged; otherwise it posts the new `previous_name`, then deletes the old row, as
  the web's `editStop`. New HistoryEditTests; package tests pass; app builds. **Not
  checked in the Simulator** (not signed in). **Needs a person:** edit a former name
  signed in. H11 is done. **Next: H12a** (the 🎲 random handle).
- 2026-11-29 · plan · New asks logged: T3 (archive this file), B1 (a profile opened from
  the leaderboard gets the leaderboard pushed over it), then U30 (deploy pubdb, the
  user's go-ahead) and H12a. Docs only. **Next: T3.**
- 2026-11-29 · T3 · Finished steps (T1–T2, U2–U19 done ones, U21–U29, S26, H5, U20's
  S27 ask, H11) and 37 log lines up to U17 app's start moved word for word to the archive;
  this file is 38 KB → 9 KB and keeps the rules, open steps and the last six log lines.
  Docs only, nothing to build. **Next: B1.**
- 2026-11-29 · B1 · Cause: the Social tab's stack mixed `NavigationLink(destination:)`
  ("See all", the boards) with value links (`ProfileLink`); opening a profile from a
  page pushed by a destination link made SwiftUI push that page again over the profile.
  Now every push there is a value: `SocialRoute` (notifications, latest, leaderboard,
  board) with one `navigationDestination` in `SocialScreen`. **Built and checked in the
  Simulator with AXe:** before, Leaderboard → @garden_otter showed the Leaderboard on
  top (Back read "@garden_otter"); after, the profile shows and stays, Back returns to
  the Leaderboard, and Latest updates → a name opens the profile too. Package tests
  pass. **Needs a person:** the notifications page signed in. **Next: U30** (deploy).
- 2026-11-29 · U30 · With the user's go-ahead ("do u30"): backup
  (`pubdb-2026-11-29-0350.sqlite.gz`, 5946 pubs, 96 reviews; the old `mapfile` pruning
  error again, harmless), the Pi pulled `5f76ddc`, 778 tests passed there, deployed.
  Production's `/meta` now has `details` in the web's order (name, amenity, status,
  brand, then hours, website…) and rating steps 1+ to 9+. That also puts S28 (edit a
  review, U17) live. No iOS change in this step (the app was built in `a8612c4`).
  **Not checked in the Simulator:** it isn't signed in, so Fix mode can't open.
  **Needs a person, signed in:** Fix mode side by side with the web; no review quote
  under it; edit a review (U17); refresh the fixtures with S28's fields. **Next: H12a.**
- 2026-11-29 · H12a · A 🎲 beside the handle field (`HandleEditor`) fills in a free,
  pub-shaped handle from `GET /usernames/random` (S14: `RandomHandle`,
  `Endpoint.randomUsername`, never cached; `SessionSource.randomUsername`,
  `SessionModel.randomHandle`, its failure in `message`). Save still sends it through
  `PATCH /me`, so a handle taken meanwhile shows the server's 409 reason. VoiceOver:
  "Random handle" with a hint. New endpoint and session tests; package tests pass; app
  builds. Production answers `{"username":"cheap_heron",…}`. **Not checked in the
  Simulator:** the editor needs a signed-in session. **Needs a person:** roll and save
  a handle signed in. **Next: UX build** (stop and tell the user).
- 2026-11-29 · UX build · At the user's request: `feature/ux-feedback-1127` pushed and
  the Deploy workflow started on it by hand (`gh workflow run deploy.yml`), still
  version 0.2.0 (fastlane takes the next TestFlight build number). **It failed at once:** the
  `testflight` environment only lets `main` deploy (run 46189144049). **Waiting on the
  user:** a release PR to `main` as for 0.2.0 (#17), or `feature/ux-feedback-1127`
  added to the environment's allowed branches. **Next: H2** once the build is out.
- 2026-11-29 · plan · The user set PR #19 to auto-merge and asked for the TestFlight
  release once it lands (R1), then all the technical steps but sources, sources last.
  Logged as R1, H2, H3, H4, H12b, H6 and the server asks S21, S22, S24, S23+U1,
  S27+U20. Docs only. **Next: R1** (waiting on #19's CI), then H2.
- 2026-11-29 · H2 · The list is drawn as the server sends it (S1, live): `PubList.summary`
  decodes `headerLabel`, `scopeLabel`, `counts`, `truncated`; `ResultsHeader` draws the
  two lines, the open part split off only to colour it green with a dot. `PubOrdering`
  (and its tests) and `openCount` are gone; the plain count and the old scope line stay
  only for a list from an older server or an old disk copy. **Built and checked in the
  Simulator:** central London reads "200 of 439 pubs · ● 377 open" / "In the area you
  are looking at" (before: "200 pubs · 200 open", counting only what came back). New
  decoding and split tests; package tests pass. **Needs a person:** nothing new to
  look at beyond the header. **Next: H3** (split into areas).
- 2026-11-29 · H3a · S7 is live (checked on Kings Arms: `ratingLabel`, `addressLine`,
  `osmFacts`, `contributorLabel`, `checkedAtLabel`, dates on reviews…), so H3 is split
  into H3a–H3e. `PubSummary` decodes `ratingLabel` and `addressLine`; `RatingText`
  draws the label (the old one-decimal format stays only for an older server) on
  cards and the panel header, and the header's address is `addressLine`. New fixture
  and score tests; package tests pass; app builds. Looks the same as before (the
  server's text matches what the app made). **Next: H3b.**
- 2026-11-29 · R1 · #19 merged into `develop`; release PR #20 (`develop` → `main`) merged
  at once (`main` has no required checks), and Deploy run 46192020410 is **waiting for
  the user's approval** on `testflight` (0.2.0, the next build number). Back-merge #21
  (`main` → `develop`) is set to auto-merge. Local commits since (the plan, H2, H3a) go
  in the next PR. **Next: H3b.**
- 2026-11-29 · H3b · `PubDetail` decodes `osmFacts` (new `OSMFact`), `contributorLabel`,
  `checkedAtLabel`, `lastScrapedAtLabel`. "Everything else we know" lists `osmFacts`
  (labelled keys, the server's links); the raw-tag list stays only for an older
  server. The About footer adds "Last verified 12 Jul 2025" (else "Last scraped …")
  and "Crowd-sourced by 3 people", as the web's footer. New fixture tests; package
  tests pass; app builds. **Not seen in the Simulator:** at full the grabber covers the
  About tab (logged as **B2**) and AXe's swipes moved the sheet, not the content.
  **Needs a person:** the About footer on a pub. **Next: B2**, then H3c.
- 2026-11-29 · B2 · `PanelTabBar` notices when it is pinned to the top of the sheet
  (`onGeometryChange` in `.scrollView` space) and then leaves 28 pt above its tabs for
  the grabber. **Built and checked in the Simulator with AXe:** at full, scrolled, the
  grabber is 170–206 and the tabs start at 207; one tap on About's middle opens it.
  That also showed H3b working: "Everything else we know (23)", "Last scraped 26 Aug
  2026", "Crowd-sourced by 0 people" (The Sherlock Holmes). **Server note:** with
  nobody behind a pub, `contributorLabel` should be null rather than "by 0 people";
  for a server step. **Needs a person:** the small shift as the bar pins. **Next: H3c.**
- 2026-11-29 · H3c · Reviews and contributions already drew the server's
  `createdAtLabel`/`editedLabel`/`fieldLabel`. Now `Review.ratingLabel` ("8/10") is
  drawn on review rows, and `TimelineStop.spanLabel` heads each stop ("since 1997 The
  Bedford (now)", "1988–1997 The Old Larrik"); the old from–until join stays for an
  older server. New timeline tests; package tests pass; app builds. **Needs a
  person:** a pub with a history, to see "since"/"until" read well. **Next: H3d.**
- 2026-11-29 · H3d · `Coverage` (and its areas) decode `percentLabel`, drawn on the
  coverage card ("29 / 5,946 · 0.49%"); profile review rows draw `ratingLabel`.
  `joinedAtLabel` isn't drawn: the web doesn't show it either. New fixture test;
  package tests pass; app builds. Looks as before. **Next: H3e** (hours, with S27).
- 2026-11-29 · H4 · `PriceHistory` decodes `band` (with ticks), `window` (with years),
  `summaryLabel` and `change` (all lossy). `PriceGraph` plots in that frame: y from the
  band with ruled £ ticks, x over the window with its years, the heading and the
  change ("▲ £0.20", red up, green down; the arrow carries it too); VoiceOver hears
  "4 reports since 1 Aug 2025, up £0.20, latest £7.30" (`Spoken.priceChange`). Without
  the frame, Charts' own scale as before. **Built and checked in the Simulator:** The
  Bedford's four reports in the £4–£8 band, 2025 and 2026 ruled. New fixture and
  spoken tests; package tests pass. **Next: H12b** (H3e waits on S27 in pubdb).
- 2026-11-29 · H12b · `Limits` decodes the rest of `/meta`'s limits (optional):
  `maxReportNote`, `maxAvatarBytes`, `username` (min, max, pattern) and the page sizes
  for feed, boards and notifications. The handle editor takes its length from
  `username` (passed down from Me; 2–22 before `/meta` loads) and won't save under the
  minimum; the pattern is left to the server, which tidies first. Feed, boards and
  notifications no longer send a `limit`, so the server's page size applies (the
  pubs list keeps the app's 200 on purpose). A 429 now says how long when it's over a
  minute ("… try tomorrow. Try again in 5 hours." for the photo limit). Not used: the
  report note (the app's report has no note) and `maxAvatarBytes` (the app sends a
  512 px JPEG, far below it). New tests; package tests pass; app builds. **Next: H6.**
- 2026-11-29 · H6 · `/pubs/{id}` and `/meta` revalidate (S9, live: both send weak
  ETags and answer 304, checked with curl). An `Endpoint` with `revalidates` sends
  `If-None-Match` only when the copy saved on disk under its `cacheKey` came from the
  same request (path and query less `at`) **and the same account** (the access token
  is part of the key, in memory only), so signing out or in asks in full. On a 304 the
  saved copy is the answer and its age resets; a 304 with nothing usable saved asks
  again in full. New RevalidationTests; package tests pass; app builds. **Not
  measured live:** the detail's body (and so its tag) changes with the clock's
  countdowns, so a 304 there mostly comes on a quick reopen; `/meta` gets one on most
  launches after the first. **Next:** the server asks (step 16), which wait on the
  user: pubdb is on their `feat/map-clusters`.
- 2026-11-29 · plan · Second batch logged in priority order: B3 (Brixton), B4 + S30
  (deleting others' reviews), B5 + S29 (rename history; cause found in pubdb's
  `mergePreviousNames`), B7, U31 + S31, B6, U32, U33 + S32, and four roadmap items
  (opening dates, notifications for your pubs, add a pub, other venues). Server asks
  S29–S32 written up. Docs only. **Next: B3.**
- 2026-11-29 · B3 · Place suggestions come from `MKLocalSearch` (after a 300 ms pause in
  the typing) instead of the completer, which gives no positions, and are kept only
  when `PubArea` covers them: ~1 km squares around every pin the map has loaded (a
  union, since a search narrows `/pins`), within ~2 km; Greater London before pins
  load. Picking one goes straight to the place found, with no second lookup. The
  "in the UK" subtitle check is gone. New PubAreaTests; PubsMap tests pass; app
  builds. **Checked in the Simulator with AXe:** "Brixton" offers only "Brixton,
  London", and tapping it shows Brixton, Stockwell and Herne Hill with 75 pubs.
  **Needs a person:** a few other names that exist twice (Richmond, Kingston).
  **Next: B4** (needs S30 in pubdb, then the go-ahead to deploy).
- 2026-11-29 · B4 · Built **S30** in pubdb (`ac1d39f` on `main`, not deployed):
  `mayRemoveReview` (author only, admins included; imported reviews can't be deleted
  through the API) for a review's `canRemove` and its `DELETE` (403 otherwise);
  contributions keep the admin rule. Spec updated; 779 bun tests pass. The app needs
  no change: it already draws "Delete my review" only off `canRemove`, which an admin
  got on every review. **Waiting on the user's go-ahead to deploy** (batched with S29,
  with a backup first). Box stays open until it's live. **Next: B5** (S29 in pubdb).
- 2026-11-29 · B5 · Built **S29** in pubdb (`a900e66` on `main`, not deployed): each real
  rename by a `name` contribution leaves the old name as an undated former stop
  (source `rename`, "a drinker", hideable by `hideValue` like an OSM stop), drawn as
  the newest spell before today; a spelling fix (`isTagEdit`) leaves none; the
  tag-edit filter on OSM's history now compares against OSM's name, so the scraped
  Graveney and Meadow spell stays. Spec updated; new db and timeline tests; 782 bun
  tests pass (no local `tsc`). The app needs no change (it draws `timeline[]`).
  **Waiting on the user's go-ahead to deploy S29 + S30** (backup first). After the
  deploy, Graveney And Meadow should read A Bar Too Far → Graveney and Meadow (until
  2025) → Oberon → Graveney And Meadow (now). **Next: B7.**
- 2026-11-29 · B7 · The scores were a horizontal scroll of ten 32 pt circles (~356 pt),
  wider than the form's 326 pt on an iPhone 13. New `ScorePicker`: the scores share
  the width (circles up to 36 pt, the tap target the full slot, 36 pt tall); at
  accessibility sizes, two rows of five. **Checked** by rendering it at 326 pt with
  `ImageRenderer` (throwaway test, not kept): one row, 1–10 all showing; two rows at
  AX2. PubDetailFeature tests pass; app builds. **Not seen in the app:** the form
  needs a signed-in session. **Needs a person:** open the review form on a phone.
  **Next: U31.**
- 2026-11-29 · U31 · Review form: Post (and Save) stays unselected and disabled until a
  score is picked (VoiceOver hint "Pick a score first."); the words field reads "A few
  words (optional): …". Your own review has a red Delete beside Edit (`ReviewRow`),
  asking first ("Delete your review?"), also a VoiceOver action; the menu's delete
  shares `ReviewsTab.delete`. Dates: built **S31** in pubdb (`7529d05`, not deployed):
  `PubDetail.reviews[].agoLabel` ("2 days ago", the date after a month, from the
  request's `at`, as feed and profile reviews have), the web draws it; the app decodes
  it (`Review.whenLabel`, the date from an older server). 783 bun tests and all
  package tests pass; app builds. **Not seen:** needs sign-in and the deploy. **Waiting
  on the go-ahead to deploy S29–S31** (backup first); box stays open until then.
  **Next: B6** (carousel swipe at half).
- 2026-11-29 · deploy S29–S31 · With the user's go-ahead ("feel free to deploy if it's
  tested"): backup `pubdb-2026-11-29-1459.sqlite.gz` (5946 pubs, 97 reviews; the old
  `mapfile` error again), pushed pubdb `main`, 783 tests passed on the Pi, deployed.
  Live, Graveney and Meadow showed Oberon twice: the derived rename stop plus the
  "Oberon | 2026" the user had added by hand after the rename. Fixed in pubdb
  `4b2b244` (a `previous_name` naming the old name written since the rename stands
  in for the derived stop; new test, 784 pass, on the Pi too) and redeployed. Live now:
  A Bar Too Far → Graveney and Meadow (until 2025, the user's) → Graveney and Meadow
  (2025–2026, OSM's edit date) → Oberon (2026) → Graveney and Meadow (since 2026).
  **Needs the user:** in Fix mode, Remove the OSM "Graveney and Meadow 2025–2026"
  stop (it repeats theirs). Reviews now carry `agoLabel`; `canRemove` is false on
  others' reviews. B4, B5, U31 ticked. **Server note:** "2026–2026" should read "2026".
  **Next: B6** (code built, being tested).
- 2026-11-29 · B6 · Below full, the sheet's drag was a high-priority SwiftUI
  `DragGesture` over all its content, so any 6 pt move, sideways too, went to the
  sheet and the photo strip couldn't scroll. Now `VerticalPan` (DesignSystem/Sheet, a
  `UIGestureRecognizerRepresentable` pan, iOS 18) only begins when the drag is more up
  or down than sideways; once it begins it cancels the touch for the buttons under
  it, as before. Off at full (the pull gesture is unchanged). **Checked in the
  Simulator with AXe:** The Sanctuary House at half, a sideways swipe pages to its
  second photo with the sheet still; a swipe up starting on Directions moves the
  sheet and doesn't open Directions; a still tap on Reviews at half opens it. Found
  **B8** (logged): half → full also scrolls the content, and the build before this
  change does the same. Package tests pass; app builds. **Needs a person:** the feel
  on a phone, especially near-diagonal swipes. **Next: B8**, then U32.
- 2026-11-29 · B8 · Not a bug. A recording frame by frame showed the sheet's top never
  moved: a pub opened from a search opens at **full**, so B6's "at half" checks and B8's
  swipe were at full, scrolling the content as they should. Redone at a real half
  (The Sanctuary House dragged down from full): a sideways swipe on the strip pages
  to the second photo with the sheet still at half; a swipe up from the strip takes
  the sheet to full with the content at its top. So B6 holds at half too. Docs only.
  **Next: U32.**
- 2026-11-29 · U32 · As the sheet settles at peek, `ShrinkingPhoto` (a copy of the
  first photo over the panel, invisible while open) starts exactly over the strip's
  first slot and shrinks into the peek bar's 52 pt thumbnail; the bar appears at once
  over the strip with its own photo's space left empty (`PubCard(hidesPhoto:)`,
  `PeekBar(hidesPhoto:)`), so only the photo moves. Going up, the bar gives way to the
  strip as the drag starts. Reduce Motion: no morph, the bar fades in as before. A
  first try that faded the bar in left the strip ghosting through; changed. **Checked
  in the Simulator** by recording half → peek → half on The Moon Under Water and
  reading the frames: the photo shrinks into place with nothing doubled. New
  ShrinkingPhotoTests; package tests pass; app builds. **Needs a person:** the feel on
  a phone, and a pub whose carousel was scrolled (the copy is always the first photo).
  **Next: U33** (needs S32 in pubdb first).
- 2026-11-29 · U33 · Built **S32** in pubdb (`e4d73b9`): `reopenedAt` from the status
  history (the first "open" after the last closed state; a listing error doesn't
  count), and `reopened { at, label: "Reopened Nov 2026" }` on summaries and details
  for 60 days, else null. Spec and contract updated; 787 tests pass. **Deployed** under
  the standing go-ahead: backup `pubdb-2026-11-29-1555.sqlite.gz`, 787 pass on the Pi.
  App: `PubSummary.reopened` (`Reopened`), `ReopenedBadge` (green capsule with an
  arrow, so it reads without colour) under the name on cards and the panel header.
  New fixture `pub-detail-graveney-1129` (live, documented in test-fixtures.md) and
  tests; package tests pass; app builds. **Checked in the Simulator:** the card and
  the panel show "Reopened Nov 2026", and VoiceOver reads it in the card's label.
  Found **B9** (search by a drinker's name). **Needs a person:** nothing more.
  **Next: B9** (S33 in pubdb).
- 2026-11-29 · B9 · Built **S33** in pubdb (`62ef575`): `q` also matches a pub's `name`
  contributions (normalised as the name is), so a pub a drinker renamed is found by
  its new name and OSM's. Spec updated; new test; 788 pass. **Deployed:** backup
  `pubdb-2026-11-29-1600.sqlite.gz`, 788 pass on the Pi. Live, "graveney" now returns
  Graveney Gin and Graveney and Meadow. No app change. **Next:** the batch is done;
  older open steps remain (U1, U20, H3e and the server asks S21–S24, S27; H13 last).
- 2026-11-29 · S21 · pubdb `6894e2b`: `/meta` gains `statuses [{ key, label, symbol, serving,
  permanent, listingError }]` in picker order (the web reads the same lists from
  source, so nothing to delete there). Spec and test; 789 pass; **deployed** (backup
  `pubdb-2026-11-29-1627.sqlite.gz`, 789 pass on the Pi). App: `Meta.statuses`
  (`StatusOption`); the Fix panel's chips come from `StatusState.states(from:)`, the
  web's seven kept only as `fallback`. New live fixture `meta-1129` and tests; package
  tests pass; app builds. **Not seen:** Fix mode needs sign-in; the chips look as before.
  **Next: S22** (a `time` kind).
- 2026-11-29 · S22 · pubdb `bdfb922`: `garden_closes` is `kind: time` (`FieldKind` gains
  `time`; spec and test; 790 pass; **deployed**, backup `pubdb-2026-11-29-1630`, 790 on
  the Pi; live meta says `time`). App: `FieldKind.time`; the Fix panel picks
  `SingleTimeEditor` (the shared 5-minute `TimeStepPicker`) for `time` and the week
  editor for `hours`, and `FixRow.weekHoursKey` is gone. `meta-1129` re-captured with
  S21+S22; new decoding test; package tests pass; app builds. **Not seen:** Fix mode
  needs sign-in. **Next: S24** (the operator field).
- 2026-11-29 · S24 · pubdb `166e3a2`: `brand` is labelled "Operator" (and `previous_name`'s
  `owner` part) with `kind: operator`; the web's picker is `OperatorPicker` and reads
  `/brands` as `{ brands }` (its chips never showed before); the unused
  `KNOWN_OPERATORS` is gone. Spec and test; 791 pass; web bundle builds; **deployed**
  (backup `pubdb-2026-11-29-1633`, 791 on the Pi; live meta says Operator/operator).
  App: `FieldKind.operator` picks `OperatorEditor`; `OperatorLabel`, its tests and
  `FixRow.operatorKey` are gone, so every editor is chosen by kind. `meta-1129`
  re-captured; `OperatorFieldTests`; package tests pass; app builds. **Not seen:** Fix
  mode needs sign-in; on the web, the operator chips (signed in). **Next: S23 + U1**
  (when a price was paid).
- 2026-11-29 · S23 + U1 · pubdb `4e897aa`: `guinness_price` takes `observedOn`
  (`YYYY-MM-DD`, `src/lib/observed.ts`); an earlier day dates the row at that day's
  midday UTC, as back-dated imports already are, so history and the chosen price follow
  it; today, or a phone's tomorrow (ahead of London), means now; future, over 90 days
  back, or a non-`datable` field is 400 on `observedOn`. Meta: `contributableFields[].datable`,
  `limits.maxObservedDays` (90). Spec and tests (unit and route); 795 pass; **deployed**
  (backup `pubdb-2026-11-29-1639`, 795 on the Pi). App: `ContributableField.datable`,
  `Limits.maxObservedDays`, `observedOn` through `Endpoint.contribute`, the client,
  `PubWriteSource.addFact` and `FactWriter`; `WhenRow` (a compact date picker, today
  back to the limit, never the future; `PaidDate` sends nothing for today) on both
  price forms (Overview's report and the Fix panel's `PriceEditor`), shown when the
  field is `datable`. `meta-1129` re-captured; new PaidDate, endpoint and meta tests;
  package tests pass; app builds. **Not seen:** both forms need sign-in. **Needs a
  person, signed in:** report a price for two days ago; the graph and "checked" date
  should say that day. **Next: S27 + U20** (times as English), with H3e.
- 2026-11-29 · S27 + U20 · pubdb `cc9aa40`: every clock time in a label reads as people say
  it (`src/lib/clock.ts`): `open.label` "Closes at 1am", `closesAtLabel` "1am", tonight
  "Last orders at 11:15pm" / "Kicked out at 12:30am", week cells "11:15pm", `doorSays`
  "noon–midnight" (`daySchedule` takes a formatter; other callers keep 24-hour), pins
  "Open till 2am", and a new `gardenClosesLabel` "Garden closes at 9:30pm". Machine
  values unchanged. 10 tests' expectations updated, a clock test added; spec examples
  and prose updated; 796 pass; web builds; **deployed** (backup `pubdb-2026-11-29-1645`,
  796 on the Pi; live: "Closes at 12:30am", "noon–12:30am"). App: draws the labels as
  sent (`ClockLabel.wrapped` leaves them alone); `TonightFacts` reads as sentences
  ("Last orders at **11:15pm**", "Kicked out at **12:30am**", the server's garden
  sentence; "Garden closes at 21:30" from an older server); `PubDetail.gardenClosesLabel`.
  `pub-detail-graveney-1129` re-captured; new test; package tests pass; app builds.
  **Not seen in the Simulator:** at this hour no pub nearby had tonight's reports.
  **Needs a person:** the Overview's Tonight lines on a pub with reports, in the evening.
  **Stopped here at the user's request.** **Next:** H3e (`hours.sourceLabel`, already
  sent by the server), then H13 (sources) last.
- 2026-11-29 · U35 · The "Open now" pill and the Hours panel's "Only pubs we know the
  hours of" toggle are gone; `openNow` and `hasHours` leave `PubQuery`, and "Open late"
  is always the first pill (the evening reordering went with Open now). Tests updated;
  package tests pass, app builds; checked in the Simulator (row starts Open late, Pubs,
  Hours; the Hours panel holds only the days). **Next: B10** (S34 in pubdb first).
- 2026-11-29 · B10 · **pubdb `713bff7` (S34, not deployed):** `offset` on `/pubs`,
  `truncated` means more follow this page, and a paged request's `headerLabel` counts
  the whole match ("439 pubs · 57 open"); spec and tests updated, `bun test` passes.
  **App:** every `/pubs` sends `offset` (only page 0 is cached for launch);
  `PubsModel.loadMore()` fetches the next 200 when the card 30 from the end appears
  (or the footer), with a spinner footer while more remain; a refresh asks for as many
  as are loaded so a deep list isn't cut back. Against a server without S34 (it lists
  `offset` in `ignored`) the page is dropped and the footer says "Showing the closest
  200…", as before; `offset` is never shown as an ignored filter. New paging tests;
  package tests pass, app builds; the old-server fallback checked in the Simulator
  against production. **Needs S34 deployed** (the user's go-ahead, backup first), then a
  person: scroll past 200 zoomed out over London. **Next: U34** (S35 in pubdb first).
- 2026-11-29 · U34 · **pubdb `9f148e6` (S35, not deployed):** `sortBy` adds `rating_desc`,
  `rating_asc`, `price_asc`, `price_desc` (unranked/unpriced pubs last either way, not
  grouped by open state, ties nearest first then by name; `scopeLabel` says "Near you")
  and `/meta` publishes `sorts [{ key, label }]` in menu order (`src/lib/sorts.ts`);
  spec, contract, filter, meta and list tests updated; 801 `bun test` pass and web
  bundle builds. **App:** `SortOption` and `Meta.sorts`; `PubQuery.latestClose` becomes
  `sort: String?` (excluded from `activeFilterCount` and `/pins`; `PinsModel` ignores
  sort-only changes); `FilterRow` opens with a `Sort ▾` `Menu` (`Picker`, sharing
  `pillSurface` with `PillStyle`, hairline-divided from the filter pills, VoiceOver
  label/value/hint) drawn from `meta.sorts` with `FilterOptions.fallbackSorts`, and
  Reset/Clear filters preserve the sort; "Latest closing first" leaves `LateFilterPanel`.
  New model, query, pins and label tests; package tests pass, app builds. **Checked in
  the Simulator with AXe** against production (without S35): the menu lists all seven
  sorts with a checkmark on the current one, `Latest open` and `Distance` highlight the
  pill and reorder the list live, picking a sort closes an open filter panel, and the
  Late panel no longer has the toggle. **Needs S34 + S35 deployed** (the user's
  go-ahead, backup first), then check Highest/Lowest rated and Cheapest/Most expensive
  live. **Next:** H3e (`hours.sourceLabel`), then H13 (sources) last.
- 2026-11-29 · deploy S34–S35 · With the user's go-ahead: backup
  `pubdb-2026-11-29-1914.sqlite.gz` (5946 pubs, 97 reviews, 4990 contributions; same
  harmless macOS `mapfile` pruning error), pushed pubdb `main` (`9f148e6`), 801 tests
  passed on the Pi, deployed (`GET /api/v1/meta -> 200`). Checked live and in the
  Simulator with AXe: central London now reads "439 pubs · ● 326 open" (paging header,
  S34; three live pages verified across `offset=0/200/400`), `meta.sorts` returns all
  seven sorts, and Highest rated, Lowest rated, Cheapest and Most expensive all reorder
  the list live with no ignored-filter note. `meta-1129` fixture re-captured with
  `sorts` and checked in `MetaDecodingTests`. **Needs a person:** scroll past 200 in
  the list on a phone to check paging feel. **Next:** H3e (`hours.sourceLabel`);
  checking with the user whether to drop H13 (sources).
- 2026-11-29 · H13 · Dropped at the user's request (don't care about non-user source
  licence tags in the per-pub footer; Me → About and photo credits already cover them).
  Also ticked finished parent items 9 and 16. Docs only. **Next:** H3e
  (`hours.sourceLabel`), the only unticked item left in the active queue.
