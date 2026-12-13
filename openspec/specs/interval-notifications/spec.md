# interval-notifications Specification

## Purpose

Lets the user define notifications that recur at a chosen interval in minutes, stored locally, and run them together as a start/stop session.

## Requirements

### Requirement: Create a notification
The system SHALL let the user create a notification by entering a title, an optional message, and an interval in whole minutes. Saving SHALL NOT schedule delivery.

#### Scenario: Valid notification is saved
- **WHEN** the user enters a non-empty title and an interval of 1 or more minutes and confirms
- **THEN** the notification is saved and appears in the list, and nothing is scheduled

#### Scenario: Empty title is rejected
- **WHEN** the title is empty or only whitespace
- **THEN** the system prevents saving and indicates that a title is required

#### Scenario: Invalid interval is rejected
- **WHEN** the interval is not a whole number between 1 and 10080 minutes
- **THEN** the system prevents saving and indicates the allowed range

### Requirement: List saved notifications
The system SHALL show every previously created notification on the same screen, newest first, displaying its title and interval.

#### Scenario: Existing notifications shown on launch
- **GIVEN** notifications were created in an earlier session of the app
- **WHEN** the user opens the app
- **THEN** all of them are listed with their title and interval

#### Scenario: No notifications yet
- **WHEN** no notifications exist
- **THEN** the screen shows an empty state that prompts the user to create one

### Requirement: Edit a notification
The system SHALL let the user change the title, message, and interval of a notification that is not in a running session.

#### Scenario: Edit is saved
- **WHEN** the user changes a field and confirms
- **THEN** the list shows the updated values

#### Scenario: Edit is validated
- **WHEN** the user edits a notification to an empty title or an out-of-range interval
- **THEN** the change is not saved and the same validation message as on creation is shown

### Requirement: Delete a notification
The system SHALL let the user delete a notification that is not in a running session, removing it from the list and from every session it was attached to.

#### Scenario: Delete from the list
- **WHEN** the user deletes a notification via the toolbar, context menu, or Delete key
- **THEN** it disappears from the list and from every session

### Requirement: Local persistence
The system SHALL store notifications, sessions, and which notifications are attached to each session on the device only, and they SHALL remain after the app quits and relaunches.

#### Scenario: Survives relaunch
- **GIVEN** the user created, edited, deleted, attached, or detached notifications
- **WHEN** the app is quit and reopened
- **THEN** the list, the sessions, and their attached sets reflect the last saved state, and no session is running

### Requirement: Attach notifications to a session
The system SHALL provide a session section at the top of the screen where the user can attach notifications to and detach them from the selected session, unless it is running.

#### Scenario: Attach a notification
- **WHEN** the user attaches a saved notification to the selected session
- **THEN** it appears in that session and is not scheduled

#### Scenario: Detach a notification
- **GIVEN** the selected session is not running
- **WHEN** the user detaches a notification
- **THEN** it is removed from that session only and stays in the list

#### Scenario: Same notification in several sessions
- **GIVEN** a notification is attached to "Work"
- **WHEN** the user selects "Home" and attaches it
- **THEN** it is attached to both sessions

#### Scenario: Another session is edited during a run
- **GIVEN** "Work" is running and "Home" is selected
- **WHEN** the user attaches or detaches a notification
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
The system SHALL provide a Test button in the create and edit form and on every row in the notification list that immediately shows that notification as a system notification, independent of any session.

#### Scenario: Test from the list
- **WHEN** the user presses Test on a row, including while a session is running
- **THEN** a system notification with that title and message appears immediately, and the session and cap count are unaffected

#### Scenario: Test from the form
- **WHEN** the user presses Test while creating or editing, before saving
- **THEN** a notification with the title and message currently entered appears immediately, and nothing is saved or scheduled

#### Scenario: Test needs a valid title
- **WHEN** the form title is empty
- **THEN** the Test button is disabled

### Requirement: Notification permission
The system SHALL request notification permission when the user first presses Start or Test, and SHALL tell the user when permission is denied.

#### Scenario: Permission denied
- **WHEN** the user has denied notification permission
- **THEN** the screen shows a notice that notifications will not be delivered, with a way to open System Settings, while notifications can still be created, stored, and attached
