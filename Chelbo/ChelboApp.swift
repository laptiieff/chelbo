import SwiftUI
import SwiftData
import OSLog

@main
struct ChelboApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    private let modelContainer: ModelContainer = {
        do {
            let container = try ModelContainer(
                for: IntervalNotification.self, NotificationSession.self, SessionEntry.self
            )
            do {
                try SessionCarryOver.run(in: container.mainContext)
                // After the above, which still writes the old kind of attachment.
                try IntervalCarryOver.run(in: container.mainContext)
            } catch {
                // The old attachments are still in place, so the next launch retries.
                container.mainContext.rollback()
                Logger().error("Could not carry over earlier data: \(error)")
            }
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        Window("Chelbo", id: "main") {
            ContentView()
                .environment(appDelegate.session)
        }
        .modelContainer(modelContainer)
        .defaultSize(width: 900, height: 560)
        .commands {
            NotificationCommands()
        }
    }
}
