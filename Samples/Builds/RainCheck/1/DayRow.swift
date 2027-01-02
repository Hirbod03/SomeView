import SwiftUI

struct DayRow: View {
    let day: Day

    var body: some View {
        LabeledContent {
            Text("\(day.rainChance)%")
                .monospacedDigit()
        } label: {
            Label {
                Text(day.name)
                Text(day.advice)
            } icon: {
                // The words next to it say the same.
                Image(systemName: day.symbol)
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview {
    List {
        DayRow(day: Day(name: "Today", rainChance: 80))
        DayRow(day: Day(name: "Tomorrow", rainChance: 40))
        DayRow(day: Day(name: "In two days", rainChance: 5))
    }
}
