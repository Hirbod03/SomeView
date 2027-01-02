// Crashes: Fatal error: No Observable object of type Store found.
import SwiftUI

@Observable class Store {
    var coffees = ["Latte"]
}

struct CoffeeList: View {
    @Environment(Store.self) private var store

    var body: some View {
        List(store.coffees, id: \.self) { Text($0) }
    }
}

#Preview {
    CoffeeList()
}
