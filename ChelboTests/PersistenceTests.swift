import Foundation
import SwiftData
import Testing
@testable import Chelbo

struct PersistenceTests {
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: IntervalNotification.self, NotificationSession.self, configurations: config))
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
        item.apply(NotificationDraft(title: " B ", message: "m", intervalMinutes: 7))
        item.isAttached = true
        try context.save()

        let fetched = try #require(try context.fetch(FetchDescriptor<IntervalNotification>()).first)
        #expect(fetched.title == "B")
        #expect(fetched.intervalMinutes == 7)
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

    @Test func membershipInTwoSessionsPersists() throws {
        let context = try makeContext()
        let item = IntervalNotification(title: "A")
        let work = NotificationSession(name: "Work")
        let home = NotificationSession(name: "Home")
        context.insert(item)
        context.insert(work)
        context.insert(home)
        work.notifications.append(item)
        home.notifications.append(item)
        try context.save()

        let fresh = ModelContext(context.container)
        let sessions = try fresh.fetch(FetchDescriptor<NotificationSession>())
        #expect(sessions.count == 2)
        #expect(sessions.allSatisfy { $0.notifications.map(\.id) == [item.id] })
        let fetched = try #require(try fresh.fetch(FetchDescriptor<IntervalNotification>()).first)
        #expect(Set(fetched.sessions.map(\.name)) == ["Work", "Home"])
    }

    @Test func deletingEitherSideLeavesTheOther() throws {
        let context = try makeContext()
        let keep = IntervalNotification(title: "Keep")
        let drop = IntervalNotification(title: "Drop")
        let work = NotificationSession(name: "Work")
        let home = NotificationSession(name: "Home")
        context.insert(keep)
        context.insert(drop)
        context.insert(work)
        context.insert(home)
        work.notifications = [keep, drop]
        home.notifications = [keep]
        try context.save()

        context.delete(drop)
        context.delete(home)
        try context.save()

        let fresh = ModelContext(context.container)
        let sessions = try fresh.fetch(FetchDescriptor<NotificationSession>())
        #expect(sessions.map(\.name) == ["Work"])
        #expect(sessions.first?.notifications.map(\.title) == ["Keep"])
        #expect(try fresh.fetch(FetchDescriptor<IntervalNotification>()).map(\.title) == ["Keep"])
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
