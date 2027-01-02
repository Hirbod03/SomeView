import SwiftUI

struct CoffeeRow: View {
    let coffee: Coffee

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(coffee.name)
                .font(.headline)
            Text(coffee.brew.rawValue)
                .foregroundStyle(.secondary)
            RatingView(rating: coffee.rating)
        }
    }
}

#Preview {
    CoffeeRow(coffee: Coffee(name: "Flat white", rating: 4, brew: .espresso))
}
