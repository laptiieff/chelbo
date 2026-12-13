# Spec Delta

## MODIFIED Requirements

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
