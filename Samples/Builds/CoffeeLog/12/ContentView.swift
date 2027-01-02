import SwiftUI

struct ContentView: View {
    // This view owns the store and hands it to the others.
    @State private var store = CoffeeStore()
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.coffees) { coffee in
                    NavigationLink(value: coffee.id) {
                        CoffeeRow(coffee: coffee)
                    }
                }
                .onDelete { positions in
                    store.delete(positions.map { store.coffees[$0].id })
                }
            }
            .navigationTitle("Coffee log")
            .navigationDestination(for: UUID.self) { id in
                CoffeeDetail(store: store, id: id)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Log a coffee", systemImage: "plus") { isAdding = true }
                }
            }
            .sheet(isPresented: $isAdding) {
                CoffeeForm(title: "New coffee", coffee: Coffee(name: "", rating: 3, brew: .pourOver)) {
                    store.add($0)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
