import SwiftUI

/// Warnings shown above a detail view. Takes no space when there are none.
struct NoticesView: View {
    let cap: SessionController.CapInfo?

    @Environment(SessionController.self) private var session

    var body: some View {
        if session.authorization == .denied || cap != nil || session.errorMessage != nil {
            VStack(alignment: .leading, spacing: 8) {
                if session.authorization == .denied {
                    InfoBlock(
                        systemImage: "bell.slash",
                        text: String(localized: "Notifications are turned off for Chelbo, so they won't be shown."),
                        tint: .orange
                    ) {
                        Button("Open System Settings") { openNotificationSettings() }
                    }
                }
                if let cap {
                    InfoBlock(systemImage: "info.circle", text: capText(cap), tint: .blue)
                }
                if let error = session.errorMessage {
                    InfoBlock(systemImage: "exclamationmark.triangle", text: error, tint: .red)
                }
            }
            .padding([.horizontal, .top], 20)
        }
    }

    private func capText(_ cap: SessionController.CapInfo) -> String {
        if cap.isAtLimit {
            String(localized: "macOS allows at most \(SessionController.systemLimit) scheduled notifications. The session is full, so no more can be added.")
        } else {
            String(localized: "macOS allows at most \(SessionController.systemLimit) scheduled notifications. You can add \(cap.remaining) more.")
        }
    }

    private func openNotificationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }
}

struct InfoBlock<Actions: View>: View {
    let systemImage: String
    let text: String
    let tint: Color
    @ViewBuilder var actions: Actions

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: systemImage).foregroundStyle(tint)
            Text(text)
            Spacer()
            actions
        }
        .font(.callout)
        .padding(10)
        .background(tint.opacity(0.12), in: .rect(cornerRadius: 8))
    }
}

extension InfoBlock where Actions == EmptyView {
    init(systemImage: String, text: String, tint: Color) {
        self.init(systemImage: systemImage, text: text, tint: tint) { EmptyView() }
    }
}
