import SwiftUI

/// The "Repeat every" row of a sheet.
struct IntervalField: View {
    @Binding var minutes: Int

    var body: some View {
        LabeledContent("Repeat every:") {
            HStack {
                TextField("Minutes", value: $minutes, format: .number)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 56)
                Stepper("Minutes", value: $minutes, in: IntervalRule.range)
                    .labelsHidden()
                Text("minutes")
            }
        }
    }
}
