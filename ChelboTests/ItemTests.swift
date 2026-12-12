import Foundation
import SwiftData
import Testing
@testable import Chelbo

@MainActor
struct ItemTests {
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Item.self, configurations: config)
        return ModelContext(container)
    }

    @Test func insertAndFetchItem() throws {
        let context = try makeContext()
        context.insert(Item(title: "Hello"))
        try context.save()

        let items = try context.fetch(FetchDescriptor<Item>())
        #expect(items.count == 1)
        #expect(items.first?.title == "Hello")
    }

    @Test func deleteItem() throws {
        let context = try makeContext()
        let item = Item(title: "Temp")
        context.insert(item)
        context.delete(item)
        try context.save()

        #expect(try context.fetch(FetchDescriptor<Item>()).isEmpty)
    }
}
