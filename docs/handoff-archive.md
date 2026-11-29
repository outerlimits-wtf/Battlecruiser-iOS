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

Moved from handoff.md on 2026-11-29 (T3):

**Docs housekeeping (asked 2026-11-28, before U12; cuts the tokens each session reads):**

- [x] **T1 · Handoff log in its own file.** This section moves to `docs/handoff.md`:
  the rules, open steps and recent log lines. Finished log lines go to
  `docs/handoff-archive.md`. The Phase H table stays here, with a link. CLAUDE.md
  and the memory point at the new file. Done: a new session finds the next step by
  reading `docs/handoff.md` alone, and nothing is lost.
- [x] **T2 · Trim CLAUDE.md.** The History paragraph and the repository layout move to
  `docs/`, with a pointer. Done: CLAUDE.md is about 800 tokens shorter and no rule is lost.
**UX test build** (reordered 2026-11-27: the user wants a build out to UX testers once
the things people do are done; technical steps wait until after it):

**UX feedback (asked 2026-11-27, done before H11):**


**UX feedback, second batch (asked 2026-11-27, also before H11).** In this order,
quick fixes first; any that need the server get a server ask and move after the UX build:

- [x] **U12 · Images fill.** A photo narrower than the 1/3 minimum is stretched
  (aspect-fill, cropped) rather than shown with white space around it.
- [x] **U13 · Logo for the pint.** The 🍺 emoji is replaced by the app's logo almost
  everywhere; levels keep their own emoji.
- [x] **U14 · Area search.** Searching a place (a town, an area) takes the map there;
  a result row/button moves the map without filtering the dots to the search.
- [x] **U15 · Search by type.** Searching "taproom" finds taprooms, not only pubs with
  "taproom" in the name (likely a server ask if search is server-side).
- [x] **U16 · Social feels alive.** The Social tab shows a preview of the latest
  notifications (aggregated, most recent first), tapping through to the full list;
  likewise short previews of its other listings instead of a list of links.
  Split 2026-11-28 into: **U16a** notifications preview (the three newest, likes on
  the same review grouped as "+2 more", "See all"), **U16b** latest updates preview
  (three rows), **U16c** leaderboard top three; boards stay as rows. Done: each shows
  in the Simulator, with a commit each.
- [x] **U19 · Latest-close filter.** It doesn't really work (find out why: what it
  sends, what comes back) and it moves to the front of the filter row, first of all
  after 9pm. Done: picking "open till 1am" shows only pubs open that late.
- [x] **U17 · Edit reviews.** Your own review can be edited (score and text) from the
  pub's Reviews. Needs an edit endpoint: check the spec; if missing, a server ask.
  No endpoint (checked 2026-11-28): server ask **S28** written. Then: **S28 build** in
  pubdb (route, `edited_at` migration, `canEdit`, tests, spec; committed, deploy on the
  user's OK), then **U17 app** (an Edit action on your own review opening the review
  form filled in, sending `PATCH`).
- [x] **U18 · Slow images.** Find why photos load slowly from far away (Vietnam): sizes
  asked for, caching, the CDN. Fix what's on the app; ask the server for the rest.

**UX feedback, third batch (asked 2026-11-28).** Planned only; grouped with the
second batch and the technical steps they share code with. **Do in this order, ahead
of U13–U17:**

*A. The sheet (all in `DesignSystem/Sheet/BottomSheet.swift`; no debt in the way):*

- [x] **U22 · Sheet animates up.** Going up from peek (to half or full) slides like
  going down does. Find why it jumps first (likely the content's `opacity` flipping
  0→1 at peek, or the scroll view switching on). Done: up and down both slide, in the
  Simulator, at peek→half, half→full and peek→full.
