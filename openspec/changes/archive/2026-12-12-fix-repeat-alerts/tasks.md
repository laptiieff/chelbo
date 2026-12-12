# Tasks

## 1. Delivered-notification cleanup

- [x] 1.1 Add `delivered()` and `removeDelivered(ids:)` to the scheduler protocol, the system implementation, and the fake; verify the build passes
- [x] 1.2 Add the age check to `SessionController` and remove leftovers on Start; verify tests cover: younger than `interval - 10 s` kept, older removed, non-session ids untouched, leftovers removed before scheduling
- [x] 1.3 Run the check every 5 s while running, with an App Nap activity, both ended on Stop, quit, and failed Start; verify tests show no removal after `stop()` and `xcodebuild test` passes

## 2. Verification

- [x] 2.1 With a 1-minute notification and Chelbo in the background, verify three consecutive repeats alert without touching Notification Center, then Stop and confirm no more arrive
- [x] 2.2 Start again with the old entry still in Notification Center and verify the first delivery alerts; then rebuild Release and reinstall to `/Applications`, verifying it launches
