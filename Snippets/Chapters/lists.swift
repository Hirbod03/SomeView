import SwiftUI

enum Brew {
    case espresso, pourOver
}

struct Coffee: Identifiable {
    let id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
}

struct CoffeeList: View {
    @State private var coffees = [
        Coffee(name: "Latte", rating: 2, brew: .pourOver),
        Coffee(name: "Latte", rating: 5, brew: .espresso)
    ]
    @State private var search = ""

    // What to show. It's worked out again on every change.
    private var shown: [Coffee] {
        coffees
            .filter {
                search.isEmpty
                    || $0.name.localizedStandardContains(search)
            }
            .sorted { $0.rating > $1.rating }
    }

    var body: some View {
        NavigationStack {
            List {
                // No id needed: Coffee is Identifiable.
                ForEach(shown) { coffee in
                    Text("\(coffee.name), \(coffee.rating) of 5")
                }
                .onDelete { positions in
                    let ids = positions.map { shown[$0].id }
                    coffees.removeAll { ids.contains($0.id) }
                }

                Button("Add a mocha") {
                    coffees.append(Coffee(name: "Mocha", rating: 4,
                                          brew: .espresso))
                }
            }
            .searchable(text: $search)
        }
    }
}