- [x] **U23 · A swipe is not a tap.** At half, swiping up on the list moves the sheet
  and never opens the pub under the finger (today the content's drag runs `.all`
  with scrolling off, so the row's Button still fires on touch-up). Done: a swipe
  starting on a row only moves the sheet; a still tap still opens the pub.
  *Lead from U22:* a `Button` holds a touch until the finger lifts and the sheet's
  drag only gets the moves afterwards. A row's Button likely does the same, so try the
  drag-first, tap-if-still gesture U22 gave the grabber.
- [x] **U24 · Pub at peek keeps its content.** Minimised to peek, the pub panel still
  shows its top (name, photo strip or first line) instead of an empty strip
  (`.opacity(detent == .peek ...)` hides it today). Done: at peek you can tell which
  pub it is; the list at peek keeps its header.
- [x] **U25 · Room under the peek header.** A little more padding under the list's
  header at peek (`ResultsHeader`, `peekHeight`). H2 rewrites that header later; the
  padding carries over.

- [x] **U29 · The pub at peek is a mini listing** (asked 2026-11-28 after U24: the
  name-only bar is "ugly and bare"). At peek the pub shows a small thumbnail and a
  compact version of its list row: name, type, price, review score and one or two other
  facts, so a glance gives context. Done: the pub at peek reads like a small list row,
  checked in the Simulator.

*B. Photos (one server ask, then app):*

- [x] **S26 ask · Photo sizes.** Ask pubdb for `width`/`height` on each photo (and
  sized variants or a size param, for U18). Done: the ask is in server-asks.md.
- [x] **U26 · No jump when photos load (CLS).** The space for a photo is set before it
  loads: from `width`/`height` when the server sends them, else a fixed aspect. With
  **U12** (fill) and **U18** (slow images) as one piece of work, same `PubPhoto`.

*C. Types and filters (needs the server; pulls H5 forward, all one filter panel):*

- [x] **U27 · Type filter works.** It's S18, never asked: the server ignores `kinds`.
  Ask and build S18 in pubdb (with **U15**, search by type, which is the same ask),
  then check the chips. Done: picking Taproom lists only taprooms.
- [x] **U28 · Social clubs aren't pubs.** Done by the user in pubdb `38606c9`
  (`social_club: "bar"`); the "Others" group is roadmapped (see top).
- [x] **H5 pulled forward** with C (agreed 2026-11-28), plus **U19** (latest-close
  filter): same panel and `PubQuery`, so done once rather than twice. Step 13 below
  is now done here.

- [x] **U20 → S27 ask · Times as English from the server** (agreed 2026-11-28). The
  server sends the sentence ("Garden closes at 2am", "Last orders at 11:15pm") as a
  label, S7-style, and the app draws it, rather than composing it and H3 deleting it.
  Done: the ask is in server-asks.md; the app side goes with H3's hours area.

7. [x] **H11** · history editing, in three commits (split 2026-11-28):
   - [x] **H11a** · `TimelineStop` decodes S6's `contributionId`, `canRemove`,
     `hideValue`, and says how a stop comes off (`removal`). Done: tests.
   - [x] **H11b** · Fix mode gets a History section, like the web's: the line of names,
     Remove on a stop that has a `removal` (delete, or post `previous_name_removed`
     with `hideValue`), and an add form from meta's `previous_name` parts (name,
     year, owner). Done: adding and removing a name work in the Simulator signed in
     (or by a person, if the Simulator isn't signed in).
   - [x] **H11c** · Edit on a stop you may remove: the form filled in; Save posts the
     new `previous_name` and then deletes the old one, as the web's `editStop`.
13. [x] **H5** · filters from meta. *(Moved into C above, 2026-11-28.)*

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
11. [x] **H3** · labels from the server (S7, live), one area per step (split 2026-11-29):
    - [x] **H3a** · `ratingLabel` and `addressLine` on every pub (cards, panel header).
    - [x] **H3b** · About: `osmFacts`, `contributorLabel`, `checkedAtLabel`,
      `lastScrapedAtLabel` (the footer and "everything else").
    - [x] **H3c** · dates on reviews, contributions and the timeline (`createdAtLabel`,
      `fieldLabel`, `spanLabel`/`fromLabel`/`untilLabel`).
    - [x] **H3d** · profile and coverage: `joinedAtLabel`, `percentLabel`.
    - [x] **H3e** · ~~hours: `hours.sourceLabel`~~ Dropped 2026-11-29 at the user's request.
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
- 2026-11-28 · U10 · The "your" is in the server's level lines (Walk-in "Never seen you
  before mate", Regular "Staff know your order"). Done in pubdb `b3f3659`: on someone
  else's profile (`isSelf` false) `level.line` reads "them"/"their"; `/me` and `/meta`
  keep "you"; spec updated; 767 server tests pass. **Committed in pubdb but not pushed
  or deployed:** the deploy was refused by the permission check (the user's OK was
  for S25 only), so it waits for the user. No iOS change needed.
- 2026-11-28 · U11 · Not ticked: a question for the user. Production's
  `GET /users/{name}` already carries `level.xp`/`xpLabel` for other people, and both
  the iOS `ProfileScreen` (`LevelProgress`, top right) and the web profile draw it.
  The leaderboard is where the app shows no XP (L3). Asked the user where it was
  missing. **Next: U12** (U11 once answered).
- 2026-11-28 · feedback · The user wants U10 done cleanly (lines written as templates,
  "Staff know {your} order", filled per person, not a list of overrides) and added
  U21 (leaderboard XP-forward). Docs only. **Next: U10 again, in pubdb.**
- 2026-11-28 · U21 · Server (pubdb `a874a8a`): `/leaderboard` ranks on `xp`
  (tie-break total, pubs, first seen), rows carry `xpLabel`, the web row leads with
  it; spec updated; 769 server tests pass. App: `Leaderboard.Contributor.xpLabel`
  (optional); `LeaderboardRow` leads with it, "N added" and reviews under; from a server
  without it, the old total. **Package tests pass** (new LeaderboardXPTests). Replaces
  L3. U10 redone cleanly in pubdb `07d0a3a` (lines are templates, `{you}`/`{your}`,
  filled by `levelLine`; `/meta` via `publishedLevels`). An amend first landed on the
  user's own roadmap commit made meanwhile; put back with a soft reset (bd3be6a
  intact, nothing lost). **Neither is deployed:** push was refused by the permission
  check; pubdb `main` is 4 commits ahead of origin (b3f3659, bd3be6a, 07d0a3a, a874a8a)
  and waits for the user's go-ahead. **Next: U12.**
