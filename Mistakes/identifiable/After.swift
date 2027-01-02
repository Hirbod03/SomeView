import SwiftUI

struct Coffee: Identifiable {
    let id = UUID()
    var name: String
}

struct CoffeeList: View {
    let coffees: [Coffee]

    var body: some View {
        List {
            ForEach(coffees) { coffee in
                Text(coffee.name)
            }
        }
    }
}
