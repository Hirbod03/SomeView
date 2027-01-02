import SwiftUI

// All of a photo from the store, as large as there's room.
struct SavedPhoto: View {
    let url: URL

    var body: some View {
        // Also works for files, and the screen doesn't wait for it.
        AsyncImage(url: url) { image in
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            ProgressView()
        }
        .frame(maxWidth: .infinity, minHeight: 120, maxHeight: 240)
        .accessibilityLabel("Photo of this coffee")
    }
}