- 2026-11-28 · deploy · With the user's go-ahead: backup, then pubdb `main` pushed
  (b3f3659, bd3be6a, 07d0a3a, a874a8a), 769 tests passed on the Pi, deployed. Checked on
  production: the leaderboard ranks on XP with `xpLabel` ("14,605 XP"); `/meta`'s
  levels read "your"; @garden_otter's profile, seen signed out, reads "Staff know their
  order". U10 and U21 are live; U11 is covered by U21. **Next: U12.**
- 2026-11-28 · T1 · The handoff log is now `docs/handoff.md` (rules, open steps, last
  five log lines); 17 finished steps and 31 older log lines moved word for word to
  `docs/handoff-archive.md`, checked line by line. parity-plan.md keeps the Phase H table
  and a pointer, 63 KB → 35 KB; a session now reads 9 KB to find its step. CLAUDE.md and
  the memory point here. Docs only, nothing to build. **Next: T2.**
- 2026-11-28 · T2 · CLAUDE.md's repository layout and History paragraph moved word for
  word to `docs/repo-layout.md`, with a short summary and pointer left behind;
  10,606 → 7,722 characters, every rule kept. Docs only, nothing to build.
  **Next: U12.**
- 2026-11-28 · plan · New UX notes logged as U22–U28 with S26, grouped: A (sheet:
  U22–U25, free of debt), B (photos: S26 ask + U26 with U12/U18), C (types/filters:
  S18 + U27/U15, U28, H5 pulled forward, U19). U20 proposed to move under H3. Docs
  only, nothing to build. **Waiting on the user:** where social clubs go (U28), pulling
  H5 forward, U20 as a server label. **Next: U22** (A needs no decision).
- 2026-11-28 · plan · The user moved social clubs under bars themselves (pubdb
  `38606c9`; deploy not checked), so U28 is ticked; an "Others" group (social clubs,
  oddities…) is roadmapped. U20 becomes server ask S27. Docs only. **Still waiting on
  the user:** pulling H5 forward (explained in the reply). **Next: U22.**
