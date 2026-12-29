<p align="center">
  <img src="assets/logo.png" alt="Prepped" width="160">
</p>

<h1 align="center">Prepped</h1>

<p align="center"><strong>Dated checklists that remind you before time runs out.</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-iOS-lightgrey" alt="Platform">
  <img src="https://img.shields.io/badge/license-MIT-blue" alt="License">
  <a href="https://github.com/Yegor689/prepped/actions/workflows/tests.yml"><img src="https://github.com/Yegor689/prepped/actions/workflows/tests.yml/badge.svg" alt="Tests"></a>
</p>

Prepped turns anything with a deadline — a trip, an event, a move — into a
simple checklist with a due date. Add your items, pick a color, and Prepped
sends a native reminder as the date approaches while things are still
unfinished. It's a native SwiftUI app: quiet, quick, and built to get out of
your way. And because losing a list you were counting on is its own small
disaster, your data lives in an on-disk store that migrates safely across
updates — a store that can't open is backed up, never deleted.

<p align="center">
  <img src="docs/home.png" alt="The home screen: one overdue list and three upcoming ones, each with a progress ring" width="260">
  &nbsp;&nbsp;
  <img src="docs/detail.png" alt="A camping checklist with two of five items done" width="260">
</p>

<p align="center"><em>In the iPhone simulator, with made-up lists.</em></p>

## Why Prepped

- **A list, not a form.** Name it, give it a due date, and type your items —
  no ceremony.
- **Reminders that reach you.** Each list nudges you a day, three days, or a
  week ahead, and only while items are still unfinished.
- **Two ways to look at it.** A home split into **Overdue** and **Upcoming**, or
  an **All Lists** view of everything active and completed.
- **Done means done.** Finished lists leave home but stay one tap away, and
  reopen whenever you need them.
- **Yours to keep.** An on-disk store that migrates safely across updates —
  a store that can't open is backed up, never deleted.

## Requirements

- iOS 18 or later
- Xcode 26 or later

## Getting Started

```bash
git clone https://github.com/Yegor689/prepped.git
```

**In the simulator:** open `Prepped.xcodeproj` in Xcode, pick an iPhone and run
(⌘R). There are no dependencies.

**On your iPhone:** Prepped isn't on the App Store, so you install it from Xcode.

1. Connect the iPhone to the Mac, and turn on **Developer Mode** on the iPhone in
   Settings, Privacy & Security.
2. In Xcode, select the **Prepped** target, then **Signing & Capabilities**. Choose
   your own team and change the bundle identifier to one of your own.
3. Pick your iPhone and run (⌘R). If iOS doesn't trust the app yet, allow it in
   Settings, General, VPN & Device Management.

With a free Apple account the app stops opening after 7 days. Run it from Xcode
again to renew it; your lists stay. The app shows how many days are left.

## Architecture

The app is a SwiftUI `NavigationStack` over a SwiftData store. Two `@Model`
types — `Checklist` and its child `Item`s — back `@Query`-driven views, with
`NotificationManager` handling reminder scheduling as a side effect of model
changes. The container is explicit and disk-backed: additive migrations happen
automatically, and a store that can't open is backed up rather than deleted. See
[MODEL.md](MODEL.md) for the data model and [PLAN.md](PLAN.md) for the feature
breakdown.

### Data model

A **checklist** has a name, a due date, a color and a reminder setting, and owns
its **items**. Deleting a list deletes its items. Progress, "overdue" and the
"Due in 3 days" text aren't stored; they are worked out from the items and the
date, so they can't go out of step.

Without a time, a list is due "that day" and only becomes overdue the next day.
With a time, it is overdue as soon as that time passes.

## Tests

In Xcode, press ⌘U. The tests cover the overdue rules, the due-date text,
progress, saving to disk and reopening, and deleting a list with its items. They
also run in GitHub Actions on every push to `master`. Reminder delivery isn't
covered by automated tests yet.

## How it was made

Prepped is Yegor's project, developed with Claude Code as an AI coding assistant.
The commits name it as co-author.

## License

MIT
