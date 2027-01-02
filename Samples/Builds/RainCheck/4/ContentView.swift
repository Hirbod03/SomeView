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
    // Remembered, so the app opens with the place from last time.
    @AppStorage("place") private var place = Place.berlin

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Rain in \(place.rawValue)")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Picker("Place", selection: $place) {
                            ForEach(Place.allCases, id: \.self) { place in
                                Text(place.rawValue)
                            }
                        }
                    }
                }
                // Starts again for each new place, and cancels the work for the old one.
                .task(id: place) {
                    state = .loading
                    await load()
                }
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
            // Doesn't go back to .loading. That would remove the list, which shows a spinner itself.
            .refreshable { await load() }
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
        let asked = place
        let result: LoadState
        do {
            result = .loaded(try await service.days(for: asked))
        } catch {
            print("Couldn't load the forecast for \(asked.rawValue): \(error)")
            result = .failed
        }
        // Someone may have chosen another place in the meantime. Then this answer is too late.
        if asked == place && !Task.isCancelled {
            state = result
        }
    }
}

#Preview {
    ContentView()
}
