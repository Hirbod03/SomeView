import PhotosUI
import SwiftUI

struct ContentView: View {
    // What was chosen in the picker. The photo itself has to be loaded first.
    @State private var choice: PhotosPickerItem?
    @State private var photo: Image?

    var body: some View {
        VStack(spacing: 24) {
            if let photo {
                // For a picture in Assets, write Image("its name") instead of photo.
                photo
                    .resizable()
                    // Fills the square and keeps the proportions. Try scaledToFit() too.
                    .scaledToFill()
                    .frame(width: 280, height: 280)
                    // Without this, the rest of the photo sticks out of the frame.
                    .clipShape(.rect(cornerRadius: 24))
                    .accessibilityLabel("The photo you chose")
            } else {
                ContentUnavailableView("No photo yet", systemImage: "photo")
                    .frame(width: 280, height: 280)
            }

            // Runs outside your app, so it needs no permission. You only get what was chosen.
            PhotosPicker("Choose a photo", selection: $choice, matching: .images)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .padding()
        // Runs again for each new choice.
        .task(id: choice) {
            guard let choice else { return }
            photo = try? await choice.loadTransferable(type: Image.self)
        }
    }
}

#Preview {
    ContentView()
}
