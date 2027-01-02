import SwiftUI

struct ContentView: View {
    @State private var color = Color.teal

    var body: some View {
        Form {
            Section("Calendar") {
                // Opens the system's color screen, with an eyedropper and all.
                ColorPicker("Calendar color", selection: $color, supportsOpacity: false)
            }

            Section("Today") {
                EventRow(title: "Dentist", calendar: "Personal", color: color)
                EventRow(title: "Dinner with Sam", calendar: "Personal", color: color)
            }
        }
    }
}

struct EventRow: View {
    let title: String
    let calendar: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Capsule()
                .fill(color)
                .frame(width: 5)
            VStack(alignment: .leading) {
                Text(title)
                // Not everyone can tell colors apart, so the calendar's name is here too.
                Text(calendar)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    ContentView()
}
