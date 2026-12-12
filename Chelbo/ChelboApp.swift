import SwiftUI
import SwiftData

@main
struct ChelboApp: App {
    private let modelContainer: ModelContainer = {
        do {
            return try ModelContainer(for: Item.self)
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
        .commands {
            ItemCommands()
        }

        Settings {
            SettingsView()
        }
    }
}
