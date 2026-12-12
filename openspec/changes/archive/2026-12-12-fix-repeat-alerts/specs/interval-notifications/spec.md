# Spec Delta

## MODIFIED Requirements

### Requirement: Start a session
The system SHALL provide a Start button that schedules every attached notification to repeat every interval minutes, first firing one interval after Start is pressed. Start SHALL be unavailable when no notification is attached.

#### Scenario: Session starts
- **GIVEN** three notifications are attached and permission is granted
- **WHEN** the user presses Start
- **THEN** the session is running, each notification is scheduled at its own interval, and the Start button is replaced by Stop

#### Scenario: Notifications repeat
- **GIVEN** a notification with an interval of 5 minutes is in a running session
- **WHEN** 5 minutes elapse, and again after each further 5 minutes
- **THEN** a system notification with its title and message is shown each time

#### Scenario: Shown while app is frontmost
- **WHEN** a delivery occurs while Chelbo is the active app
- **THEN** the notification is still presented

#### Scenario: Nothing attached
- **WHEN** no notifications are attached
- **THEN** the Start button is disabled

#### Scenario: Repeat alerts while the earlier one is not dismissed
- **GIVEN** a running session whose notification was delivered and left in Notification Center
- **WHEN** the next interval elapses
- **THEN** it alerts again, and Notification Center holds at most one entry for it

#### Scenario: First delivery alerts despite a leftover
- **GIVEN** an entry from an earlier session is still in Notification Center
- **WHEN** the user presses Start and one interval elapses
- **THEN** the notification alerts
