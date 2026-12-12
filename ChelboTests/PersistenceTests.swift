import Foundation
import SwiftData
import Testing
@testable import Chelbo

struct PersistenceTests {
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: IntervalNotification.self, configurations: config))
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
}
