import SwiftUI

struct SettingsView: View {
    @AppStorage("showItemCount") private var showItemCount = false

    var body: some View {
        TabView {
            Tab("General", systemImage: "gearshape") {
                Form {
                    Toggle("Show item count", isOn: $showItemCount)
                }
                .formStyle(.grouped)
            }
        }
        .scenePadding()
        .frame(width: 450, height: 200)
    }
}

#Preview {
    SettingsView()
}
