# Notice 101

A small, calm notice board for students, built in Flutter. One screen:
students see their school's notices, unread ones stand out, and tapping a
notice opens it in place and marks it read straight away. If the save fails,
the notice quietly goes back to unread and a snackbar offers **Retry**.

English and Bangla, light and dark mode, everything served by a mock API.

| Notices | Opened in place | Save failed (rollback) |
|:-:|:-:|:-:|
| ![Notices](docs/screenshots/01_notices.png) | ![Opened](docs/screenshots/02_notice_opened.png) | ![Rollback](docs/screenshots/03_save_failed_rollback.png) |

| Loading | Empty | Error (offline) |
|:-:|:-:|:-:|
| ![Loading](docs/screenshots/04_loading.png) | ![Empty](docs/screenshots/05_empty.png) | ![Error](docs/screenshots/06_error_offline.png) |

All screenshots (one phone, a Realme RMX3890 on Android 15) are in
[`docs/screenshots`](docs/screenshots), with an overview in
[`docs/overview.png`](docs/overview.png). The 30-second screen recording is
[`docs/notice101_demo.mp4`](docs/notice101_demo.mp4).

---

## How to run

Requirements: Flutter stable (built with **Flutter 3.47.9 / Dart 3.13.7**).

```bash
flutter pub get
flutter run                 # any connected Android or iOS device, or Chrome
```

Generated files (`*.g.dart`, `*.freezed.dart`, `locale_keys.g.dart`) are
committed, so the app runs straight after `pub get`. To regenerate them:

```bash
dart run build_runner build
dart run easy_localization:generate -S assets/translations -f keys \
  -o locale_keys.g.dart -O lib/core/l10n
```

Checks:

```bash
flutter analyze             # No issues found
dart format --set-exit-if-changed lib test
flutter test                # 22 tests
```

### Seeing every state

The first load always takes **5 seconds**, as the brief asks, so the
skeleton is easy to see. Open **⋮ → Debug tools** (hidden in release
builds) to trigger the other states on demand:

| State | How to see it |
|---|---|
| Loading | Start the app, or Debug tools → **Reload notices**. The skeleton stays for 5 s. |
| Empty | Debug tools → **Serve an empty list** → **Reload notices**. Or comment out the marked line in `_getNotices` in [`mock_notices_adapter.dart`](lib/features/notices/data/mock/mock_notices_adapter.dart). |
| Error (offline) | Turn off Wi-Fi and mobile data, then start the app (or **Reload notices**). Turn them back on and tap **Retry**. |
| Error (server) | Debug tools → **Fail the next load** → **Reload notices**. **Retry** then works, because the switch fails only once. |
| Rollback | Debug tools → **Fail the next save**, then tap an unread notice. It opens, goes back to unread, and a snackbar offers **Retry**. |
| All caught up | Tap **Unread**, then **Mark all read**. |
| Read state survives restart | Open a notice, kill the app, start it again. |

**Reset demo data** in the same sheet clears the saved read flags and
reseeds the mock server.

---

## What's in it

**Must have**
- Notices load through a repository from a mock API: a Dio
  `HttpClientAdapter` that serves `assets/mock/notices.json` after 5 s.
- All / Unread filter chips, and an unread count badge on both the title and
  the Unread chip. Pull to refresh.
- Opening a notice marks it read **optimistically**: the badge counts down
  in the same frame. **Mark all read** works the same way. Both roll back
  on failure, and a save already in flight ignores repeat taps.
- Notices expand in place to show the full text, with no detail screen.
- Read state is saved locally and survives an app restart.
- Skeleton, empty, "You're all caught up" and error states, each with
  Retry or pull to refresh where it makes sense.

**Bonus**
- **Category filter chips** (Exams, Classes, General). They combine with
  Unread, so you can view, for example, unread exams.
- **Swipe either way** to mark a notice read or unread, with an **Undo**
  snackbar. Screen-reader users get the same action as a custom semantics
  action.
- **Attachment chip** on opened notices that have a link; a paperclip icon
  on the closed card hints that one is there. It opens in the browser
  (all links are fictional `example.com` addresses).

**Extras**
- Light, dark and system themes, chosen from the ⋮ menu and saved.
- English and Bangla, switched from the ⋮ menu and saved. Dates, weekdays
  and digits are localized too (২ ঘণ্টা আগে, বুধ, ৯ ডিসে).
- 22 unit tests: controller (optimistic update, rollback, double-tap guard,
  mark-all), repository and mock API (persistence, restart, filter, offline,
  debug switches), filters and relative time.

---

## Project structure

```
lib/
  main.dart                       → bootstrap()
  app/
    bootstrap.dart                composition root: prefs, i18n, ProviderScope overrides
    app.dart                      MaterialApp.router, themes, locales
    router.dart                   go_router (one route today)
  core/
    theme/                        palette, ThemeData (light/dark), spacing + colour tokens, theme mode
    l10n/locale_keys.g.dart       generated, type-safe translation keys
    storage/                      SharedPreferences provider
    network/connectivity.dart     "is the device online?" (used by the mock)
    debug/debug_switches.dart     fail-next-load / fail-next-save / serve-empty
    widgets/                      StatusView (empty/error), skeleton
  features/notices/
    domain/                       Notice, NoticesFeed, NoticesRepository (+ its provider), failures
    data/                         DTOs, NoticesApi (Dio), MockNoticesAdapter, ReadFlagsStore, repository impl
    presentation/
      controllers/                NoticesController (list + saves), NoticesView (filters, open card)
      screens/notices_screen.dart
      widgets/                    card, swipe, filter bar, skeleton, snackbars, menus
      utils/                      relative time, category icons/labels
assets/
  mock/notices.json               12 notices, English + Bangla
  translations/{en,bn}.json
test/                             unit tests mirroring lib/
```

