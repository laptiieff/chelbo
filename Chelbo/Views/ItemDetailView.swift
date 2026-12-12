import SwiftUI
import SwiftData

struct ItemDetailView: View {
    @Bindable var item: Item

    var body: some View {
        Form {
            TextField("Title", text: $item.title)
            LabeledContent("Created", value: item.createdAt.formatted(date: .abbreviated, time: .shortened))
            Section("Notes") {
                TextEditor(text: $item.notes)
                    .font(.body)
                    .frame(minHeight: 160)
            }
        }
        .formStyle(.grouped)
        .navigationTitle(item.title)
    }
}

#Preview {
    ItemDetailView(item: Item(title: "Sample", notes: "Some notes"))
        .modelContainer(for: Item.self, inMemory: true)
}
