# interval-notifications Specification

## Purpose

Lets the user define notifications that recur at a chosen interval in minutes, stored locally, and run them together as a start/stop session.

## Requirements

### Requirement: Create a notification
The system SHALL let the user create a notification by entering a name, an optional message, and an interval in whole minutes, confirmed with "Add". Saving SHALL NOT schedule delivery.

#### Scenario: Valid notification is saved
- **WHEN** the user enters a non-empty name and an interval of 1 or more minutes and confirms
- **THEN** the notification is saved and appears in All Notifications, and nothing is scheduled

#### Scenario: Empty title is rejected
- **WHEN** the name is empty or only whitespace
- **THEN** the system prevents saving and indicates that a name is required

#### Scenario: Invalid interval is rejected
- **WHEN** the interval is not a whole number between 1 and 10080 minutes
- **THEN** the system prevents saving and indicates the allowed range

### Requirement: List saved notifications
The system SHALL show every previously created notification in All Notifications, newest first, displaying its name, interval and sessions.

#### Scenario: Existing notifications shown on launch
- **GIVEN** notifications were created in an earlier session of the app
- **WHEN** the user opens All Notifications
- **THEN** all of them are listed with their name and interval

#### Scenario: No notifications yet
- **WHEN** no notifications exist
- **THEN** All Notifications shows an empty state that prompts the user to create one

### Requirement: Edit a notification
The system SHALL let the user change the title, message, and interval of a notification that is not in a running session.

#### Scenario: Edit is saved
- **WHEN** the user changes a field and confirms
- **THEN** the list shows the updated values

#### Scenario: Edit is validated
- **WHEN** the user edits a notification to an empty title or an out-of-range interval
- **THEN** the change is not saved and the same validation message as on creation is shown

### Requirement: Delete a notification
The system SHALL let the user delete a notification that is not in a running session, removing it from All Notifications and from every session it was attached to.

#### Scenario: Delete from the list
- **WHEN** the user deletes a notification via a `…` menu, a context menu, or the Delete key in All Notifications
- **THEN** it disappears from All Notifications and from every session

### Requirement: Local persistence
The system SHALL store notifications, sessions, and which notifications are attached to each session on the device only, and they SHALL remain after the app quits and relaunches.

#### Scenario: Survives relaunch
- **GIVEN** the user created, edited, deleted, attached, or detached notifications
- **WHEN** the app is quit and reopened
- **THEN** the list, the sessions, and their attached sets reflect the last saved state, and no session is running

### Requirement: Attach notifications to a session
The system SHALL let the user attach notifications to a session, by creating them in its view or from the Add to Session menu, and detach them in its view, unless it is running.

#### Scenario: Attach a notification
- **WHEN** the user attaches a saved notification to a session
- **THEN** it appears in that session and is not scheduled

#### Scenario: Detach a notification
- **GIVEN** the session is not running
- **WHEN** the user removes a notification from it
- **THEN** it is removed from that session only and stays in All Notifications

#### Scenario: Same notification in several sessions
- **GIVEN** a notification is attached to "Work"
- **WHEN** the user adds it to "Home"
- **THEN** it is attached to both sessions

#### Scenario: Another session is edited during a run
- **GIVEN** "Work" is running
- **WHEN** the user attaches to or detaches from "Home"
- **THEN** only "Home" changes and the deliveries of "Work" are unaffected

### Requirement: Start a session
The system SHALL provide a Start button that schedules every notification attached to the selected session to repeat every interval minutes, first firing one interval after Start is pressed. Start SHALL be unavailable when that session has no notification or any session is running. At most one session SHALL run at a time.

#### Scenario: Session starts
- **GIVEN** the selected session has three notifications and permission is granted
- **WHEN** the user presses Start
- **THEN** that session is running, each of its notifications is scheduled at its own interval, and the Start button is replaced by Stop

#### Scenario: Notifications repeat
- **GIVEN** a notification with an interval of 5 minutes is in a running session
- **WHEN** 5 minutes elapse, and again after each further 5 minutes
- **THEN** a system notification with its title and message is shown each time

#### Scenario: Shown while app is frontmost
- **WHEN** a delivery occurs while Chelbo is the active app
- **THEN** the notification is still presented

#### Scenario: Nothing attached
- **WHEN** the selected session has no notifications
- **THEN** the Start button is disabled

#### Scenario: Repeat alerts while the earlier one is not dismissed
- **GIVEN** a running session whose notification was delivered and left in Notification Center
- **WHEN** the next interval elapses
- **THEN** it alerts again, and Notification Center holds at most one entry for it

#### Scenario: First delivery alerts despite a leftover
- **GIVEN** an entry from an earlier session is still in Notification Center
- **WHEN** the user presses Start and one interval elapses
- **THEN** the notification alerts

