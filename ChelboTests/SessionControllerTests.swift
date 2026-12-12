import Foundation
import SwiftData
import Testing
@testable import Chelbo

final class FakeScheduler: NotificationScheduling {
    var status: NotificationAuthorization = .authorized
    var statusAfterRequest: NotificationAuthorization = .authorized
    var scheduled: [ScheduledNotification] = []
    var presented: [(title: String, message: String)] = []
    var cancelAllCount = 0
    var requestCount = 0
    var failScheduling = false
    var deliveredList: [DeliveredNotification] = []
    var removedIDs: [UUID] = []
    var events: [String] = []

    struct Failure: Error {}

    func authorizationStatus() async -> NotificationAuthorization { status }

    func requestAuthorization() async -> NotificationAuthorization {
        requestCount += 1
        status = statusAfterRequest
        return status
    }

    func schedule(_ notification: ScheduledNotification) async throws {
        if failScheduling { throw Failure() }
        events.append("schedule")
        scheduled.removeAll { $0.id == notification.id }
        scheduled.append(notification)
    }

    func cancelAll() {
        cancelAllCount += 1
        scheduled.removeAll()
    }

    func presentNow(title: String, message: String) async throws {
        presented.append((title, message))
    }

    func delivered() async -> [DeliveredNotification] { deliveredList }

    func removeDelivered(ids: [UUID]) {
        events.append("removeDelivered")
        removedIDs.append(contentsOf: ids)
        deliveredList.removeAll { ids.contains($0.id) }
    }
}

struct SessionControllerTests {
    private let scheduler = FakeScheduler()
    private let controller: SessionController
    private let context: ModelContext

    init() throws {
        controller = SessionController(scheduler: scheduler)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        context = ModelContext(try ModelContainer(for: IntervalNotification.self, configurations: config))
    }

    private func make(_ title: String, minutes: Int = 5, attached: Bool = false) -> IntervalNotification {
        let item = IntervalNotification(title: title, intervalMinutes: minutes, isAttached: attached)
        context.insert(item)
        return item
    }

    // MARK: Scheduling

    @Test func editingNeverSchedules() {
        let item = make("A")
        controller.update(item, with: NotificationDraft(title: "B", intervalMinutes: 9))
        #expect(scheduler.scheduled.isEmpty)
        #expect(!controller.isRunning)
    }

    @Test func startSchedulesOnlyAttached() async {
        let a = make("A", minutes: 5, attached: true)
        let b = make("B", minutes: 10, attached: true)
        _ = make("C", attached: false)

        let started = await controller.start(attached: [a, b])

        #expect(started)
        #expect(controller.isRunning)
        #expect(scheduler.scheduled.map(\.intervalMinutes).sorted() == [5, 10])
        #expect(Set(scheduler.scheduled.map(\.id)) == [a.id, b.id])
    }

    @Test func startWithNothingAttachedDoesNothing() async {
        #expect(await controller.start(attached: []) == false)
        #expect(!controller.isRunning)
    }

    @Test func stopCancelsEverything() async {
        let a = make("A", attached: true)
        await controller.start(attached: [a])
        controller.stop()
        #expect(!controller.isRunning)
        #expect(scheduler.scheduled.isEmpty)
        #expect(scheduler.cancelAllCount == 1)
    }

    @Test func failedStartRollsBack() async {
        scheduler.failScheduling = true
        let a = make("A", attached: true)
        #expect(await controller.start(attached: [a]) == false)
        #expect(!controller.isRunning)
        #expect(controller.errorMessage != nil)
        #expect(scheduler.cancelAllCount == 1)
    }

    // MARK: Repeat cleanup

    @Test func startRemovesLeftoversBeforeScheduling() async {
        let a = make("A", attached: true)
        await controller.start(attached: [a])
        #expect(scheduler.events == ["removeDelivered", "schedule"])
        #expect(scheduler.removedIDs == [a.id])
    }

    @Test(arguments: [(age: 49.0, removed: false), (age: 50.0, removed: true), (age: 90.0, removed: true)])
    func removesDeliveredOnlyShortlyBeforeRepeat(age: Double, removed: Bool) async {
        let a = make("A", minutes: 1, attached: true)
        await controller.start(attached: [a])
        scheduler.removedIDs = []
        let now = Date.now
        scheduler.deliveredList = [DeliveredNotification(id: a.id, date: now.addingTimeInterval(-age))]

        await controller.removeStaleDelivered(now: now)

        #expect(scheduler.removedIDs == (removed ? [a.id] : []))
    }

