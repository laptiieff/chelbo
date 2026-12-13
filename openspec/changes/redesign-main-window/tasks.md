# Tasks

All test runs use `xcodebuild test -project Chelbo.xcodeproj -scheme Chelbo -destination 'platform=macOS'`.

## 1. Logic

- [x] 1.1 Add `SessionProgress` (elapsed, remaining, fraction, duration formatting) with tests for 27:18, 1:02:03, interval boundaries and a negative clock step; tests pass
- [x] 1.2 Record the start time in `SessionController` from an injected clock and clear it on stop and failed start; tests cover all three and pass
- [x] 1.3 Add create-into-session and duplicate to `SessionController`; tests cover running, full and unattached cases and pass
- [x] 1.4 Change the "Enter a title." validation text to "Enter a name."; existing draft tests pass

## 2. Window shell

- [x] 2.1 Replace the root view with `NavigationSplitView`, the `SidebarItem` selection and the sidebar (counts, running indicator, new, rename, delete); add tests for selection encoding and fallback; tests pass and selection survives relaunch
- [x] 2.2 Set the default window size to 900×560 and a fitting minimum; a fresh launch opens at that size

## 3. Session view

- [x] 3.1 Build the header (title menu, subtitle, add, Start/Stop/"Stop <name>") and remove `SessionSection`; compare with mockups 01 and 05
- [x] 3.2 Build the card list, footer, empty state and the kept notices (denied, cap, error); compare with mockups 01, 05 and 06
- [ ] 3.3 Add the elapsed subtitle and per-row countdown and bar; compare with mockup 02 and confirm a 1-minute notification resets when it is delivered
- [x] 3.4 Add the shared `…`/context menu; verify each item, and that only Send Test is enabled while running

## 4. All Notifications and sheets

- [x] 4.1 Build the table with Name, Repeats and Sessions, its empty state, add button, context menu with Add to Session, and ⌫; compare with mockup 04
- [x] 4.2 Add the ⌘D Duplicate menu command; it works from the table and the menu bar
- [x] 4.3 Restyle the sheet (Name, Message, Repeat every, Send Test, Cancel, Add; "Save" when editing) and confirm a sheet opened from a session attaches; compare with mockup 03

## 5. Docs and integration

- [x] 5.1 Update `README.md` features and replace `docs/screenshot.png` with the new window; the README matches the running app
- [ ] 5.2 Run the full tests and walk every scenario of the change's specs in the built app in light and dark appearance, including a Mac sleep during a run; record any mismatch
