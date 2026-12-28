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

**Open steps** (asked for 2026-12-26, branch `feature/app-icons`):

- [x] **I1 · Centre the ring stains.** The pint-ring versions of the three icons have the ring
  way off to one side. Done: on each, the ring sits in the middle with a slight offset.
  Artwork and its story: Nextcloud `projects/pubdb/battlecruiser-logos/` (README there).
- [x] **I2 · New app icon and an icon picker.** Plain Broadside becomes the app's icon. Me gets
  an "App icon" picker with it and the other five (The Sketch, Bow On, and a ring version of
  each), all free to choose for now; unlocking some may come later. Done: picking one
  changes the Home Screen icon, the current one is marked, and it works with VoiceOver and
  large text.
- [x] **I3 · Bow On default and pint cleanup.** Make Bow On the default app icon (Broadside
  moves to an alternate), straighten Bow On's pint glass sides, drop the three dot bubbles,
  nudge it a touch lower, and add slightly richer printed texture; leave the other icons as
  they are. Done: Bow On is primary in the asset catalog and picker, artwork synced to
  Nextcloud, tests and app build pass.
- [ ] **T1 · TestFlight on Zach's own account.** Builds go to Dylan's team (`CT75TQXWJP`) today.
  Zach wants them on Outer Limits Computers Limited (`46VLMN4R78`), so mates can install the
  app and get updates. Done: a build from that team is in TestFlight with a link to share,
  and there's a repeatable way to push the next one. Needs Zach for the App Store Connect
  steps.
- [x] **U36 · Signed-out actions & sign-in prompt.** Keep `+ Add a photo`, `Save`, `Been here`,
  `Fix`, feature answers, and review/like buttons visible when signed out; tapping any of them
  opens an inline sign-in prompt sheet instead of hiding buttons or sending users to Me. Done:
  all edit/action buttons stay visible when signed out, prompt sign-in on tap, and package
  tests + app build pass.
- [x] **U37 · Opening hours redesign.** Replace the raw grid with a clean card collapsed to
  Today by default (tap to expand the full week), continuous row highlight on today, and no
  empty Bell/Out columns when there is no night-report data (only show Bell/Out subtly where
  data exists). Done: collapsed Today summary, clean full-week expansion, VoiceOver and large
  text verified.
- [x] **U38 · Overview review CTA & signed-out Reviews prompt.** Add an inviting "Rate or
  review" button on Overview that opens the full Reviews panel, and replace the signed-out
  grey text on Reviews with an actionable sign-in/review button. Done: Overview opens Reviews,
  Reviews prompts sign-in cleanly when signed out.
- [x] **U39 · Guinness card redesign & freshness colours.** Never grey out the Guinness card,
  colour `"n x ago"` green within the last month and orange over 8 months old, make adding or
  updating a Guinness price quick right from the card, and show a compact "Add the price of a
  Guinness" card when unpriced (prompting sign-in if signed out). Done: freshness helper unit
  tested, card never dimmed, inline add/update works.
