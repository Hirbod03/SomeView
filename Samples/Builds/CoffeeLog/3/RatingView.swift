import SwiftUI

struct RatingView: View {
    let rating: Int

    var body: some View {
        Text(String(repeating: "★", count: rating) + String(repeating: "☆", count: 5 - rating))
            .foregroundStyle(.orange)
            .accessibilityLabel("\(rating) of 5 stars")
    }
}

#Preview {
    RatingView(rating: 4)
}
