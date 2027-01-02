import SwiftUI

struct ContentView: View {
    private let service = RainService()
    @State private var days: [Day] = []

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(days) { day in
                        DayRow(day: day)
                    }
                } footer: {
                    // The service is free, and asks to be named.
                    Link("Weather data by Open-Meteo.com", destination: URL(string: "https://open-meteo.com/")!)
                        .font(.footnote)
                }
            }
            .navigationTitle("Rain in Berlin")
            .task { await load() }
        }
    }

    private func load() async {
        do {
            days = try await service.days()
        } catch {
            print("Couldn't load the forecast: \(error)")
        }
    }
}

#Preview {
    ContentView()
}
