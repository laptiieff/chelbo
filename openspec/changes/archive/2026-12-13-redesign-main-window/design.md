# Design

## Context

See proposal.md for motivation. The window is a single `VStack` (`SessionSection` above a `List`). `SessionController` owns all session rules and is covered by tests through `FakeScheduler`. It does not record when a session started. Deployment target is macOS 26, so current SwiftUI APIs are available. Mockups are 900×560 pt (@2x).

## Goals / Non-Goals

**Goals:**
- Match the mockups using standard macOS controls.
- Keep every rule in `SessionController`, so views only reflect it.

**Non-Goals:**
- Pixel-exact reproduction of control metrics or colors that the system owns.
- Renaming the stored `title` property; only the label changes to "Name".
- Persisting the running state or showing delivery history.

## Decisions

**Standard containers.** `NavigationSplitView` for the sidebar (gives the hide button), `.navigationTitle`, `.navigationSubtitle` and `.toolbarTitleMenu` for the header, a grouped `Form` for the card list and its footer, `Table` for All Notifications, `ContentUnavailableView` for empty states, `ProgressView(value:)` for the bar. Alternative, hand-drawn views: closer to the pixels but loses accessibility, keyboard handling and appearance adaptation.

**Selection** is an enum `SidebarItem { allNotifications, session(UUID) }` stored as a string in `@AppStorage`. A missing or stale value falls back to the first session by name, else All Notifications, which keeps the carried-over session selected after upgrade.

**Progress is computed, not observed.** The controller records `startedAt` from an injected `now` closure, set after authorization and before scheduling, and cleared by `stop()` and failed starts. A pure `SessionProgress` value derives elapsed time and, per interval, the time remaining and fraction done (`elapsed mod interval`). Views re-evaluate it in a `TimelineView` aligned to `startedAt`. Alternative, asking `UNUserNotificationCenter` for `nextTriggerDate()`: for a time-interval trigger it is computed from the moment of the call, not from scheduling, so it cannot drive a countdown.

**Creating into a session and duplicating** are controller methods (`create(_:in:session:)`, `duplicate(_:into:in:)`), so lock and cap checks stay in one place. An add that the session refuses still saves the notification.

**Shared menu.** One `NotificationMenu` view builds the items for the `…` button, the card context menu and the table context menu, parameterized by the viewed session.

**Keyboard commands.** ⌘D is a "Duplicate" item in the menu bar, fed by a focused value like the existing New commands. ⌫ stays `.onDeleteCommand` on the table.

**Pluralized text** ("1 minute", "2 notifications") uses automatic grammar agreement (`^[…](inflect: true)`).

**Stop away from the running session.** The mockups do not cover it; the toolbar shows "Stop <name>" so the existing stop-from-anywhere rule holds.

## Risks / Trade-offs

- [`.toolbarTitleMenu` or `.navigationSubtitle` may render differently on macOS than in the mockup] → Check against screenshots early; fall back to a custom leading toolbar item holding a `Menu` and subtitle.
- [Countdown drifts from real delivery after sleep or a clock change] → It follows wall-clock time from Start; verify once across a sleep and record the result.
- [Countdown is shown although permission is denied] → The existing denied notice stays visible above the list.
- [A submenu in a table context menu cannot show checkmarks with `Button`] → Use `Toggle` items.
