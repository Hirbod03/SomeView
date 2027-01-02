import SwiftUI

struct ContentView: View {
    @State private var coffees: [Coffee] = []
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(coffees) { coffee in
                    CoffeeRow(coffee: coffee)
                }
            }
            .navigationTitle("Coffee log")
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