- 2026-11-28 · plan · The user agreed to pull H5 forward into C. Docs only. No
  decisions outstanding. **Next: U22.**
- 2026-11-28 · tools · The user set up tools for agents: `xcode-select` now points at
  Xcode (no `DEVELOPER_DIR` prefix), XcodeBuildMCP registered, AXe for touch.
  CLAUDE.md's Command rules list them; `.claude/settings.json` allows the read-only
  commands (ffprobe, simctl list/bootstatus, plutil -lint, sips -g, axe describe-ui).
  **Checked at the time:** xcode-select works; `axe` was not on the PATH or in
  Homebrew, and XcodeBuildMCP failed to connect (`claude mcp list`). Told the user.
  U22 not started (no code changed). **Next: U22.**
- 2026-11-28 · tools · The user fixed AXe (v2.2.0, checked with `axe list-simulators`);
  XcodeBuildMCP still fails to connect. A temporary "Pick up here" box at the top of
  this file tells the next agent to check the tools, do U22 with AXe, and delete the
  box. Docs only. **Next: U22.**
- 2026-11-28 · U22 · Cause: the grabber was a `Button`, which holds a touch until the
  finger lifts, so a drag starting on it (the natural way up from peek) reached the
  sheet's `DragGesture` only on release: the sheet sat still, then jumped the whole way.
  Drags elsewhere on the header tracked fine. Found with AXe and `os_log` timestamps:
  all `onChanged` calls landed within 5 ms of lifting. Fix in `BottomSheet`: the
  grabber is a plain view with `dragGesture.exclusively(before: TapGesture)`, so drag
  first and a still tap cycles. VoiceOver keeps the button trait, its label and an
  accessibility action. Also covers the pub panel's grabber over the photo.
  **Built and checked in the Simulator** (AXe, recorded and tracked frame by frame):
  slow grabber drags peek→half, half→full and peek→full follow the finger from the
  first ~13 pt and then settle smoothly. Down still slides, taps still cycle, the pub
  panel's grabber taps and drags. **Package tests pass.** Tools: AXe works;
  XcodeBuildMCP still fails to connect. Deleted the "Pick up here" box. **Needs a
  person:** how it feels on a device, and VoiceOver on the grabber. **Next: U23.**
- 2026-11-28 · U23 · The content's sheet drag (below full) is now a
  `highPriorityGesture`, so it's decided before the rows' Buttons: a swipe on a row
  moves the sheet and a still tap fails the drag and opens the pub. At full the mask
  is `.subviews` as before, so scrolling and taps are unchanged. **Built and checked in
  the Simulator with AXe:** at half, a 250 pt swipe on a row goes to full and follows
  the finger frame by frame; a short flick and a 140 pt slow swipe open nothing (before,
  the pub opened); a still tap opens the pub; at full the list scrolls and a tap opens
  a pub. **Package tests pass.** **Needs a person:** the feel on a device, and the pub
  panel's own buttons at half (same rule). **Next: U24.**
- 2026-11-28 · U24 · At peek the pub panel is no longer hidden. `BottomSheet` sets a new
  `sheetIsCollapsed` environment value (DesignSystem, `SheetCollapsed.swift`) while
  it rests at peek. The panel then lays a `PeekBar` over its photos (the pub's name,
  styled like the list's header) and the sheet's grabber switches to its plain
  colour. The close button stays, so the pub can be shut from peek. The list at peek
  still hides its rows behind its header. **Built and checked in the Simulator:**
  screenshots of the panel at peek (the name shows), at half (unchanged, photo and
  name) and of the list at peek (unchanged). **Package tests pass.** **Needs a
  person:** the look, and VoiceOver on the bar at peek. **Next: U25.**
- 2026-11-28 · U25 · `SheetDetent.peekHeight` 78 → 96: the grabber (36) plus the list's
  two-line header (about 46) needed 82, so the header sat on the tab bar. The map's
  controls and credit follow it (they pad by `peekHeight`). The pub's `PeekBar` now
  sits on the list header's line (top-aligned under the grabber). **Built and
  checked in the Simulator:** screenshots of the list and a pub at peek, with room
  under both. **Package tests pass.** **Needs a person:** whether 96 feels right on a
  device. SheetDetentTests now test against `peekHeight` rather than a hard-coded
  78. A (the sheet) is done. **Next: S26 ask.**

- 2026-11-28 · plan · The user liked U24's idea but not its look, so U29 is added (the
  pub at peek as a mini listing with a thumbnail, type, price and score), ahead of B.
  Docs only. **Next: U29.**
