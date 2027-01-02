import SwiftUI

struct ContentView: View {
    private let drinks = ["Café au lait", "Cocoa", "Cortado", "Espresso", "Green tea", "Iced tea", "Latte", "Mocha"]

    @State private var query = ""

    // Worked out from the data and the query, so it's always up to date.
    private var results: [String] {
        if query.isEmpty { return drinks }
        // Ignores capitals and accents, so “cafe” finds “Café au lait”.
        return drinks.filter { $0.localizedStandardContains(query) }
    }

    var body: some View {
        // The search field needs a navigation stack around it.
        NavigationStack {
            List(results, id: \.self) { drink in
                Text(drink)
            }
            .overlay {
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                }
            }
            .navigationTitle("Drinks")
            .searchable(text: $query, prompt: "Find a drink")
        }
    }
}

#Preview {
    ContentView()
}
