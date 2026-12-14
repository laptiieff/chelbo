import Foundation
import SwiftData
import Testing
@testable import Chelbo

struct PersistenceTests {
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: IntervalNotification.self, NotificationSession.self, SessionEntry.self, configurations: config))
    }

    @Test func insertAndFetch() throws {
        let context = try makeContext()
        context.insert(IntervalNotification(title: "Stretch", message: "Stand up", intervalMinutes: 30))
        try context.save()

        let items = try context.fetch(FetchDescriptor<IntervalNotification>())
        #expect(items.count == 1)
        #expect(items[0].title == "Stretch")
        #expect(items[0].intervalMinutes == 30)
        #expect(!items[0].isAttached)
    }

    @Test func fetchesNewestFirst() throws {
        let context = try makeContext()
        context.insert(IntervalNotification(title: "Old", createdAt: Date(timeIntervalSince1970: 100)))
        context.insert(IntervalNotification(title: "New", createdAt: Date(timeIntervalSince1970: 200)))
        try context.save()

        let descriptor = FetchDescriptor<IntervalNotification>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        #expect(try context.fetch(descriptor).map(\.title) == ["New", "Old"])
    }

    @Test func updateAndAttachmentPersist() throws {
        let context = try makeContext()
        let item = IntervalNotification(title: "A")
        context.insert(item)
        item.apply(NotificationDraft(title: " B ", message: "m"))
        item.isAttached = true
        try context.save()

        let fetched = try #require(try context.fetch(FetchDescriptor<IntervalNotification>()).first)
        #expect(fetched.title == "B")
        #expect(fetched.message == "m")
        #expect(fetched.isAttached)
    }

    @Test func delete() throws {
        let context = try makeContext()
        let item = IntervalNotification(title: "Temp")
        context.insert(item)
        context.delete(item)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<IntervalNotification>()).isEmpty)
    }

    private func link(
        _ notification: IntervalNotification,
        _ session: NotificationSession,
        every minutes: Int,
        in context: ModelContext
    ) {
        let entry = SessionEntry(intervalMinutes: minutes)
        context.insert(entry)
        entry.session = session
        entry.notification = notification
    }

    @Test func eachSessionKeepsItsOwnInterval() throws {
        let context = try makeContext()
        let item = IntervalNotification(title: "A")
        let work = NotificationSession(name: "Work")
        let home = NotificationSession(name: "Home")
        context.insert(item)
        context.insert(work)
        context.insert(home)
        link(item, work, every: 45, in: context)
        link(item, home, every: 20, in: context)
        try context.save()

        let fresh = ModelContext(context.container)
        #expect(try intervals(in: fresh) == ["Work": ["A": 45], "Home": ["A": 20]])
        let fetched = try #require(try fresh.fetch(FetchDescriptor<IntervalNotification>()).first)
        #expect(Set(fetched.entries.compactMap(\.session?.name)) == ["Work", "Home"])
    }

    @Test func deletingEitherSideRemovesItsEntries() throws {
        let context = try makeContext()
        let keep = IntervalNotification(title: "Keep")
        let drop = IntervalNotification(title: "Drop")
        let work = NotificationSession(name: "Work")
        let home = NotificationSession(name: "Home")
        context.insert(keep)
        context.insert(drop)
        context.insert(work)
        context.insert(home)
        link(keep, work, every: 5, in: context)
        link(drop, work, every: 6, in: context)
        link(keep, home, every: 7, in: context)
        try context.save()

        context.delete(drop)
        context.delete(home)
        try context.save()

        let fresh = ModelContext(context.container)
        #expect(try intervals(in: fresh) == ["Work": ["Keep": 5]])
        #expect(try fresh.fetchCount(FetchDescriptor<SessionEntry>()) == 1)
        #expect(try fresh.fetch(FetchDescriptor<IntervalNotification>()).map(\.title) == ["Keep"])
    }

    /// Notification intervals by title, per session name.
    private func intervals(in context: ModelContext) throws -> [String: [String: Int]] {
        let sessions = try context.fetch(FetchDescriptor<NotificationSession>())
        return Dictionary(uniqueKeysWithValues: sessions.map { session in
            (session.name, Dictionary(uniqueKeysWithValues: session.entries.compactMap { entry in
                entry.notification.map { ($0.title, entry.intervalMinutes) }
            }))
        })
    }

    // MARK: Interval carry-over

    @Test func intervalCarryOverGivesEveryAttachmentTheOldInterval() throws {
        let context = try makeContext()
        let shared = IntervalNotification(title: "Shared", intervalMinutes: 20)
        let loose = IntervalNotification(title: "Loose", intervalMinutes: 3)
        let ride = NotificationSession(name: "Ride")
        let run = NotificationSession(name: "Run")
        context.insert(shared)
        context.insert(loose)
        context.insert(ride)
        context.insert(run)
        ride.notifications = [shared]
        run.notifications = [shared]
        try context.save()

        try IntervalCarryOver.run(in: context)

        let fresh = ModelContext(context.container)
        #expect(try intervals(in: fresh) == ["Ride": ["Shared": 20], "Run": ["Shared": 20]])
        #expect(try fresh.fetch(FetchDescriptor<NotificationSession>()).allSatisfy { $0.notifications.isEmpty })
        #expect(try fresh.fetch(FetchDescriptor<IntervalNotification>()).first { $0.title == "Loose" }?.entries.isEmpty == true)
    }

    @Test func intervalCarryOverFollowsTheSingleSessionUpgrade() throws {
        let context = try makeContext()
        context.insert(IntervalNotification(title: "In", intervalMinutes: 9, isAttached: true))
        try context.save()

        try SessionCarryOver.run(in: context)
        try IntervalCarryOver.run(in: context)

        #expect(try intervals(in: ModelContext(context.container)) == ["Session": ["In": 9]])
    }

    @Test func intervalCarryOverLeavesLaterChangesAlone() throws {
        let context = try makeContext()
        let item = IntervalNotification(title: "A", intervalMinutes: 20)
        let gone = IntervalNotification(title: "B", intervalMinutes: 30)
        let ride = NotificationSession(name: "Ride")
        context.insert(item)
        context.insert(gone)
        context.insert(ride)
        ride.notifications = [item, gone]
        try IntervalCarryOver.run(in: context)

        for entry in ride.entries {
            if entry.notification?.title == "B" {
                context.delete(entry)
            } else {
                entry.intervalMinutes = 11
            }
        }
        try context.save()
        try IntervalCarryOver.run(in: context)

        #expect(try intervals(in: ModelContext(context.container)) == ["Ride": ["A": 11]])
    }

    // MARK: Carry-over

    @Test func carryOverMovesAttachedIntoSession() throws {
        let context = try makeContext()
        context.insert(IntervalNotification(title: "In", isAttached: true))
        context.insert(IntervalNotification(title: "Out"))
        try context.save()

        try SessionCarryOver.run(in: context)

        let fresh = ModelContext(context.container)
        let session = try #require(try fresh.fetch(FetchDescriptor<NotificationSession>()).first)
        #expect(session.name == "Session")
        #expect(session.notifications.map(\.title) == ["In"])
        #expect(try fresh.fetch(FetchDescriptor<IntervalNotification>()).allSatisfy { !$0.isAttached })
    }

    @Test func carryOverWithNothingAttachedCreatesNoSession() throws {
        let context = try makeContext()
        context.insert(IntervalNotification(title: "Out"))
        try context.save()

        try SessionCarryOver.run(in: context)

        #expect(try context.fetchCount(FetchDescriptor<NotificationSession>()) == 0)
    }

    @Test func carryOverDoesNotRecreateADeletedSession() throws {
        let context = try makeContext()
        context.insert(IntervalNotification(title: "In", isAttached: true))
        try SessionCarryOver.run(in: context)

        for session in try context.fetch(FetchDescriptor<NotificationSession>()) {
            context.delete(session)
        }
        try context.save()
        try SessionCarryOver.run(in: context)

        #expect(try context.fetchCount(FetchDescriptor<NotificationSession>()) == 0)
    }
}
