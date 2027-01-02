import PhotosUI
import SwiftUI

struct ContentView: View {
    // What was chosen in the picker. The photo itself has to be loaded first.
    @State private var choice: PhotosPickerItem?
    @State private var photo: Image?
    @State private var hasFailed = false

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
                ContentUnavailableView(hasFailed ? "This photo can't be opened" : "No photo yet", systemImage: "photo")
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
            // Image can only load PNG and JPEG by itself. UIImage knows many more formats.
            let data = try? await choice.loadTransferable(type: Data.self)
            // Something else was chosen in the meantime.
            if Task.isCancelled { return }
            photo = data.flatMap(UIImage.init(data:)).map(Image.init(uiImage:))
            hasFailed = photo == nil
        }
    }
}

#Preview {
    ContentView()
}
