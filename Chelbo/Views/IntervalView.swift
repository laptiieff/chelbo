import SwiftUI

/// Why an interval is being asked for.
enum IntervalRequest: Identifiable {
    case attach([IntervalNotification], NotificationSession)
    case change(IntervalNotification, NotificationSession)

    var id: String {
        switch self {
        case .attach(let notifications, let session):
            "attach \(session.id) \(notifications.map(\.id))"
        case .change(let notification, let session):
            "change \(session.id) \(notification.id)"
        }
    }
}

/// Asks how often notifications repeat in a session.
struct IntervalView: View {
    let request: IntervalRequest

    @Environment(\.dismiss) private var dismiss
    @Environment(SessionController.self) private var session

    @State private var minutes: Int

    init(request: IntervalRequest) {
        self.request = request
        switch request {
        case .attach:
            _minutes = State(initialValue: IntervalRule.defaultMinutes)
        case .change(let notification, let viewed):
            _minutes = State(initialValue: viewed.entry(for: notification)?.intervalMinutes
                ?? IntervalRule.defaultMinutes)
        }
    }

    private var heading: String {
        switch request {
        case .attach(_, let target): String(localized: "Add to “\(target.name)”")
        case .change(_, let target): String(localized: "Interval in “\(target.name)”")
        }
    }

    private var confirmTitle: LocalizedStringKey {
        switch request {
        case .attach: "Add"
        case .change: "Save"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(heading)
                .font(.title3.bold())

            Form {
                IntervalField(minutes: $minutes)
            }
            .textFieldStyle(.roundedBorder)
            .controlSize(.large)

            if !IntervalRule.isValid(minutes) {
                Label(IntervalRule.message, systemImage: "exclamationmark.circle")
                    .foregroundStyle(.red)
                    .font(.callout)
            }

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(confirmTitle, action: save)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!IntervalRule.isValid(minutes))
            }
            .buttonBorderShape(.capsule)
            .controlSize(.large)
        }
        .padding(20)
        .frame(width: 400)
    }

    private func save() {
        guard IntervalRule.isValid(minutes) else { return }
        switch request {
        case .attach(let notifications, let target):
            // Those already there, or past the limit, are left as they are.
            for notification in notifications {
                session.attach(notification, to: target, every: minutes)
            }
        case .change(let notification, let target):
            guard session.changeInterval(of: notification, in: target, to: minutes) else { return }
        }
        dismiss()
    }
}
