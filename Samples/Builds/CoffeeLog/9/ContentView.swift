import SwiftUI

struct ContentView: View {
    @State private var coffees: [Coffee] = []
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(coffees) { coffee in
                    NavigationLink(value: coffee.id) {
                        CoffeeRow(coffee: coffee)
                    }
                }
            }
            .navigationTitle("Coffee log")
            .navigationDestination(for: UUID.self) { id in
                // The link carries an id, so this finds the coffee as it is now.
                if let coffee = coffees.first(where: { $0.id == id }) {
                    CoffeeDetail(coffee: coffee)
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Log a coffee", systemImage: "plus") { isAdding = true }
                }
            }
            .sheet(isPresented: $isAdding) {
                CoffeeForm { newCoffee in
                    // At the start, so the newest coffee is on top.
                    coffees.insert(newCoffee, at: 0)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
