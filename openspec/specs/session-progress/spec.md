# session-progress Specification

## Purpose

Shows how a running session is progressing: how long it has been running and when each of its notifications will be delivered next.

## Requirements

### Requirement: Elapsed time
While a session is running, the subtitle of its view SHALL read "Running for" followed by the time since it was started, updated every second, as MM:SS below one hour and H:MM:SS from one hour.

#### Scenario: Under an hour
- **WHEN** 27 minutes and 18 seconds have passed since Start
- **THEN** the subtitle reads "Running for 27:18"

#### Scenario: Over an hour
- **WHEN** 1 hour, 2 minutes and 3 seconds have passed
- **THEN** the subtitle reads "Running for 1:02:03"

#### Scenario: Restart
- **WHEN** the session is stopped and started again
- **THEN** the elapsed time starts from zero

### Requirement: Next delivery countdown
While a session is running, each of its notifications SHALL show "Next in" with the time left until its next delivery and a bar showing how much of the current interval has passed. Both SHALL update every second and restart after each delivery. Time left SHALL use the elapsed time format.

#### Scenario: Partway through an interval
- **GIVEN** a notification repeating every 20 minutes
- **WHEN** the session has run for 27:18
- **THEN** it shows "Next in 12:42" and a bar a little over one third full

#### Scenario: After a delivery
- **WHEN** an interval completes
- **THEN** the countdown returns to the full interval and the bar empties

#### Scenario: Not running
- **WHEN** the session is not running
- **THEN** no countdown or bar is shown
