# Spec Delta

## ADDED Requirements

### Requirement: Change the interval of an attached notification
The system SHALL let the user change the interval of a notification in a session that is not running. The change SHALL affect that session only and SHALL follow the same range rules as attaching.

#### Scenario: Change in one session
- **GIVEN** "Water" repeats every 20 minutes in "Ride" and every 45 in "Work"
- **WHEN** the user changes its interval in "Ride" to 10
- **THEN** "Ride" shows 10 minutes and "Work" still shows 45

#### Scenario: Change while another session runs the notification
- **GIVEN** "Work" is running and contains "Water"
- **WHEN** the user changes the interval of "Water" in "Ride"
- **THEN** the change is saved and the deliveries of "Work" are unaffected

#### Scenario: Invalid interval
- **WHEN** the entered interval is not a whole number between 1 and 10080 minutes
- **THEN** the change is not saved and the allowed range is indicated

## MODIFIED Requirements

### Requirement: Create a notification
The system SHALL let the user create a notification by entering a name and an optional message, confirmed with "Add". An interval SHALL be asked only when the notification is being attached to a session as it is created. Saving SHALL NOT schedule delivery.

#### Scenario: Valid notification is saved
- **WHEN** the user enters a non-empty name, not creating from a session, and confirms
- **THEN** the notification is saved without an interval and appears in All Notifications, and nothing is scheduled

#### Scenario: Created into a session
- **WHEN** the user creates a notification for a session that can take it, entering a name and an interval of 1 or more minutes
- **THEN** it is saved and attached to that session with that interval, and nothing is scheduled

#### Scenario: Session cannot take it
- **WHEN** the New Notification command is used while the viewed session is running or full
- **THEN** no interval is asked and the notification is saved unattached

#### Scenario: Empty title is rejected
- **WHEN** the name is empty or only whitespace
- **THEN** the system prevents saving and indicates that a name is required

#### Scenario: Invalid interval is rejected
- **WHEN** an interval is asked and it is not a whole number between 1 and 10080 minutes
- **THEN** the system prevents saving and indicates the allowed range

### Requirement: List saved notifications
The system SHALL show every previously created notification in All Notifications, newest first, displaying its name, its message and, for each session containing it, the session's name and interval.

#### Scenario: Existing notifications shown on launch
- **GIVEN** notifications were created in an earlier session of the app
- **WHEN** the user opens All Notifications
- **THEN** all of them are listed with their name and message

#### Scenario: Notification without a message
- **WHEN** a listed notification has an empty message
- **THEN** only its name is shown, with no placeholder in place of the message

#### Scenario: No notifications yet
- **WHEN** no notifications exist
- **THEN** All Notifications shows an empty state that prompts the user to create one

### Requirement: Edit a notification
The system SHALL let the user change the title and message of a notification that is not in a running session. The change SHALL apply in every session containing it and SHALL NOT change any interval.

#### Scenario: Edit is saved
- **WHEN** the user changes a field and confirms
- **THEN** every list shows the updated values and each session keeps its interval

#### Scenario: Edit is validated
- **WHEN** the user edits a notification to an empty title
- **THEN** the change is not saved and the same validation message as on creation is shown

### Requirement: Local persistence
The system SHALL store notifications, sessions, which notifications are attached to each session, and the interval of each attachment on the device only, and they SHALL remain after the app quits and relaunches.

#### Scenario: Survives relaunch
- **GIVEN** the user created, edited, deleted, attached, detached, or changed an interval
- **WHEN** the app is quit and reopened
- **THEN** the list, the sessions, their attached sets and intervals reflect the last saved state, and no session is running

### Requirement: Attach notifications to a session
The system SHALL let the user attach notifications to a session that is not running, by creating them in its view or from the Add to Session menu, and detach them in its view. Attaching SHALL require an interval in whole minutes from 1 to 10080, which belongs to that attachment only.

#### Scenario: Attach a notification
- **WHEN** the user chooses a session for a saved notification, enters an interval and confirms
- **THEN** it appears in that session with that interval and is not scheduled

#### Scenario: Attaching is cancelled
- **WHEN** the user chooses a session and cancels the interval prompt
- **THEN** nothing is attached

#### Scenario: Detach a notification
- **GIVEN** the session is not running
- **WHEN** the user removes a notification from it
- **THEN** it is removed from that session only, with its interval there, and stays in All Notifications

#### Scenario: Same notification in several sessions
- **GIVEN** a notification is attached to "Work" every 30 minutes
- **WHEN** the user adds it to "Home" every 5 minutes
- **THEN** it is attached to both sessions, each with its own interval

#### Scenario: One attachment per session
- **GIVEN** a notification is already attached to "Work"
- **WHEN** the user opens Add to Session for it
- **THEN** "Work" cannot be chosen again

#### Scenario: Another session is edited during a run
- **GIVEN** "Work" is running
- **WHEN** the user attaches to or detaches from "Home"
- **THEN** only "Home" changes and the deliveries of "Work" are unaffected

### Requirement: Start a session
The system SHALL provide a Start button that schedules every notification attached to the selected session to repeat at its interval in that session, first firing one interval after Start is pressed. Start SHALL be unavailable when that session has no notification or any session is running. At most one session SHALL run at a time.

#### Scenario: Session starts
- **GIVEN** the selected session has three notifications and permission is granted
- **WHEN** the user presses Start
- **THEN** that session is running, each of its notifications is scheduled at its interval in that session, and the Start button is replaced by Stop

#### Scenario: Interval of the started session is used
- **GIVEN** "Water" repeats every 20 minutes in "Ride" and every 45 in "Work"
- **WHEN** the user starts "Work"
- **THEN** "Water" is scheduled every 45 minutes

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

### Requirement: Notifications are locked while a session runs
The system SHALL NOT allow notifications in the running session to be paused, stopped individually, detached from it, edited, or deleted, or their interval in it changed, until it is stopped. No notification SHALL be attached to the running session.

#### Scenario: Controls disabled during session
- **GIVEN** a session is running
- **WHEN** the user views a notification of the running session
- **THEN** its edit and delete controls are disabled in every view, its detach and interval controls are disabled for the running session, and only Stop ends it

#### Scenario: Unattached notifications stay editable
- **GIVEN** a session is running
- **WHEN** the user edits or deletes a notification that is not in the running session
- **THEN** the action succeeds and the session is unaffected

### Requirement: Duplicate a notification
The system SHALL let the user duplicate notifications. A copy SHALL have the same message as the original and its name followed by " copy". A copy made in a session view SHALL be attached there with the original's interval in that session. Duplicating SHALL NOT schedule anything.

#### Scenario: Duplicate from All Notifications
- **WHEN** the user duplicates "Carbs" in All Notifications
- **THEN** "Carbs copy" appears, attached to no session

#### Scenario: Duplicate from a session view
- **GIVEN** "Ride" is not running, has room, and repeats "Carbs" every 25 minutes
- **WHEN** the user duplicates "Carbs" there
- **THEN** "Carbs copy" is attached to "Ride" every 25 minutes

#### Scenario: Session cannot take the copy
- **WHEN** the viewed session is running or full
- **THEN** Duplicate is disabled in that view
