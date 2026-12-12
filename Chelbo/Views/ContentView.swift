import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Item.createdAt, order: .reverse) private var items: [Item]
    @State private var selection: Item.ID?

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach(items) { item in
                    Text(item.title)
                        .lineLimit(1)
                        .contextMenu {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                delete(item)
                            }
                        }
                }
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 240, max: 400)
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView("No Items", systemImage: "tray", description: Text("Press ⌘N to add an item."))
                }
            }
            .onDeleteCommand {
                if let item = items.first(where: { $0.id == selection }) { delete(item) }
            }
            .toolbar {
                ToolbarItem {
                    Button("New Item", systemImage: "plus", action: addItem)
                        .help("Add a new item")
                }
            }
        } detail: {
            if let item = items.first(where: { $0.id == selection }) {
                ItemDetailView(item: item)
            } else {
                ContentUnavailableView("No Selection", systemImage: "sidebar.left", description: Text("Select an item in the sidebar."))
            }
        }
        .frame(minWidth: 640, minHeight: 400)
        .focusedSceneValue(\.addItemAction, AddItemAction(perform: addItem))
    }

    private func addItem() {
        let item = Item()
        modelContext.insert(item)
        selection = item.id
    }

    private func delete(_ item: Item) {
        modelContext.delete(item)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
