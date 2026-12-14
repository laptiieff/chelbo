# main-window Specification

## Purpose

Defines how the main window is organized: sidebar navigation, the view of one session, the table of all notifications, and the menus that act on a notification.

## Requirements

### Requirement: Sidebar navigation
The window SHALL have a sidebar with an "All Notifications" item showing the total number of notifications, and a "Sessions" group listing every session by name with its notification count and a button to create a session. Choosing an item SHALL show it in the detail area. The user SHALL be able to hide and show the sidebar.

#### Scenario: Items and counts
- **GIVEN** two notifications, "Ride" with both and "Run" with one
- **WHEN** the window is shown
- **THEN** the sidebar shows "All Notifications" 2, "Ride" 2 and "Run" 1

#### Scenario: Running session is marked
- **WHEN** "Ride" is running
- **THEN** its sidebar row shows a play indicator instead of the count, whichever item is selected

#### Scenario: Rename and delete from the sidebar
- **WHEN** the user opens the context menu of a session row
- **THEN** it offers renaming and, if that session is not running, deleting it

### Requirement: Session view header
The session view SHALL be titled with the session name, with a title menu to rename or delete the session, a button to add a notification, and the Start or Stop button. While the session is not running the subtitle SHALL state the number of its notifications.

#### Scenario: Subtitle counts notifications
- **WHEN** the session has 0, 1 or 2 notifications and is not running
- **THEN** the subtitle reads "No notifications", "1 notification" or "2 notifications"

#### Scenario: Another session is running
- **GIVEN** "Ride" is running
- **WHEN** the user views "Run"
- **THEN** the header offers a Stop button that names "Ride", and no Start button

### Requirement: Session notification list
The session view SHALL list the session's notifications, newest first, each with its name, its message, "Every N minute(s)" for its interval in this session, and a `…` menu. While the session is not running, a note below the list SHALL say that each notification repeats until the user stops the session or quits Chelbo.

#### Scenario: Stopped session
- **WHEN** a session with notifications is not running
- **THEN** the list and the note are shown

#### Scenario: Message is shown
- **WHEN** a listed notification has a message
- **THEN** the message appears with the name, shortened if it does not fit, with the full text available on hover

#### Scenario: Running session
- **WHEN** the session is running
- **THEN** the note is hidden

#### Scenario: Empty session
- **WHEN** a session has no notifications
- **THEN** the view shows "No Notifications", a hint to add one before starting, an "Add Notification…" button, and a disabled Start button

### Requirement: Notification menu in a session
The `…` menu of a notification, also available as its context menu, SHALL offer Send Test Notification, Edit…, Change Interval…, Duplicate, Remove from Session and Delete. Actions that the lock rules forbid SHALL be disabled.

#### Scenario: Change interval
- **WHEN** the user chooses Change Interval… on a notification of a stopped session
- **THEN** a sheet prefilled with its interval in this session lets the user save a new one or cancel

#### Scenario: Remove from session
- **WHEN** the user chooses Remove from Session on a notification of a stopped session
- **THEN** it leaves this session and stays in All Notifications and in other sessions

#### Scenario: Running session
- **WHEN** the user opens the menu of a notification in the running session
- **THEN** only Send Test Notification is enabled

### Requirement: Adding from a session view
The add button of a session view SHALL open the new notification sheet including the interval, and the saved notification SHALL be attached to that session with it. The button SHALL be disabled while that session is running or is full.

#### Scenario: Added to the viewed session
- **WHEN** the user presses add on "Ride" and confirms a valid notification and interval
- **THEN** it appears in "Ride" with that interval and in All Notifications

#### Scenario: Running session
- **WHEN** "Ride" is running and viewed
- **THEN** its add button is disabled and the New Notification command creates a notification without attaching it

### Requirement: All Notifications table
"All Notifications" SHALL show a table of every notification, newest first, with columns Name, showing the name and message, and Sessions, listing each session that contains it with its interval there. The view SHALL have an add button that creates a notification attached to no session.

#### Scenario: Sessions column
- **GIVEN** "Water" repeats every 20 minutes in "Ride" and every 45 in "Run"
- **WHEN** All Notifications is shown
- **THEN** its Sessions cell reads "Ride (20 min), Run (45 min)"

#### Scenario: Message in the table
- **WHEN** a notification with a message is listed
- **THEN** its Name cell shows the message with the name, shortened if it does not fit, with the full text available on hover

#### Scenario: Stop from All Notifications
- **GIVEN** "Ride" is running
- **WHEN** All Notifications is shown
- **THEN** a Stop button naming "Ride" is available

### Requirement: Notification menu in the table
The context menu of the table SHALL offer Send Test Notification, Edit…, Duplicate (⌘D), an Add to Session submenu, and Delete (⌫), acting on the selected rows. Send Test Notification and Edit… SHALL be available for a single row only.

#### Scenario: Submenu lists sessions
- **WHEN** the user opens Add to Session
- **THEN** every session is listed, those already containing all selected notifications are checked, and checked, running and full sessions cannot be chosen

#### Scenario: Add one
- **WHEN** the user chooses a session for one notification
- **THEN** a sheet asks for the interval, and confirming it attaches the notification

#### Scenario: Add several
- **WHEN** the user selects two notifications, chooses a session and confirms an interval
- **THEN** both are attached to it with that interval, up to the session limit

#### Scenario: Some are already attached
- **GIVEN** one of two selected notifications is already in the chosen session
- **WHEN** the user confirms an interval
- **THEN** only the other is attached with it, and the existing interval is unchanged

### Requirement: Follows system appearance
The window SHALL follow the system's light or dark appearance.

#### Scenario: Appearance changes
- **WHEN** the system switches between light and dark
- **THEN** the window, sheets and menus switch with it and stay legible
