// Error: Missing argument for parameter 'rating' in call
import SwiftUI

struct CoffeeRow: View {
    let name: String
    let rating: Int

    var body: some View {
        Text("\(name): \(rating)")
    }
}

#Preview {
    CoffeeRow(name: "Latte")
}
