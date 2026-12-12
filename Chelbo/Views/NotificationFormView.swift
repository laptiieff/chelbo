import SwiftUI
import SwiftData

struct NotificationFormView: View {
    let mode: NotificationFormMode

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(SessionController.self) private var session

    @State private var draft: NotificationDraft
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

    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section {
                    TextField("Title", text: $draft.title)
                        .onChange(of: draft.title) { titleEdited = true }
                    TextField("Message", text: $draft.message, axis: .vertical)
                        .lineLimit(2...4)
                    LabeledContent("Repeat every") {
                        HStack {
                            TextField("Minutes", value: $draft.intervalMinutes, format: .number)
                                .labelsHidden()
                                .multilineTextAlignment(.trailing)
                                .frame(width: 70)
                            Text("minutes")
                            Stepper("Minutes", value: $draft.intervalMinutes, in: NotificationDraft.intervalRange)
                                .labelsHidden()
                        }
                    }
                } header: {
                    Text(heading)
                } footer: {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(visibleIssues, id: \.message) { issue in
                            Label(issue.message, systemImage: "exclamationmark.circle")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
            .formStyle(.grouped)

            HStack {
                Button("Test", systemImage: "bell.badge") {
                    Task { await session.test(title: draft.trimmedTitle, message: draft.message) }
                }
                .disabled(!draft.isTitleValid)
                .help("Show this notification now without saving")
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save", action: save)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!draft.isValid)
            }
            .padding()
        }
        .frame(width: 440)
    }

    private var visibleIssues: [NotificationDraft.Issue] {
        draft.issues.filter { $0 != .titleRequired || titleEdited }
    }

    private func save() {
        switch mode {
        case .new:
            modelContext.insert(IntervalNotification(draft: draft))
        case .edit(let notification):
            guard session.update(notification, with: draft) else { return }
        }
        dismiss()
    }
}
