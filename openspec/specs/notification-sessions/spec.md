# notification-sessions Specification

## Purpose

Lets the user keep several named sessions, each with its own set of attached notifications, and choose which one to start.

## Requirements

### Requirement: Create a session
The system SHALL let the user create any number of sessions, each with a name. A new session SHALL have no attached notifications and SHALL become the selected session.

#### Scenario: Session is created
- **WHEN** the user enters a name that no other session has and confirms
- **THEN** the session is saved, selected, empty, and not running

#### Scenario: Create while a session runs
- **GIVEN** a session is running
- **WHEN** the user creates another session
- **THEN** it is created and selected, and the running session is unaffected

#### Scenario: No sessions yet
- **WHEN** no sessions exist
- **THEN** All Notifications is shown, and the sidebar offers to create a session

### Requirement: Session names are unique
The system SHALL require a session name that is not empty after trimming surrounding whitespace and that differs, ignoring letter case, from every other session's name. The trimmed name SHALL be stored.

#### Scenario: Empty name is rejected
- **WHEN** the name is empty or only whitespace
- **THEN** the system prevents saving and indicates that a name is required

#### Scenario: Duplicate name is rejected
- **GIVEN** a session named "Work" exists
- **WHEN** the user tries to save another session as " work "
- **THEN** the system prevents saving and indicates that the name is already used

### Requirement: Rename a session
The system SHALL let the user rename a session, including the running one, under the same name rules as creation. Renaming SHALL NOT change its attached notifications or its running state.

#### Scenario: Rename is saved
- **WHEN** the user enters a new valid name and confirms
- **THEN** the session is shown under the new name with the same attached notifications

#### Scenario: Change only the letter case
- **WHEN** the user renames "work" to "Work"
- **THEN** the change is saved

### Requirement: Delete a session
The system SHALL let the user delete a session that is not running, after confirmation. Deleting a session SHALL NOT delete any notification.

#### Scenario: Session is deleted
- **WHEN** the user deletes a session and confirms
- **THEN** it is removed, its notifications stay in the list and in other sessions, and another session is selected if one remains

#### Scenario: Running session cannot be deleted
- **GIVEN** a session is running
- **WHEN** that session is selected
- **THEN** its delete control is disabled

### Requirement: Select a session
The system SHALL let the user choose a session, identified by name, in the sidebar. The detail area SHALL show that session. The chosen sidebar item SHALL be remembered across launches.

#### Scenario: Switching sessions
- **GIVEN** sessions "Work" and "Home" have different attached notifications
- **WHEN** the user selects "Home"
- **THEN** the detail area shows the notifications of "Home"

#### Scenario: Selection survives relaunch
- **GIVEN** "Home" is selected
- **WHEN** the app is quit and reopened
- **THEN** "Home" is selected and no session is running

#### Scenario: Selected session is deleted
- **WHEN** the selected session is deleted
- **THEN** another session is selected, or All Notifications if none remains

### Requirement: Carry over the previous single session
When upgrading from a version with a single session, the system SHALL place the previously attached notifications in a session named "Session". This SHALL happen once.

#### Scenario: Attached notifications are kept
- **GIVEN** notifications were attached before the update
- **WHEN** the updated app is first launched
- **THEN** a session named "Session" exists, is selected, and contains exactly those notifications

#### Scenario: Nothing was attached
- **GIVEN** no notification was attached before the update
- **WHEN** the updated app is first launched
- **THEN** no session is created and all notifications are listed

#### Scenario: Deleted carried-over session stays deleted
- **GIVEN** the user deleted the carried-over session
- **WHEN** the app is relaunched
- **THEN** it is not recreated

### Requirement: Carry over intervals to attachments
When upgrading from a version where the interval belonged to the notification, the system SHALL keep every attachment and give it the interval the notification had. This SHALL happen once.

#### Scenario: Shared notification keeps its pace
- **GIVEN** "Water" repeated every 20 minutes and was in "Ride" and "Run" before the update
- **WHEN** the updated app is first launched
- **THEN** both sessions contain "Water" every 20 minutes

#### Scenario: Unattached notification
- **GIVEN** a notification was in no session before the update
- **WHEN** the updated app is first launched
- **THEN** it is listed with its name and message and no interval

#### Scenario: Upgrade from the single session
- **GIVEN** the app is updated from a version with a single session
- **WHEN** it is first launched
- **THEN** the carried-over session contains the attached notifications with their previous intervals

#### Scenario: Later changes are not overwritten
- **GIVEN** the user changed an interval or removed a notification after the update
- **WHEN** the app is relaunched
- **THEN** the change remains
