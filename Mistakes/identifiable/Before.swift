// Error: Referencing initializer 'init(_:content:)' on 'ForEach' requires that 'Coffee' conform to 'Identifiable'
import SwiftUI

struct Coffee {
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