    @Test func ignoresNotificationsOutsideTheSession() async {
        let a = make("A", attached: true)
        await controller.start(attached: [a])
        scheduler.removedIDs = []
        scheduler.deliveredList = [DeliveredNotification(id: UUID(), date: .distantPast)]

        await controller.removeStaleDelivered()

        #expect(scheduler.removedIDs.isEmpty)
    }

    @Test func nothingIsRemovedAfterStop() async {
        let a = make("A", attached: true)
        await controller.start(attached: [a])
        controller.stop()
        scheduler.removedIDs = []
        scheduler.deliveredList = [DeliveredNotification(id: a.id, date: .distantPast)]

        await controller.removeStaleDelivered()

        #expect(scheduler.removedIDs.isEmpty)
    }

    // MARK: Lock

    @Test func attachedNotificationsAreLockedWhileRunning() async {
        let attached = make("A", attached: true)
        let free = make("B", attached: false)
        await controller.start(attached: [attached])

        #expect(!controller.update(attached, with: NotificationDraft(title: "X")))
        #expect(!controller.delete(attached, in: context))
        #expect(!controller.detach(attached))
        #expect(!controller.attach(free, attachedCount: 1))
        #expect(attached.title == "A")
        #expect(attached.isAttached)
        #expect(!free.isAttached)
    }

    @Test func unattachedNotificationsStayEditableWhileRunning() async {
        let attached = make("A", attached: true)
        let free = make("B")
        await controller.start(attached: [attached])

        #expect(controller.update(free, with: NotificationDraft(title: "B2")))
        #expect(free.title == "B2")
        #expect(controller.delete(free, in: context))
    }

    @Test func lockReleasesAfterStop() async {
        let attached = make("A", attached: true)
        await controller.start(attached: [attached])
        controller.stop()
        #expect(controller.detach(attached))
        #expect(!attached.isAttached)
    }

    @Test func invalidDraftIsRejected() {
        let item = make("A")
        #expect(!controller.update(item, with: NotificationDraft(title: " ")))
        #expect(item.title == "A")
    }

    // MARK: Cap

    @Test func capInfoHiddenUntilAboveSixty() {
        #expect(controller.capInfo(attachedCount: 0) == nil)
        #expect(controller.capInfo(attachedCount: 60) == nil)
        #expect(controller.capInfo(attachedCount: 61) == SessionController.CapInfo(attachedCount: 61))
        #expect(controller.capInfo(attachedCount: 61)?.remaining == 3)
        #expect(controller.capInfo(attachedCount: 64)?.isAtLimit == true)
    }

    @Test func attachRefusedAtLimit() {
        let items = (0..<65).map { make("N\($0)") }
        for (index, item) in items.prefix(64).enumerated() {
            #expect(controller.attach(item, attachedCount: index))
        }
        #expect(!controller.attach(items[64], attachedCount: 64))
        #expect(!items[64].isAttached)
    }

    // MARK: Test button

    @Test func testShowsImmediatelyWithoutScheduling() async {
        await controller.test(title: "Hello", message: "World")
        #expect(scheduler.presented.count == 1)
        #expect(scheduler.presented[0].title == "Hello")
        #expect(scheduler.scheduled.isEmpty)
        #expect(!controller.isRunning)
    }

    @Test func testWorksWhileSessionRuns() async {
        let a = make("A", attached: true)
        await controller.start(attached: [a])
        await controller.test(title: "T", message: "")
        #expect(controller.isRunning)
        #expect(scheduler.scheduled.count == 1)
        #expect(scheduler.presented.count == 1)
    }

    // MARK: Permission

    @Test func startRequestsAuthorizationWhenUndetermined() async {
        scheduler.status = .notDetermined
        let a = make("A", attached: true)
        await controller.start(attached: [a])
        #expect(scheduler.requestCount == 1)
        #expect(controller.authorization == .authorized)
    }

    @Test func deniedPermissionIsReported() async {
        scheduler.status = .denied
        let a = make("A", attached: true)
        await controller.start(attached: [a])
        #expect(controller.authorization == .denied)
        #expect(scheduler.requestCount == 0)
    }
}
