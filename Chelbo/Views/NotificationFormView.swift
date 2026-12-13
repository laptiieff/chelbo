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
                LabeledContent("Repeat every:") {
                    HStack {
                        TextField("Minutes", value: $draft.intervalMinutes, format: .number)
                            .labelsHidden()
                            .multilineTextAlignment(.trailing)
                            .frame(width: 56)
                        Stepper("Minutes", value: $draft.intervalMinutes, in: NotificationDraft.intervalRange)
                            .labelsHidden()
                        Text("minutes")
                    }
                }
            }
            .textFieldStyle(.roundedBorder)
            .controlSize(.large)

            if !visibleIssues.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(visibleIssues, id: \.message) { issue in
                        Label(issue.message, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                    }
                }
                .font(.callout)
            }

            HStack {
                Button("Send Test") {
                    Task { await session.test(title: draft.trimmedTitle, message: draft.message) }
                }
                .disabled(!draft.isTitleValid)
                .help("Show this notification now without saving")
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(confirmTitle, action: save)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!draft.isValid)
            }
            .buttonBorderShape(.capsule)
            .controlSize(.large)
        }
        .padding(20)
        .frame(width: 400)
    }

    private var visibleIssues: [NotificationDraft.Issue] {
        draft.issues.filter { $0 != .titleRequired || titleEdited }
    }

    private func save() {
        switch mode {
        case .new(let target):
            guard session.create(draft, for: target, in: modelContext) != nil else { return }
        case .edit(let notification):
            guard session.update(notification, with: draft) else { return }
        }
        dismiss()
    }
}
