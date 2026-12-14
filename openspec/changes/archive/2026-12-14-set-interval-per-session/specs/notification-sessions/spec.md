# Spec Delta

## ADDED Requirements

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