- 2026-11-28 · U29 · `PubCard` (DesignSystem) has an `isCompact` style: a 52 pt photo,
  one line each for the name (with operator), the summary (score · type · area ·
  Guinness price, in the smaller font) and the open line. No quote, features, padding
  or divider. The panel's `PeekBar` shows it at peek, so it reads like a small list
  row. From a map pin before the summary arrives, it shows the name alone. The list's
  own rows are unchanged (the style defaults off). **Built and checked in the
  Simulator:** screenshots at peek of The Moon Under Water (no score or price) and
  Kings Arms ("8.0 ★ (1) · Pub · Kennington · £5.80", faded as closed, like its list
  row). **Package tests pass.** **Needs a person:** the look on a device. **Next: S26
  ask.**
- 2026-11-28 · S26 ask · Written in server-asks.md: `width`/`height` on every photo
  (for U26), and `thumbUrl` as a real, small thumbnail we serve, not a hot-link or a
  Wikimedia redirect (for U18). Evidence: some "thumbnails" are 200–300 KB at
  1200 px, measured 2026-11-28. Docs only. **Not built in pubdb yet:** that's a
  server change, which needs the user's go-ahead to deploy. **Next: U26** (app side:
  reserve the space from a fixed aspect now, from `width`/`height` once S26 lands),
  with U12 (fill).
