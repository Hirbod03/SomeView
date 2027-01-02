import SwiftUI

struct ContentView: View {
    @State private var departure = Date.now
    @State private var returnDate = Date.now

    private var nights: Int {
        // Days aren't always 24 hours long, so let the calendar count them.
        let calendar = Calendar.current
        return calendar.dateComponents([.day],
                                       from: calendar.startOfDay(for: departure),
                                       to: calendar.startOfDay(for: returnDate)).day ?? 0
    }

    var body: some View {
        Form {
            // The range starts today, so a date in the past can't be chosen.
            DatePicker("Departure", selection: $departure, in: Date.now...,
                       displayedComponents: .date)
            DatePicker("Return", selection: $returnDate, in: departure...,
                       displayedComponents: .date)
            LabeledContent("Nights", value: nights, format: .number)
        }
        .datePickerStyle(.compact)
        // The range limits what people choose next, but not a date that's already set.
        .onChange(of: departure) {
            returnDate = max(returnDate, departure)
        }
    }
}

#Preview {
    ContentView()
}
