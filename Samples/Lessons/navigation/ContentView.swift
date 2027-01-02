import SwiftUI

struct Coffee: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var rating: Int
}

struct ContentView: View {
    @State private var coffees = [
        Coffee(name: "Latte", rating: 4),
        Coffee(name: "Mocha", rating: 5),
        Coffee(name: "Cortado", rating: 3)
    ]
    // The open screens, from the bottom of the pile to the top.
    @State private var path: [Coffee] = []

    var body: some View {
        NavigationStack(path: $path) {
            List(coffees) { coffee in
                NavigationLink(coffee.name, value: coffee)
            }
            .navigationTitle("Coffees")
            .navigationDestination(for: Coffee.self) { coffee in
                CoffeeDetail(coffee: coffee)
            }
            .toolbar {
                Button("Open two") { path = [coffees[0], coffees[1]] }
            }
        }
    }
}

struct CoffeeDetail: View {
    let coffee: Coffee

    var body: some View {
        List {
            LabeledContent("Rating", value: "\(coffee.rating) of 5")
        }
        .navigationTitle(coffee.name)
    }
}

#Preview {
    ContentView()
}
