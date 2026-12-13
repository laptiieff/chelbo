import SwiftUI
import SwiftData
import OSLog

@main
struct ChelboApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    private let modelContainer: ModelContainer = {
        do {
            let container = try ModelContainer(for: IntervalNotification.self, NotificationSession.self)
            do {
                try SessionCarryOver.run(in: container.mainContext)
            } catch {
                // The attachment flags are still set, so the next launch retries.
                container.mainContext.rollback()
                Logger().error("Could not carry over the session: \(error)")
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
