import SwiftUI

struct ContentView: View {
    @State private var days: [Day] = []

    var body: some View {
        NavigationStack {
            List(days) { day in
                DayRow(day: day)
            }
            .navigationTitle("Rain in Berlin")
            .onAppear(perform: showExample)
        }
    }

    private func showExample() {
        do {
            let data = Data(Forecast.example.utf8)
            days = try JSONDecoder().decode(Forecast.self, from: data).days
        } catch {
            print("Couldn't read the example: \(error)")
        }
    }
}

#Preview {
    ContentView()
}
