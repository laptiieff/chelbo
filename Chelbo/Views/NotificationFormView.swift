import SwiftUI
import SwiftData

struct NotificationFormView: View {
    let mode: NotificationFormMode

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(SessionController.self) private var session

    @State private var draft: NotificationDraft
    @State private var intervalMinutes = IntervalRule.defaultMinutes
    @State private var titleEdited = false

    init(mode: NotificationFormMode) {
        self.mode = mode
        switch mode {
        case .new:
            _draft = State(initialValue: NotificationDraft())
        case .edit(let notification):
            _draft = State(initialValue: notification.draft)
        }
    }

    private var heading: LocalizedStringKey {
        switch mode {
        case .new: "New Notification"
        case .edit: "Edit Notification"
        }
    }

    private var confirmTitle: LocalizedStringKey {
        switch mode {
        case .new: "Add"
        case .edit: "Save"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(heading)
                .font(.title3.bold())

            Form {
                TextField("Name:", text: $draft.title)
                    .onChange(of: draft.title) { titleEdited = true }
                TextField("Message:", text: $draft.message, axis: .vertical)
                    .lineLimit(2...4)
                if asksInterval {
                    IntervalField(minutes: $intervalMinutes)
                }
            }
            .textFieldStyle(.roundedBorder)
            .controlSize(.large)

            if !visibleIssues.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(visibleIssues, id: \.self) { issue in
                        Label(issue, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                    }
                }
                .font(.callout)
            }

            HStack {
                Button("Send Test") {
                    Task { await session.test(title: draft.trimmedTitle, message: draft.message) }
                }
                .disabled(!draft.isValid)
                .help("Show this notification now without saving")
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(confirmTitle, action: save)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!draft.isValid || !isIntervalAcceptable)
            }
            .buttonBorderShape(.capsule)
            .controlSize(.large)
        }
        .padding(20)
        .frame(width: 400)
    }

    /// Only a new notification that its session can take gets an interval here.
    private var asksInterval: Bool {
        guard case .new(let target?) = mode else { return false }
        return session.canAdd(to: target)
    }

    private var isIntervalAcceptable: Bool {
        !asksInterval || IntervalRule.isValid(intervalMinutes)
    }

    private var visibleIssues: [String] {
        var issues = draft.issues.filter { $0 != .titleRequired || titleEdited }.map(\.message)
        if !isIntervalAcceptable { issues.append(IntervalRule.message) }
        return issues
    }

    private func save() {
        switch mode {
        case .new(let target):
            guard session.create(draft, for: target, every: intervalMinutes, in: modelContext) != nil else { return }
        case .edit(let notification):
            guard session.update(notification, with: draft) else { return }
        }
        dismiss()
    }
}
