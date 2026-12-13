# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Delete a notification
The system SHALL let the user delete a notification that is not in a running session, removing it from All Notifications and from every session it was attached to.

#### Scenario: Delete from the list
- **WHEN** the user deletes a notification via a `…` menu, a context menu, or the Delete key in All Notifications
- **THEN** it disappears from All Notifications and from every session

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
