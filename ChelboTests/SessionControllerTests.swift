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
    /// Runs while the controller is waiting for authorization.
    var whileAuthorizing: (() -> Void)?

    struct Failure: Error {}

    func authorizationStatus() async -> NotificationAuthorization {
        whileAuthorizing?()
        return status
    }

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
        context = ModelContext(try ModelContainer(for: IntervalNotification.self, NotificationSession.self, SessionEntry.self, configurations: config))
    }

    private func make(_ title: String) -> IntervalNotification {
        let item = IntervalNotification(title: title)
        context.insert(item)
        return item
    }

    private func makeSession(
        _ name: String = "Work",
        _ notifications: [IntervalNotification] = [],
        every minutes: Int = 5
    ) -> NotificationSession {
        let session = NotificationSession(name: name)
        context.insert(session)
        for notification in notifications {
            controller.attach(notification, to: session, every: minutes)
        }
        return session
    }

    private func ids(_ session: NotificationSession) -> [UUID] {
        session.entries.compactMap(\.notification?.id)
    }

    // MARK: Scheduling

    @Test func editingNeverSchedules() {
        let item = make("A")
        controller.update(item, with: NotificationDraft(title: "B"))
        #expect(scheduler.scheduled.isEmpty)
        #expect(!controller.isRunning)
    }

    @Test func startSchedulesOnlyTheChosenSession() async {
        let a = make("A")
        let b = make("B")
        let work = makeSession("Work", [a])
        controller.attach(b, to: work, every: 10)
        _ = makeSession("Home", [make("C")])

        let started = await controller.start(work)

        #expect(started)
        #expect(controller.runningSessionID == work.id)
        #expect(scheduler.scheduled.map(\.intervalMinutes).sorted() == [5, 10])
        #expect(Set(scheduler.scheduled.map(\.id)) == [a.id, b.id])
    }

    @Test func emptySessionDoesNotStart() async {
        #expect(await controller.start(makeSession()) == false)
        #expect(!controller.isRunning)
    }

    @Test func onlyOneSessionRunsAtATime() async {
        let work = makeSession("Work", [make("A")])
        let home = makeSession("Home", [make("B")])
        await controller.start(work)

        #expect(await controller.start(home) == false)
        #expect(controller.runningSessionID == work.id)
        #expect(scheduler.scheduled.count == 1)

        controller.stop()
        #expect(await controller.start(home))
        #expect(controller.runningSessionID == home.id)
    }

    @Test func stopCancelsEverything() async {
        await controller.start(makeSession("Work", [make("A")]))
        controller.stop()
        #expect(!controller.isRunning)
        #expect(scheduler.scheduled.isEmpty)
        #expect(scheduler.cancelAllCount == 1)
    }

    @Test func failedStartRollsBack() async {
        scheduler.failScheduling = true
        let a = make("A")
        let work = makeSession("Work", [a])
        #expect(await controller.start(work) == false)
        #expect(!controller.isRunning)
        #expect(controller.errorMessage != nil)
        #expect(scheduler.cancelAllCount == 1)
        #expect(controller.canModify(a))
        #expect(!controller.isLocked(work))
    }

    @Test func changesAreRefusedWhileStarting() async {
        let a = make("A")
        let free = make("B")
        let work = makeSession("Work", [a])
        let home = makeSession("Home", [free])
        var checked = false
        scheduler.whileAuthorizing = {
            checked = true
            #expect(!controller.attach(free, to: work, every: 5))
            #expect(!controller.changeInterval(of: a, in: work, to: 9))
            #expect(!controller.detach(a, from: work))
            #expect(!controller.delete(a, in: context))
            #expect(!controller.delete(work, in: context))
            #expect(controller.startingSessionID == work.id)
        }

        await controller.start(work)

        #expect(checked)
        #expect(controller.startingSessionID == nil)
        #expect(ids(work) == [a.id])
        #expect(ids(home) == [free.id])
    }

    // MARK: Repeat cleanup

    @Test func startRemovesLeftoversBeforeScheduling() async {
        let a = make("A")
        await controller.start(makeSession("Work", [a]))
        #expect(scheduler.events == ["removeDelivered", "schedule"])
        #expect(scheduler.removedIDs == [a.id])
    }

    @Test(arguments: [(age: 49.0, removed: false), (age: 50.0, removed: true), (age: 90.0, removed: true)])
    func removesDeliveredOnlyShortlyBeforeRepeat(age: Double, removed: Bool) async {
        let a = make("A")
        await controller.start(makeSession("Work", [a], every: 1))
        scheduler.removedIDs = []
        let now = Date.now
        scheduler.deliveredList = [DeliveredNotification(id: a.id, date: now.addingTimeInterval(-age))]

        await controller.removeStaleDelivered(now: now)

        #expect(scheduler.removedIDs == (removed ? [a.id] : []))
    }

    @Test func ignoresNotificationsOutsideTheSession() async {
        await controller.start(makeSession("Work", [make("A")]))
        scheduler.removedIDs = []
        scheduler.deliveredList = [DeliveredNotification(id: UUID(), date: .distantPast)]

        await controller.removeStaleDelivered()

        #expect(scheduler.removedIDs.isEmpty)
    }

    @Test func nothingIsRemovedAfterStop() async {
        let a = make("A")
        await controller.start(makeSession("Work", [a]))
        controller.stop()
        scheduler.removedIDs = []
        scheduler.deliveredList = [DeliveredNotification(id: a.id, date: .distantPast)]

        await controller.removeStaleDelivered()

        #expect(scheduler.removedIDs.isEmpty)
    }

    // MARK: Start time

    @Test func startRecordsTheTimeAndStopClearsIt() async {
        let time = Date(timeIntervalSince1970: 500)
        let controller = SessionController(scheduler: scheduler, now: { time })
        #expect(controller.startedAt == nil)

        await controller.start(makeSession("Work", [make("A")]))
        #expect(controller.startedAt == time)

        controller.stop()
        #expect(controller.startedAt == nil)
    }

    @Test func failedStartRecordsNoTime() async {
        scheduler.failScheduling = true
        await controller.start(makeSession("Work", [make("A")]))
        #expect(controller.startedAt == nil)
    }

    // MARK: Create and duplicate

    @Test func createAttachesToTheGivenSession() throws {
        let work = makeSession("Work")
        let item = try #require(controller.create(NotificationDraft(title: " A "), for: work, in: context))
        #expect(item.title == "A")
        #expect(ids(work) == [item.id])
        #expect(work.entries.map(\.intervalMinutes) == [IntervalRule.defaultMinutes])
    }

    @Test func createWithoutSessionLeavesItUnattached() throws {
        let item = try #require(controller.create(NotificationDraft(title: "A"), in: context))
        #expect(item.entries.isEmpty)
        #expect(controller.create(NotificationDraft(title: " "), in: context) == nil)
    }

    @Test func createForARunningSessionSavesWithoutAttaching() async throws {
        let work = makeSession("Work", [make("A")])
        await controller.start(work)

        #expect(controller.create(NotificationDraft(title: "B"), for: work, in: context) != nil)

        #expect(work.entries.count == 1)
        #expect(try context.fetchCount(FetchDescriptor<IntervalNotification>()) == 2)
    }

    @Test func duplicateCopiesAndAttaches() throws {
        let original = make("Carbs")
        original.message = "Eat"
        let work = makeSession("Work", [original], every: 25)

        let copy = try #require(controller.duplicate(original, into: work, in: context))

        #expect(copy.id != original.id)
        #expect(copy.draft == NotificationDraft(title: "Carbs copy", message: "Eat"))
        #expect(work.entry(for: copy)?.intervalMinutes == 25)
        #expect(work.entries.count == 2)
        #expect(controller.duplicate(original, in: context)?.entries.isEmpty == true)
        #expect(scheduler.scheduled.isEmpty)
    }

    @Test func duplicateIsRefusedByARunningOrFullSession() async throws {
        let a = make("A")
        let work = makeSession("Work", [a])
        let full = makeSession("Full", (0..<64).map { make("N\($0)") })
        await controller.start(work)

        #expect(controller.duplicate(a, into: work, in: context) == nil)
        #expect(controller.duplicate(a, into: full, in: context) == nil)
        #expect(!controller.canAdd(to: full))
        #expect(try context.fetchCount(FetchDescriptor<IntervalNotification>()) == 65)
    }

    // MARK: Lock

    @Test func runningSessionIsLocked() async {
        let attached = make("A")
        let free = make("B")
        let work = makeSession("Work", [attached])
        await controller.start(work)

        #expect(!controller.update(attached, with: NotificationDraft(title: "X")))
        #expect(!controller.delete(attached, in: context))
        #expect(!controller.detach(attached, from: work))
        #expect(!controller.attach(free, to: work, every: 5))
        #expect(!controller.changeInterval(of: attached, in: work, to: 9))
        #expect(!controller.delete(work, in: context))
        #expect(attached.title == "A")
        #expect(ids(work) == [attached.id])
        #expect(work.entries.map(\.intervalMinutes) == [5])
    }

    @Test func otherSessionsStayEditableWhileRunning() async {
        let shared = make("A")
        let free = make("B")
        let work = makeSession("Work", [shared])
        let home = makeSession("Home")
        await controller.start(work)

        #expect(controller.attach(shared, to: home, every: 5))
        #expect(controller.attach(free, to: home, every: 5))
        #expect(controller.changeInterval(of: shared, in: home, to: 40))
        #expect(scheduler.scheduled.map(\.intervalMinutes) == [5])
        #expect(controller.detach(shared, from: home))
        #expect(controller.update(free, with: NotificationDraft(title: "B2")))
        #expect(free.title == "B2")
        #expect(controller.delete(free, in: context))
        #expect(home.entries.isEmpty)
        #expect(controller.delete(home, in: context))
        #expect(ids(work) == [shared.id])
        #expect(scheduler.scheduled.map(\.id) == [shared.id])
    }

    @Test func lockReleasesAfterStop() async {
        let attached = make("A")
        let work = makeSession("Work", [attached])
        await controller.start(work)
        controller.stop()
        #expect(controller.canModify(attached))
        #expect(controller.detach(attached, from: work))
        #expect(work.entries.isEmpty)
    }

    @Test func invalidDraftIsRejected() {
        let item = make("A")
        #expect(!controller.update(item, with: NotificationDraft(title: " ")))
        #expect(item.title == "A")
    }

    @Test func deletingANotificationRemovesItFromEverySession() {
        let a = make("A")
        let work = makeSession("Work", [a])
        let home = makeSession("Home", [a])

        #expect(controller.delete(a, in: context))

        #expect(work.entries.isEmpty)
        #expect(home.entries.isEmpty)
    }

    // MARK: Intervals

    @Test func eachSessionSchedulesItsOwnInterval() async {
        let water = make("Water")
        let ride = makeSession("Ride", [water], every: 20)
        let work = makeSession("Work", [water], every: 45)

        await controller.start(work)
        #expect(scheduler.scheduled.map(\.intervalMinutes) == [45])
        controller.stop()

        await controller.start(ride)
        #expect(scheduler.scheduled.map(\.intervalMinutes) == [20])
    }

    @Test func changingAnIntervalAffectsOneSession() {
        let water = make("Water")
        let ride = makeSession("Ride", [water], every: 20)
        let work = makeSession("Work", [water], every: 45)

        #expect(controller.changeInterval(of: water, in: ride, to: 10))

        #expect(ride.entry(for: water)?.intervalMinutes == 10)
        #expect(work.entry(for: water)?.intervalMinutes == 45)
    }

    @Test(arguments: [0, 10081])
    func invalidIntervalsAreRefused(minutes: Int) throws {
        let a = make("A")
        let work = makeSession("Work", [a])
        let home = makeSession("Home")

        #expect(!controller.attach(a, to: home, every: minutes))
        #expect(!controller.changeInterval(of: a, in: work, to: minutes))
        #expect(controller.create(NotificationDraft(title: "B"), for: work, every: minutes, in: context) == nil)

        #expect(home.entries.isEmpty)
        #expect(work.entries.map(\.intervalMinutes) == [5])
        #expect(try context.fetchCount(FetchDescriptor<IntervalNotification>()) == 1)
    }

    @Test func aSessionTakesANotificationOnlyOnce() {
        let a = make("A")
        let work = makeSession("Work", [a])

        #expect(!controller.attach(a, to: work, every: 30))
        #expect(work.entries.map(\.intervalMinutes) == [5])
    }

    // MARK: Session management

    @Test func createTrimsTheName() throws {
        let session = try #require(controller.createSession(named: "  Work \n", in: context))
        #expect(session.name == "Work")
        #expect(session.entries.isEmpty)
    }

    @Test(arguments: ["", "   ", "work", " WORK "])
    func createRefusesInvalidNames(name: String) throws {
        _ = makeSession("Work")
        #expect(controller.createSession(named: name, in: context) == nil)
        #expect(try context.fetchCount(FetchDescriptor<NotificationSession>()) == 1)
    }

    @Test func renameRunningSessionKeepsItRunning() async {
        let a = make("A")
        let work = makeSession("work", [a])
        await controller.start(work)

        #expect(controller.rename(work, to: "Work", in: context))
        #expect(controller.rename(work, to: "Focus", in: context))

        #expect(work.name == "Focus")
        #expect(ids(work) == [a.id])
        #expect(controller.runningSessionID == work.id)
    }

    @Test func renameRefusesInvalidNames() {
        let work = makeSession("Work")
        _ = makeSession("Home")
        #expect(!controller.rename(work, to: "home", in: context))
        #expect(!controller.rename(work, to: " ", in: context))
        #expect(work.name == "Work")
    }

    @Test func deletingASessionKeepsItsNotifications() throws {
        let a = make("A")
        let work = makeSession("Work", [a])
        let home = makeSession("Home", [a])

        #expect(controller.delete(work, in: context))

        #expect(try context.fetchCount(FetchDescriptor<NotificationSession>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<IntervalNotification>()) == 1)
        #expect(ids(home) == [a.id])
        #expect(try context.fetchCount(FetchDescriptor<SessionEntry>()) == 1)
    }

    // MARK: Cap

    @Test func capInfoHiddenUntilAboveSixty() {
        #expect(controller.capInfo(attachedCount: 0) == nil)
        #expect(controller.capInfo(attachedCount: 60) == nil)
        #expect(controller.capInfo(attachedCount: 61) == SessionController.CapInfo(attachedCount: 61))
        #expect(controller.capInfo(attachedCount: 61)?.remaining == 3)
        #expect(controller.capInfo(attachedCount: 64)?.isAtLimit == true)
    }

    @Test func capAppliesPerSession() {
        let items = (0..<65).map { make("N\($0)") }
        let work = makeSession("Work")
        let home = makeSession("Home")
        for item in items.prefix(64) {
            #expect(controller.attach(item, to: work, every: 5))
        }
        #expect(!controller.attach(items[64], to: work, every: 5))
        #expect(work.entries.count == 64)
        #expect(controller.attach(items[64], to: home, every: 5))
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
        await controller.start(makeSession("Work", [make("A")]))
        await controller.test(title: "T", message: "")
        #expect(controller.isRunning)
        #expect(scheduler.scheduled.count == 1)
        #expect(scheduler.presented.count == 1)
    }

    // MARK: Permission

    @Test func startRequestsAuthorizationWhenUndetermined() async {
        scheduler.status = .notDetermined
        await controller.start(makeSession("Work", [make("A")]))
        #expect(scheduler.requestCount == 1)
        #expect(controller.authorization == .authorized)
    }

    @Test func deniedPermissionIsReported() async {
        scheduler.status = .denied
        await controller.start(makeSession("Work", [make("A")]))
        #expect(controller.authorization == .denied)
        #expect(scheduler.requestCount == 0)
    }
}