- [x] **T2 · TestFlight build (same marketing version).** Upload a fresh `0.2.0` build via
  `scripts/testflight.sh` (incrementing build number only, keeping `MARKETING_VERSION = 0.2.0`
  so external testers don't wait for a new Beta App Review). Done: upload succeeds.

**Map sheet polish** (2026-12-28, `fix/ui-polish-pass`)

- [ ] **U40 · Floating navigation.** Lower the pill and reserve its full height and gaps at peek and at the end of scrolling.
- [ ] **U41 · Pub transition.** Follow the sheet through drags and snaps in both directions with one visible photo and one title. Keep the open strip swipeable.
- [ ] **U42 · Peek card.** Fit the thumbnail, name, price, hours, area or operator, rating and a few features above the pill.

**Roadmapped, not now:**
- **H1 (block a user) is an App Store blocker**, parked with the others: see
  [App Store blockers](parity-plan.md#app-store-blockers). The app isn't going to the App Store yet,
  so it waits until those are tackled together.
- **Social as one feed.** The Social tab is a disparate list of lists today (latest updates,
  leaderboard, boards, notifications). It should be more of a feed: one stream to scroll,
  with the boards and leaderboard worked into it or a tap away. Needs a design pass first,
  and perhaps server work on `/feed`. Added 2026-12-26.
- **Replies to reviews.** Reply under a review, shown threaded on the pub's Reviews.
  **Blocked by notifications:** a reply is only useful if the reviewer hears about it,
  so it waits for notifications to work end to end (the reply kind in S15b's feed and
  push, which needs the Push Notifications capability: see App Store blockers). Needs
  a server ask for reply endpoints and a `replies` field on reviews. Added 2026-11-27.
- **An opening date to come.** Put in "reopens 3 December" for a pub; it shows on the
  pub and, later, notifies people nearby. Builds on S32; needs push.
- **Notifications for your pubs:** a pub you've been to closes, or reopens. Needs push
  (App Store blockers) and a server notification kind.
- **Add a pub.** No flow today for a brand-new pub. A server `POST /pubs` proposal
  (name, kind, position, address), held for review before it shows, and an "Add a pub"
  entry in the app (from the map's long-press or the end of an empty search).
- **Other venues** (widens the "Others" group): live music venues and social
  clubs move out of pubs and bars into an "Other venues" group, with comedy clubs and
  similar. At the end of the list: "That's all the pubs. These venues are open too",
  drawn from that group rather than a button to search them, most useful when few
  pubs match. Needs the server's kind groups (S18 follow-up) and a list footer.

**Time pickers (H9, H10):** closing times are picked in **5-minute steps**. Every
time picker in the hours editor and the night forms uses the same shared control, so
the step lives in one place.

Done so far (details in [handoff-archive.md](handoff-archive.md)): X1, T1–T3, R1,
B1–B10, U1–U35, H0, H2–H12 (H3e and H13 dropped), S18, S21–S24, S27–S35.

**Log** (newest last; one line per step: date, step, what changed, what wasn't verified;
older lines in the archive):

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
- 2026-11-29 · cleanup · Dropped H3e (`hours.sourceLabel`) at the user's request;
  documented the small server nits (`contributorLabel` with 0 contributors, single-year
  timeline span, retired feature key in feed) in `docs/server-asks.md`; updated
  `docs/release-notes.md` for 0.2.0 UX build 3 (version kept at 0.2.0); archived all
  finished steps and older log lines into `docs/handoff-archive.md`. Docs only.
- 2026-12-26 · I1 + I2 · **Icons:** the rings were redrawn in Photoshop, in the middle with a
  slight offset (files in Nextcloud). Broadside is the app icon; five alternates are icon
  sets in the asset catalog, compiled in through `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES`
  (a build setting the picker can't work without). **Picker:** Me → App icon
  (`AppIconPage`, `AppIconModel`, `AppIcon`), with small previews in Me's resources because
  icon sets can't be loaded as images. iOS remembers the choice, so nothing is stored. To
  add an icon: an `AppIcon-…` set, its name in the build setting, a preview, an `AppIcon` case.
  New `MeTests` (6); all package tests pass, app builds. Checked in the Simulator: choosing
  Bow On brings up iOS's own "You have changed the icon" alert with the new icon, the tick
  moves, and dark mode and accessibility text sizes lay out properly. **Needs a person:**
  the icons on a real Home Screen, and VoiceOver by ear. **Next: T1.**
- 2026-12-26 · T1 · **Started, waiting on Zach.** `scripts/testflight.sh` builds a temporary
  copy on Outer Limits Computers Limited as `com.outerlimits.battlecruiser` (registered with
  Apple by the first signed build); `--check` built and signed an App Store build, nothing
  uploaded. The repo's own team, bundle identifier and Dylan's pipeline are unchanged.
  **Zach to do:** create the app in App Store Connect with that bundle identifier.
  **Then:** run `scripts/testflight.sh`, add an external tester group with a public link and
  send the first build for Apple's beta review. Branch `feature/app-icons` isn't pushed.
- 2026-12-27 · I3 · **Bow On default + pint cleanup:** updated `i3.py` (straight-tapered pint
  glass, no three dot bubbles, pint & ship nudged slightly lower), re-rendered in Photoshop
  with richer pulpboard/ink texture (`3.png`, `3-ring.png`, `3.psd`, `3.svg`, `sheet.png`
  synced to Nextcloud `projects/pubdb/battlecruiser-logos/opus/round2/`). Swapped Bow On into
  `AppIcon.appiconset`, moved Broadside to `AppIcon-Broadside.appiconset`, updated
  `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES`, regenerated 300 px previews for Bow On,
  and updated `AppIcon` / `AppIconTests` (Bow On default and first in picker). `MeTests`
  (6/6) passed, `Battlecruiser` app built for `iPhone 17` Simulator, and compiled `Info.plist`
  verified with primary `AppIcon` and all five alternates. **Needs a person:** check Bow On
  on a real Home Screen once TestFlight goes out. **Next: T1.**
- 2026-12-27 · U36 · **Signed-out actions & sign-in prompt:** added `SignInPromptSheet`
  (inline WorkOS sign-in sheet with pending action callback), kept `+ Add a photo`, `Save`,
  `Been here`, `Fix`, `FeatureAnswers`, and review `LikeButton` visible when signed out, and
  removed the plain "Sign in from the Me tab" footer in `ActionsRow`. `PubDetailFeatureTests`
  (57/57) passed. **Needs a person:** test tapping an action while signed out and completing
  WorkOS sign-in on device. **Next: U37.**
- 2026-12-27 · U37 · **Opening hours redesign:** replaced `WeekTable`'s grid with a rounded
  card collapsed to Today by default with tap-to-expand for the full week, continuous rounded
  row highlight on today, bell/out shown quietly only on days with real reports (no empty `.`
  columns), and an "Edit opening hours" entry when expanded; added `Spoken.openingHoursRow`
  and test. `PubDetailFeatureTests` (58/58) passed. **Next: U38.**
- 2026-12-27 · U38 · **Overview review CTA & signed-out Reviews prompt:** added
  `ReviewCalloutCard` to `OverviewTab` opening the Reviews tab, and replaced the signed-out
  plain text in `ReviewsTab` with a "Rate or review this pub" card and "Write a review"
  button that opens `SignInPromptSheet`. `PubDetailFeatureTests` (58/58) passed. **Next: U39.**
- 2026-12-27 · U39 · **Guinness card redesign & freshness colours:** removed `.disabled`
  dimming on `GuinnessCard` so the card and pint icon are never greyed out, added
  `GuinnessFreshness` (green ≤ 1 month, orange > 8 months, neutral in between) with unit
  tests (`GuinnessFreshnessTests`), added inline `+ Update` / `+ Add` price reporting right
  inside the card (prompting sign-in when signed out), and collapsed the unpriced state into
  a compact "Add the price of a Guinness" card. Full `BattlecruiserKit-Package` test suite
  passed, `Battlecruiser` app built, and all U36–U39 states visually verified in the iPhone 17
  Simulator with AXe. **Next: T2.**
- 2026-12-27 · T2 · **TestFlight upload:** archived and uploaded `0.2.0` build `518918`
  (from `2863fc5`) via `scripts/testflight.sh` on team `46VLMN4R78`
  (`com.outerlimits.battlecruiser`), keeping `MARKETING_VERSION = 0.2.0` so no new Beta App
  Review is needed. Branch `feature/app-icons` still unpushed.
- 2026-12-27 · P1 · **Push notifications end-to-end:** PubDB `e154d9b` deployed to
  `mrsnuffles` (803/803 tests passed) adding `following_price` (Guinness prices from people
  you follow) and `saved_pub_closed` (pubs on your hit list closing down, with `savedPubs`
  toggle), and wired GRIT's existing team `46VLMN4R78` APNs `.p8` key into `/etc/pubdb/env`
  with `APNS_TOPIC=com.outerlimits.battlecruiser`. In `Battlecruiser-iOS`: added
  `Sources/App/Battlecruiser.entitlements` (`aps-environment`), `savedPubs` in
  `NotificationSettings` / `PushSettings`, and icons/folding for `following_price` and
  `saved_pub_closed`. Full `BattlecruiserKit` test suite passed and app built with
  entitlements. **Needs a person:** sign in on a real iPhone on the new TestFlight build,
  accept the notification prompt, and test receiving a push.
- 2026-12-28 · C1 · **Community pack (`feature/community-pack`):** PubDB `111bf70` deployed
  to `mrsnuffles` (807/807 tests passed) with review replies (`review_replied`, `replies`
  push setting), saved pub reopenings + reopening dates (`saved_pub_reopened`,
  `reopensLabel`), and `POST /api/v1/pubs` pub proposals + admin approval queue. In
  `Battlecruiser-iOS`: unified Social tab into one scrollable activity feed with Boards &
  Leaderboard shortcuts; shared `SignInPromptSheet` / `SignInButton` in `Account` with
  inline sign-in in Lists & visible Follow button in Profile; wired threaded review replies,
  reopening date display/picker, and `AddPubSheet` (`Add a pub`). Full `BattlecruiserKit`
  test suite passed and `Battlecruiser` app built cleanly.