#### Scenario: Only the selected session is scheduled
- **GIVEN** "Work" and "Home" have different notifications
- **WHEN** the user starts "Home"
- **THEN** only the notifications of "Home" are scheduled

#### Scenario: Another session is already running
- **GIVEN** "Work" is running
- **WHEN** the user selects "Home"
- **THEN** "Home" cannot be started and the screen names "Work" as the running session

### Requirement: Stop a session
The system SHALL provide a Stop button while a session is running, whichever session is selected, that ends the running session and cancels all of its scheduled notifications.

#### Scenario: Stop cancels deliveries
- **GIVEN** a session is running
- **WHEN** the user presses Stop
- **THEN** no further deliveries occur, the session is not running, and Start is available again

#### Scenario: Stop while viewing another session
- **GIVEN** "Work" is running and "Home" is selected
- **WHEN** the user presses Stop
- **THEN** "Work" stops and "Home" can be started

### Requirement: Session ends when the app quits
The system SHALL cancel all scheduled notifications when the app quits, and a session SHALL never be running after launch.

#### Scenario: Quit cancels deliveries
- **GIVEN** a session is running
- **WHEN** the user quits the app
- **THEN** no further deliveries occur

#### Scenario: Leftovers cleaned on launch
- **GIVEN** the app ended without quitting normally while a session ran
- **WHEN** the app is next launched
- **THEN** any leftover scheduled notifications are cancelled and no session is running

### Requirement: Notifications are locked while a session runs
The system SHALL NOT allow notifications in the running session to be paused, stopped individually, detached from it, edited, or deleted until it is stopped. No notification SHALL be attached to the running session.

#### Scenario: Controls disabled during session
- **GIVEN** a session is running
- **WHEN** the user views a notification of the running session
- **THEN** its edit and delete controls are disabled in every view, its detach control is disabled for the running session, and only Stop ends it

#### Scenario: Unattached notifications stay editable
- **GIVEN** a session is running
- **WHEN** the user edits or deletes a notification that is not in the running session
- **THEN** the action succeeds and the session is unaffected

### Requirement: Notification cap warning
The system SHALL show an info block explaining the macOS limit of 64 scheduled notifications only when the selected session has more than 60 notifications, and SHALL NOT attach a notification to a session beyond 64.

#### Scenario: No warning at or below 60
- **WHEN** the selected session has 60 or fewer notifications
- **THEN** no cap information is shown

#### Scenario: Warning above 60
- **WHEN** the user attaches the 61st notification to a session
- **THEN** an info block appears stating the limit of 64 and how many remain

#### Scenario: Attach beyond the limit refused
- **GIVEN** a session has 64 notifications
- **WHEN** the user tries to attach another to it
- **THEN** it is not attached and the info block explains why

#### Scenario: Limit is per session
- **GIVEN** "Work" has 64 notifications and "Home" has none
- **WHEN** the user selects "Home" and attaches a notification
- **THEN** it is attached

### Requirement: Test a notification
The system SHALL provide "Send Test" in the create and edit sheet and "Send Test Notification" in every notification menu, which immediately shows that notification as a system notification, independent of any session.

#### Scenario: Test from the list
- **WHEN** the user sends a test from a notification menu, including while a session is running
- **THEN** a system notification with that name and message appears immediately, and the session and cap count are unaffected

#### Scenario: Test from the form
- **WHEN** the user presses Send Test while creating or editing, before saving
- **THEN** a notification with the name and message currently entered appears immediately, and nothing is saved or scheduled

#### Scenario: Test needs a valid title
- **WHEN** the name in the sheet is empty
- **THEN** Send Test is disabled

### Requirement: Notification permission
The system SHALL request notification permission when the user first presses Start or Test, and SHALL tell the user when permission is denied.

#### Scenario: Permission denied
- **WHEN** the user has denied notification permission
- **THEN** the screen shows a notice that notifications will not be delivered, with a way to open System Settings, while notifications can still be created, stored, and attached

### Requirement: Duplicate a notification
The system SHALL let the user duplicate notifications. A copy SHALL have the same message and interval and the name of the original followed by " copy". Duplicating SHALL NOT schedule anything.

#### Scenario: Duplicate from All Notifications
- **WHEN** the user duplicates "Carbs" in All Notifications
- **THEN** "Carbs copy" appears, attached to no session

#### Scenario: Duplicate from a session view
- **GIVEN** "Ride" is not running and has room
- **WHEN** the user duplicates one of its notifications there
- **THEN** the copy is attached to "Ride"

#### Scenario: Session cannot take the copy
- **WHEN** the viewed session is running or full
- **THEN** Duplicate is disabled in that view
