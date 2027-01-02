import SwiftUI

/// The finished rain app, with made-up weather. SomeView itself doesn't use the internet for it,
/// so the switch stands for a lost connection. Its views are copies of the samples.
struct RainCheckResult: View {
    @State private var isOffline = false

    var body: some View {
        FinishedApp(title: "Rain check") {
            List {
                Text("Rain in Berlin")
                    .font(.largeTitle.bold())
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                ForEach(Place.berlin.days) { DayRow(day: $0) }
            }
            .tint(.blue)
        } app: {
            VStack(spacing: 0) {
                RainCheck(isOffline: isOffline)
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("No connection", isOn: $isOffline)
                        // Not part of the app above, so it looks standard.
                        .tint(nil)
                    Caption("This weather is made up. Your app will have the real one. Turn off the connection, then pull the list down.")
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.surface)
            }
        }
    }
}

private struct RainCheck: View {
    private enum LoadState {
        case loading
        case loaded([Day])
        case failed
    }

    let isOffline: Bool
    @State private var state = LoadState.loading
    @State private var place = Place.berlin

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
            List(days) { DayRow(day: $0) }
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
        try? await Task.sleep(for: .seconds(1))
        if asked == place && !Task.isCancelled {
            state = isOffline ? .failed : .loaded(asked.days)
        }
    }
}

private enum Place: String, CaseIterable {
    case berlin = "Berlin"
    case lima = "Lima"
    case mumbai = "Mumbai"
    case seattle = "Seattle"

    var days: [Day] {
        let chances = switch self {
        case .berlin: [100, 25, 3]
        case .lima: [0, 2, 1]
        case .mumbai: [5, 45, 80]
        case .seattle: [90, 75, 60]
        }
        return zip(["Today", "Tomorrow", "In two days"], chances).map { Day(name: $0, rainChance: $1) }
    }
}

private struct Day: Identifiable {
    let name: String
    let rainChance: Int

    var id: String { name }

    var advice: String {
        switch rainChance {
        case 60...: "Take an umbrella"
        case 30..<60: "It may rain"
        default: "Leave the umbrella at home"
        }
    }

    var symbol: String {
        switch rainChance {
        case 60...: "cloud.rain.fill"
        case 30..<60: "cloud.fill"
        default: "sun.max.fill"
        }
    }
}

private struct DayRow: View {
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
                Image(systemName: day.symbol)
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview {
    RainCheckResult()
}
