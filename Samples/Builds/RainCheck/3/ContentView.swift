import SwiftUI

struct ContentView: View {
    // One value for all of it, so the screen can't be loading and failed at once.
    private enum LoadState {
        case loading
        case loaded([Day])
        case failed
    }

    private let service = RainService()
    @State private var state = LoadState.loading

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Rain in Berlin")
                .task { await load() }
        }
    }

    @ViewBuilder private var content: some View {
        switch state {
        case .loading:
            ProgressView("Loading the forecast…")
        case .loaded(let days):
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
        case .failed:
            ContentUnavailableView {
                Label("No forecast", systemImage: "wifi.exclamationmark")
            } description: {
                Text("Check your connection, then try again.")
            } actions: {
                Button("Try again") {
                    state = .loading
                    Task { await load() }
                }
            }
        }
    }

    private func load() async {
        do {
            state = .loaded(try await service.days())
        } catch {
            print("Couldn't load the forecast: \(error)")
            state = .failed
        }
    }
}

#Preview {
    ContentView()
}
