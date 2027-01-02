import SwiftUI

// Identifiable lets the list tell rows apart, even if two have the same name.
struct Item: Identifiable {
    let id = UUID()
    let name: String
}

struct ContentView: View {
    @State private var items = [
        Item(name: "Oat milk"),
        Item(name: "Bananas"),
        Item(name: "Coffee")
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(items) { item in
                    Text(item.name)
                }
                // Swipe a row to the left to delete it.
                .onDelete { items.remove(atOffsets: $0) }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Shopping")
            .toolbar {
                // Swiping is easy to miss. Edit is a visible way to delete.
                EditButton()
                Button("Add bread", systemImage: "plus") {
                    withAnimation {
                        items.append(Item(name: "Bread"))
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