---

## Key decisions

**Screens never import the data layer.** The `noticesRepositoryProvider` is
declared in the **domain** layer and throws by default.
`app/bootstrap.dart`, the composition root, overrides it with the data
layer's implementation. Presentation code imports only `domain/` and
`core/`. Tests override the same provider with a fake.

**The mock is a real Dio adapter, not a fake repository.** Requests go
through Dio (base URL, query parameters, status-code checks, JSON decoding)
exactly as they would against a server. Swapping in a real backend means
deleting one line (`httpClientAdapter = ...`). The mock implements the
brief's four endpoints, plus `POST /notices/{id}/unread` for swipe and
undo. The brief's table has no "mark unread" call, so I added it.

**Optimistic updates with targeted rollback.** `NoticesController` changes
state *before* awaiting the save. On failure it reverts **only the notices
that save touched**, not a snapshot of the whole list, so a failure never
undoes another change made in the meantime. An `_inFlight` map is the
double-tap guard: a second tap on a notice that is still saving returns
`SaveOutcome.skipped` without a request. Mark all read takes only the
notices that are not already saving. If a refresh lands while a save is in
flight, `build()` re-applies the pending change, so the card doesn't
flicker.

**What counts as a failure is explicit.** The repository turns
`DioException` into a sealed domain `NoticesFailure` (offline or server).
The UI maps that to translated text and never shows a raw error or status
code. Riverpod 3's automatic retry is switched off (`retry: null`), so
errors wait for the user to tap Retry instead of retrying silently.

**Local storage holds only confirmed state.** `ReadFlagsStore` writes a
read flag to SharedPreferences only *after* the server accepts the save, so
a failed optimistic change is never persisted. On load, saved flags are laid
over the server's answer. This also covers the mock server forgetting
everything on restart.

**Opening a notice in the Unread view doesn't make it vanish.** It becomes
read straight away, but a card disappearing from under your finger is
jarring. Notices opened in that view stay visible until the filter changes;
Mark all read releases them, so you land on "You're all caught up".

**Pull-to-refresh keeps the list; Retry starts clean.** Riverpod 3 keeps the
previous value through every rebuild. That's right for pull-to-refresh: a
failed refresh keeps the list and says so in a snackbar. It's wrong for
**Retry** on the error screen and **Reload notices**, which should show the
skeleton and then either the list or the full error screen. A small
`ReloadPhase` provider tracks those full reloads separately.

**Unread doesn't rely on colour.** An unread card has a **bold title**, the
word **"New"**, an accent bar on the left, and full opacity. Read cards use a
regular weight and fade to ~55%, except while open, so the text you are
reading never looks disabled. Screen readers hear "Unread" or "Read" first.

**Times come from the server's clock.** The brief's JSON includes
`server_time`, so "2 h ago" is measured against it, not the phone's clock.
The seed file stores full timestamps, and the mock shifts them all by the
same amount at startup so the demo always looks fresh. The newest notice is
"2 h ago" today too, not "last month".

**Theme tokens, not magic numbers.** Spacing, radii and the board's own
colours (unread accent, faded read opacity, skeleton, error tint, snackbar
action) are `ThemeExtension`s (`context.spacing`, `context.noticeColors`),
with separate light and dark values. The palette is the brief's: `#0891B2`
primary, `#E6F6FA` containers, `#0F2530` ink and snackbars, `#E5484D` error.

**Small calls:** the "All" chip resets every filter, and a filter chip
tapped again turns off. Only one notice is open at a time. Snackbars replace
each other instead of queueing, and auto-dismiss (`persist: false`). The
skeleton pulse stops when the OS asks for reduced motion.

---

## What I cut, and why

- **Server-side Unread filtering in the UI.** The mock and the API support
  `GET /notices?filter=unread`, but the screen filters the full list on the
  device. Re-fetching on every chip tap would mean a 5-second wait each
  time, and would fight the optimistic updates. The full list is small.
- **Undo for Mark all read.** The brief's API has no "mark all unread", and
  undoing one by one would be slow and fragile.
- **Widget and golden tests.** The logic that can break (controller,
  repository, mock, filters, time) has unit tests. The screens were checked
  by hand on a phone in both languages and both themes.
- **iOS run.** The project builds for iOS (and `Info.plist` lists Bangla),
  but it was only run on Android and checked with `flutter analyze`.

## With more time

- An animated list, so notices slide out of the Unread view instead of
  disappearing.
- Widget tests for the three states and the rollback snackbar, plus golden
  tests in both themes and languages.
- Pagination and an offline cache of the notices themselves, not just their
  read flags.
- A real backend behind the same `NoticesApi`, with push notifications for
  new notices.
- Deep links (`/notices/:id`) that open a notice in place; the go_router
  setup is ready for it.
- A bundled Bangla font, so text looks the same on every device.

## AI usage

Built with Claude Code. Every prompt is listed, in order, in
[`AI_PROMPTS.md`](AI_PROMPTS.md).

---

## License

Copyright (c) 2026 Tawsif Rahman Shopnil

All rights reserved.

This source code is provided solely for evaluation, review, and educational purposes.

Permission is granted to view and clone this repository for non-commercial purposes only.

Commercial use, copying into commercial products, redistribution, sublicensing, or use in production systems is strictly prohibited without prior written permission from the author.
