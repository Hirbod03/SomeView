import SwiftUI

private struct Drink: Identifiable, Hashable {
    let id = UUID()
    var name: String
}

struct Snippet: View {
    private let drinks = [Drink(name: "Latte"), Drink(name: "Mocha")]

    var body: some View {
        NavigationStack {
            List(drinks) { drink in
                NavigationLink(drink.name, value: drink)
            }
        }
    }
}
