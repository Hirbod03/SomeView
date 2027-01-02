import SwiftUI

struct ContentView: View {
    // This view owns the store and hands it to the others.
    @State private var store = CoffeeStore(file: .documentsDirectory.appending(path: "coffees.json"))
    @State private var isAdding = false
    @State private var search = ""

    // Worked out from the coffees and the search, so there's no second list to keep up to date.
    private var shown: [Coffee] {
        if search.isEmpty { return store.coffees }
        return store.coffees.filter {
            $0.name.localizedStandardContains(search) || $0.notes.localizedStandardContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // In the list and not in an alert, so it isn't gone after one tap.
                if let problem = store.problem {
                    Section {
                        Label(problem.rawValue, systemImage: "exclamationmark.triangle")
                        if problem == .unsaved {
                            Button("Save again") { store.save() }
                        }
                    }
                }

                ForEach(shown) { coffee in
                    NavigationLink(value: coffee.id) {
                        CoffeeRow(coffee: coffee, photo: store.photoURL(of: coffee))
                    }
                }
                .onDelete { positions in
                    // Positions among the rows on screen, which can be search results.
                    store.delete(positions.map { shown[$0].id })
                }
            }
            .overlay {
                if store.coffees.isEmpty {
                    ContentUnavailableView("No coffees yet", systemImage: "cup.and.saucer",
                                           description: Text("Tap + to log your first one."))
                } else if shown.isEmpty {
                    ContentUnavailableView.search(text: search)
                }
            }
            .navigationTitle("Coffee log")
            .searchable(text: $search, prompt: "Name or notes")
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
                    store.add($0, photo: $1)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
