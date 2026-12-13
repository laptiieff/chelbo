import SwiftUI
import SwiftData

enum SessionFormMode: Identifiable {
    case new
    case rename(NotificationSession)

    var id: String {
        switch self {
        case .new: "new"
        case .rename(let session): session.id.uuidString
        }
    }
}

/// Asks for a session name when creating or renaming.
struct SessionNameView: View {
    let mode: SessionFormMode
    let onCreate: (NotificationSession) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(SessionController.self) private var session

    @State private var name: String
    @State private var nameEdited = false

    init(mode: SessionFormMode, onCreate: @escaping (NotificationSession) -> Void) {
        self.mode = mode
        self.onCreate = onCreate
        switch mode {
        case .new: _name = State(initialValue: "")
        case .rename(let renamed): _name = State(initialValue: renamed.name)
        }
    }

    private var heading: LocalizedStringKey {
        switch mode {
        case .new: "New Session"
        case .rename: "Rename Session"
        }
    }

    private var draft: SessionNameDraft {
        switch mode {
        case .new: session.nameDraft(name, in: modelContext)
        case .rename(let renamed): session.nameDraft(name, renaming: renamed, in: modelContext)
        }
    }

    var body: some View {
        let draft = draft
        VStack(spacing: 0) {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .onChange(of: name) { nameEdited = true }
                } header: {
                    Text(heading)
                } footer: {
                    if let issue = draft.issue, issue != .nameRequired || nameEdited {
                        Label(issue.message, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                    }
                }
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save", action: save)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!draft.isValid)
            }
            .padding()
        }
        .frame(width: 360)
    }

    private func save() {
        switch mode {
        case .new:
            guard let created = session.createSession(named: name, in: modelContext) else { return }
            onCreate(created)
        case .rename(let renamed):
            guard session.rename(renamed, to: name, in: modelContext) else { return }
        }
        dismiss()
    }
}
