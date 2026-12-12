import SwiftUI
import SwiftData

@main
struct ChelboApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    private let modelContainer: ModelContainer = {
        do {
            return try ModelContainer(for: IntervalNotification.self)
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
        .commands {
            NotificationCommands()
        }
    }
}
