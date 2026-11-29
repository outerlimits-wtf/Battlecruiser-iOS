# Release notes

Newest first. Each release is cut as `release/X.Y.Z` (docs/branching-and-release.md).

## 0.2.0 (2026-11-29), UX build 3

- **Sort menu**, apart from the filters: Open first, Latest open, Highest rated, Lowest
  rated, Cheapest, Most expensive, Distance.
- **Fewer filters:** dropped "Open now" and "Only pubs we know the hours of"; "Latest
  closing first" moved out of Open late into Sort.
- **Full list paging:** scrolling past 200 pubs keeps loading the rest of the area
  instead of stopping at 200.
- **Reopened badge** on pubs that came back from closed, and search now finds pubs by
  names drinkers gave them.
- **Review form & history fixes:** scores 1–10 fit on one row on an iPhone 13, Post
  stays disabled until a score is picked, Delete sits beside Edit on your own reviews
  (only authors can delete), dates read "2 days ago", and renames keep former names.
- **Guinness price "When" date:** report a price for an earlier day (up to 90 days back).
- **Times read as English** ("Closes at 1am", "Garden closes at 9:30pm", "Last orders
  at 11:15pm").
- **Sheet & photo feel:** horizontal swipes page the photo strip at half height;
  collapsing half → peek shrinks the photo into the thumbnail; tapping About at full
  height no longer hits the grabber.
- **Place search:** "Take me there" only suggests places near pubs we know (so Brixton
  is south London).

## 0.2.0 (2026-11-27), UX test build

What to try, signed in:

- **Fix a pub.** Open a pub and tap Fix. Every field people can correct is there, in
  sections: rename it, set its website or phone, answer "what's there", change its type,
  report a Guinness price, set quiz and karaoke nights, or mark it closed with the year
  and what it became. Tap Done to go back.
- **Opening hours.** In Fix, Edit beside the hours: a day at a time, split shifts,
  "Late" for no fixed close, "Same every day".
- **Last orders and kicked out.** "It just happened", or pick the night and time.
  Past midnight counts as the night before.
- **Garden closing time** on the same time picker.
- Searching with the sheet pulled down now shows the results.

Known gaps: history (former names) can't be edited yet, and there's no 🎲 random handle.
