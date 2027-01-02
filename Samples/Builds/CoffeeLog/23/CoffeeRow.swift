import SwiftUI

struct CoffeeRow: View {
    let coffee: Coffee
    let photo: URL?

    var body: some View {
        HStack(spacing: 12) {
            if let photo {
                AsyncImage(url: photo) { image in
                    image
                        .resizable()
                        // Here the shape matters more than the edges of the photo.
                        .scaledToFill()
                } placeholder: {
                    Color(.secondarySystemFill)
                }
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: 10))
                // The name next to it says what it is.
                .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(coffee.name)
                    .font(.headline)
                Text(coffee.brew.rawValue)
                    .foregroundStyle(.secondary)
                RatingView(rating: coffee.rating)
            }
        }
    }
}

#Preview {
    CoffeeRow(coffee: Coffee(name: "Flat white", rating: 4, brew: .espresso), photo: nil)
}
