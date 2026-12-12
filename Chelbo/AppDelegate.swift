import AppKit

/// Owns the long-lived services and guarantees a session never outlives the app.
final class AppDelegate: NSObject, NSApplicationDelegate {
    let scheduler: UserNotificationScheduler
    let session: SessionController

    override init() {
        let scheduler = UserNotificationScheduler()
        self.scheduler = scheduler
        self.session = SessionController(scheduler: scheduler)
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // No session survives a relaunch: clear anything left by a crash or force-quit.
        scheduler.cancelAll()
    }

    func applicationWillTerminate(_ notification: Notification) {
        session.stop()
    }
}
