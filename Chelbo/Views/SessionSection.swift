import SwiftUI

struct SessionSection: View {
    let notifications: [IntervalNotification]
    @Environment(SessionController.self) private var session

    private var attached: [IntervalNotification] { notifications.filter(\.isAttached) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if session.authorization == .denied {
                InfoBlock(
                    systemImage: "bell.slash",
                    text: String(localized: "Notifications are turned off for Chelbo, so they won't be shown."),
                    tint: .orange
                ) {
                    Button("Open System Settings") { openNotificationSettings() }
                }
            }

            if let cap = session.capInfo(attachedCount: attached.count) {
                InfoBlock(systemImage: "info.circle", text: capText(cap), tint: .blue)
            }

            if let error = session.errorMessage {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .foregroundStyle(.red)
            }

            attachedList
        }
        .padding()
        .background(.background.secondary)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Session")
                    .font(.title2.bold())
                Text(statusText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if session.isRunning {
                Button("Stop", systemImage: "stop.fill") { session.stop() }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.large)
            } else {
                Button("Start", systemImage: "play.fill") {
                    Task { await session.start(attached: attached) }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(attached.isEmpty)
            }
        }
    }

    @ViewBuilder
    private var attachedList: some View {
        if attached.isEmpty {
            Text("Add notifications from the list below to include them in the session.")
                .font(.callout)
                .foregroundStyle(.secondary)
        } else {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(attached) { notification in
                        HStack {
                            Text(notification.title).lineLimit(1)
                            Text("· every \(notification.intervalMinutes) min")
                                .foregroundStyle(.secondary)
                            Spacer()
                            if session.isRunning {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(.secondary)
                                    .help("Locked while the session is running")
                            } else {
                                Button("Remove from session", systemImage: "xmark.circle.fill") {
                                    session.detach(notification)
                                }
                                .labelStyle(.iconOnly)
                                .buttonStyle(.borderless)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .frame(maxHeight: 130)
        }
    }

    private var statusText: String {
        if session.isRunning {
            String(localized: "Running · \(attached.count) scheduled")
        } else if attached.isEmpty {
            String(localized: "Not running")
        } else {
            String(localized: "Not running · \(attached.count) attached")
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