- 2026-11-28 · U26 + U12 · The panel's photo strip fixes each photo's space before it
  loads: `GalleryStrip.slotWidth` takes the photo's shape at the strip's height (from
  S26's `width`/`height`, decoded now as `Photo.width`/`height`/`aspectRatio`, else
  4:3), clamped between a third of the strip and all of it. The photo fills that space,
  cropped (`PubPhoto`'s `.natural` size is gone), so a tall photo no longer sits on
  backdrop and nothing jumps when it arrives. **Built and checked in the Simulator:**
  screenshots 0.25 s and 3 s after opening a pub show the same 256 pt slot, grey then
  the photo. **Tests:** new PhotoSizeDecodingTests and GallerySlotTests; package tests
  pass. **Needs a person:** the crop of real tall and panoramic photos, and the look.
  U18's app half (caching) is next; its server half is S26. **Next: U18.**
- 2026-11-28 · U18 · Why photos are slow far away: (1) many `thumbUrl`s are full-size
  originals hot-linked from pub sites (200–300 KB, 1200 px, measured) or Wikimedia
  redirects, so the server half is S26 (real thumbnails we serve, and sizes); (2) the
  app ran on the default `URLCache` (about 512 KB memory, 10 MB disk), so photos were
  downloaded again on scrolling back or reopening a pub. App fix: `PhotoCache`
  (DesignSystem) installs a 64 MB / 400 MB shared cache, called at launch through
  `Launch.prepare()` (Root), since the app target imports only Root. **Built and
  checked in the Simulator:** after a short scroll the app's cache holds 47 photos
  (6.9 MB). New PhotoCacheTests; package tests pass. No privacy manifest change
  (`URLCache` isn't a required-reason API). **Needs a person:** the speed from far
  away, which mostly waits on S26 being built. **Next: U27** (C: types and filters,
  which needs pubdb work and the user's go-ahead to deploy).
- 2026-11-28 · U27/S18 · **Started, not finished (the laptop was dying).** pubdb has
  **uncommitted, untested** changes on `main`. A copy is in `docs/wip-s18-pubdb.patch`
  (apply with `git apply` in ~/github/pubdb if the working tree was lost). What's in it:
  `kinds=` on `/pubs` and `/pins` (`PubFilters.kinds`, `parseKinds`, reported in
  `appliedFilters`, unknown names in `ignored`; it overrides `amenity`), and a `q` that
  names a type matching it (`kindsNamedBy` in `lib/types.ts`: label or key, singular or
  plural, but not `pub` or `bar`). `listPubs` then drops the SQL text match and
  filters in code (`flattenForSearch`). **Still to do:** `bun test` and typecheck;
  tests for `kindsNamedBy`, the kinds filter, kind search and `describeFilters`
  (filters.test.ts, index.test.ts: set a kind with `addContribution(id, "amenity",
  "taproom", …)`); spec rows for `kinds` and `q` in `spec/pubdb-api-v1.md` (the
  `/pubs` param table); mark S18 done in server-asks.md; commit in pubdb; deploy only
  with the user's go-ahead; then check the app's Type chips (U27) and search (U15).
  Also noticed: uploaded photos already carry `width`/`height` (`presentPhoto`), so
  S26's sizes are partly there. **Next: finish S18.**
- 2026-11-28 · S18 · Finished in pubdb `75ebce7` from the saved diff (the working tree
  had survived, identical to it). Fixed missing imports (`kindOf`, `kindsNamedBy`), added
  tests (new `kinds.test.ts`; kinds parsing and `ignored` in filters.test.ts; the kinds
  filter and kind search in db/index.test.ts) and spec rows for `kinds` and `q`.
  Typecheck clean apart from the old `website.ts:139` error; **775 server tests pass.**
  The app's `PubQuery` already sends `kinds` without `amenity`, as the server wants.
  `docs/wip-s18-pubdb.patch` deleted. **Not pushed or deployed:** that needs the user's
  go-ahead. **Next: deploy S18 (user's OK), then U27/U15** (check the Type chips and a
  "taproom" search in the Simulator against production).
- 2026-11-28 · deploy + U27 + U15 · With the user's go-ahead: backup
  (`pubdb-2026-11-28-2031.sqlite.gz`, checked; the script's pruning step fails on macOS
  bash, `mapfile`, harmless), pubdb `main` pushed (`75ebce7`), 775 tests passed on the
  Pi, deployed. Production: `kinds=taproom` gives 23 taprooms on `/pubs` and `/pins`;
  unknown kinds and `amenity` come back in `ignored`; `q=taprooms` gives the same 23,
  `q=taproom` those plus 8 bars with it in the name. **Built and checked in the
  Simulator:** the Type panel's Taproom chip lists only taprooms; searching "taprooms"
  lists the 23 across everywhere. No iOS code change. **Noticed, for H5:** the list
  header still says "pubs" for taprooms, and an empty result offers "Include bars" even
  when a type is picked. **Next: H5 with U19** (the filter panel).
- 2026-11-28 · plan · New feedback logged as U30 (edit panel in the web's order, no
  reviews preview under it). Docs only. **U19 so far:** production's `closesAfter=01:00`
  does filter (711 pubs, all open past 1am on *some* day; 71 are closed tonight, a few
  shut at 22:00–00:00 tonight), so it counts any day of the week, not tonight. The
  row's "Latest close" pill is only a sort (`sortBy=latest_close`), not a filter; the
  real filter hides in the Hours panel as "Still open at". **Next: H5 with U19.**
- 2026-11-28 · U19 · Why it didn't work: the row's "Latest close" pill only sorted
  (`sortBy=latest_close`), and the real filter ("Still open at", `closesAfter`) sat in
  the Hours panel and, sent without a day, matched pubs open that late on *any* day.
  Now an **"Open late ▾"** pill (`LateFilterPanel`): 11pm, midnight, 1am, 2am, 3am, Any,
  and a "Latest closing first" toggle (the old sort). It reads "Open till 1am" when set.
  `PubQuery.items(at:)` sends `openOnDay` = tonight in London (before 6am counts as the
  night before) unless a day is picked under Hours. The pill is second in the row, first
  of all from 9pm to 6am (device clock); set pills still move to the front. Hours lost
  its time field. **Built and checked in the Simulator:** at 21:47 the pill leads the
  row; picking 1am lists 57 pubs in central London, each closing 01:00 or later. New
  tests (tonight's day, labels, evening order); package tests pass. **Needs a person:**
  the feel, and whether "evening" should follow London's clock rather than the phone's.
  **Next: H5** (rating and Guinness steps from meta, the `ignored` note).
- 2026-11-28 · H5 (1 of 2) · Rating and Guinness chips come from `meta.filters`
  (`FilterChoices`, PubDBModels; optional), with `FilterOptions.fallback` (1+ to 9+,
  £5.00 to £7.00) for an older server or before `/meta` loads. Production sends 6+ to
  9+, but the app offered 1+ on purpose (your feedback, 2026-11-27), so pubdb
  `683f831` publishes 1+ to 9+ (the web's chips follow); 775 server tests pass.
  **Not pushed or deployed** (needs your go-ahead); until then the app shows 6+ to 9+.
  `limits.guinnessFilter` isn't modelled: the app only sends chip values, never a typed
  price. **Built and checked in the Simulator:** both panels draw from production's
  `/meta`. New tests (meta-1127 decoding, fallback, a price off the chips); package
  tests pass. **Next: H5 (2 of 2):** `ignored` on `/pubs`, a note when non-empty, plus
  the header noun for kinds and "Include bars" with a type picked (noticed in U27).
- 2026-11-28 · H5 (2 of 2) · `PubList.ignored` is decoded (`IgnoredParam`, lossy), kept
  as `PubsModel.ignoredFilters`, and the list shows a note above its rows naming them
  when the server skipped any. The header's noun follows the query as the server's
  `headerLabel` does (pubs, bars, or places for no group or a type), and "Include bars"
  is gone with a type picked. New fixture `pubs-list-ignored-1128` (real, in
  test-fixtures.md). **Built and checked in the Simulator:** Taproom picked reads
  "1 place" with Clear and Search everywhere only. The note isn't seen in practice
  (production applies what the app sends); tests cover it. Package tests pass.
  **Needs a person:** the note's wording. H5 and C are done. **Waiting on you:** pubdb
  `683f831` (rating chips 1+ to 9+) to push and deploy. **Next: U30** (edit panel).
- 2026-11-28 · U30 · **Built, waiting on a deploy.** The web's Fix mode leads with Name,
  Type, Still there? and Owner (`FixControls`), then the tab's details; iOS draws
  `/meta`'s order, which put Type and Still there? last under "Listing". Fixed at the
  source, pubdb `0d1c7a2`: `amenity` and `status` move to `details`, ordered name,
  amenity, status, brand, then the rest (spec updated; new test; 775 server tests pass).
  The iOS app needs no change for the order. App: the review quote is hidden while
  fixing (`PubDetailPanel`). **Built; package tests pass.** **Not checked:** the
  Simulator isn't signed in, so Fix mode couldn't be opened. **Waiting on you:** push
  and deploy pubdb (`683f831` rating chips, `0d1c7a2` field order), then a look at Fix
  mode signed in. Not ticked until then. **Next: U20 → S27 ask.**
- 2026-11-28 · S27 ask · Written in server-asks.md: 12-hour English in every clock
  label (`1am`, `11:15pm`, `midnight`), whole sentences where a time stands alone
  ("Closes at 1am", "Last orders at 11:15pm", "Garden closes at 9:30pm", with a
  `label` added where only a value exists), machine values unchanged. Docs only.
  **Not built in pubdb.** The app side goes with H3. **Next: H11** (history editing).
- 2026-11-28 · U13 · The pint (🍺) is drawn as the map pins' pint logo
  (`pint-logo.png`): `EmojiGlyph` (DesignSystem; scales with Dynamic Type) for
  placeholders (photoless pubs), empty states and menu rows; `Emoji.label` for chips
  (kind and type filters, the Fix panel's type and status chips); `SymbolGlyph` draws
  bundled artwork for the server's `amenity.pub` symbol (`BrandImage.artwork`). Levels
  keep their emoji (LevelsPage, LevelBadge untouched); other emoji are unchanged.
  **Built and checked in the Simulator:** the Pubs panel shows the logo on "Proper
  pubs" and "Pub". New PintLogoTests; package tests pass. **Needs a person:** the
  inline logo is a fixed 16 pt (it doesn't grow with text size), and how it looks
  beside the emoji. (The S27 line's "Next: H11" was wrong: U14, U16, U17 come first.)
  **Next: U14** (area search).
- 2026-11-28 · U14 · Typing a search also asks Apple's place search
  (`PlaceSearch`, PubsMap, on `MKLocalSearchCompleter`, first-party): up to three
  "Go there" rows above the pubs (`PlaceRows`). Places are kept only when the subtitle
  ends in a UK nation, since `regionPriority = .required` still offered Camden, NSW.
  Tapping one resolves it, moves the map (sized to the place, between 1.5 and 20 km),
  clears the search so every dot shows, and drops the sheet to half. The search box's
  text now lives in the screen (`SearchBar(text:)`), so it can be cleared. **Built and
  checked in the Simulator:** "Camden" offers Camden and Camden Town (London, England)
  above the 20 pubs; tapping Camden Town shows Camden with every pin, and the list
  ("114 pubs, in the area you are looking at") follows the map. New PlaceSearchTests;
  package tests pass. No privacy manifest change: the text goes to Apple's MapKit
  service, not to us. **Needs a person:** the feel, and places outside London.
  **Next: U16** (Social feels alive).
- 2026-11-28 · U16a · Signed in, the Social tab opens with a Notifications card
  (`NotificationsPreview`, on a new `SocialSection` card with "See all"): the three
  newest, folded by `NotificationDigest` (likes on one review, or posts on one pub by
  people you follow, become the newest with "· and 2 more"; follows never fold). Seeing
  it doesn't mark them read; the full inbox still does. `NotificationLink` is shared
  with the inbox. New **SocialTests** target (Package.swift) with NotificationDigestTests;
  package tests pass. **Built; checked in the Simulator signed out only** (the card
  needs an account, so it doesn't show; the rest of the tab is unchanged). **Needs a
  person:** the card signed in. **Next: U16b.**
- 2026-11-28 · U16b · A "Latest updates" card: everyone's three newest (`FeedRow`), "See
  all" to the full page (still with Everyone/Following). `RemotePreview` and
  `PreviewNote` load a card's rows; pulling the tab refreshes them and the inbox.
  **Built and checked in the Simulator:** the card shows three real updates (The Bull,
  Railway Tavern). Package tests pass. **Noticed (server):** an old `irish_pub`
  contribution shows its key as the label ("IRISH_PUB no") since S25 retired the
  feature; the feed should label retired keys. **Next: U16c.**
- 2026-11-28 · U16c · A "Leaderboard" card: the top three rows (`LeaderboardLink`, now
  shared with the full page), "See all". Boards stay as rows. **Built and checked in
  the Simulator:** @goatloaf, @abbyhorsegirl and @garden_otter with XP and levels.
  Package tests pass. U16 is done. **Needs a person:** the whole tab signed in (the
  notifications card), and whether the boards want previews too. **Next: U17** (edit
  reviews).
- 2026-11-28 · S28 ask · Reviews can't be edited (only `POST` and `DELETE`). Written
  in server-asks.md: `PATCH …/reviews/{reviewId}` for your own review (rating and/or
  body), answering `entry` and `pub` like `POST`; keeps id, date, likes; `editedAt` /
  `editedLabel`, `canEdit` on reviews; XP follows the words. Docs only. **Next: S28
  build** in pubdb.
- 2026-11-28 · S28 build · pubdb `5f76ddc`: `PATCH /pubs/{id}/reviews/{reviewId}` for the
  review's author only (`403` for others, admins included; `400` for an empty change),
  answering `entry` and `pub`; `reviews.edited_at` (additive column), reviews carry
  `canEdit`, `editedAt`, `editedLabel`. XP is counted live from the reviews table, so it
  follows edits. Spec updated; new ownership tests; **778 server tests pass**, typecheck
  clean apart from the old `website.ts:139`. Prettier also reflowed
  `editable.test.ts` from `0d1c7a2` (formatting only). The web's Edit link isn't built.
  **Not pushed or deployed:** pubdb `main` is 3 commits ahead (`683f831`, `0d1c7a2`,
  `5f76ddc`), waiting for your go-ahead. **Next: U17 app** (built against the spec;
  checking it live needs the deploy and a signed-in session).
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
