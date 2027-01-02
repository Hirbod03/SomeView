import PhotosUI
import SwiftUI

// The part of the form with the photo.
struct PhotoSection: View {
    @Binding var photo: UIImage?
    // The form can't be saved in the meantime, or the photo would be missing.
    @Binding var isLoading: Bool
    // Where the photo is that the coffee already has.
    let savedPhoto: URL?
    let onRemove: () -> Void
    // What was chosen in the picker. The photo itself has to be loaded first.
    @State private var choice: PhotosPickerItem?
    @State private var hasFailed = false

    var body: some View {
        Section("Photo") {
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 240)
                    .accessibilityLabel("Photo of this coffee")
            } else if let savedPhoto {
                SavedPhoto(url: savedPhoto)
            }

            if isLoading {
                // A photo that's only in iCloud has to be downloaded first.
                ProgressView("Loading the photo…")
            } else if hasFailed {
                Label("This photo can't be opened. Try another one.", systemImage: "exclamationmark.triangle")
            }

            // Runs outside your app, so it needs no permission. You only get what was chosen.
            PhotosPicker(photo == nil && savedPhoto == nil ? "Choose a photo" : "Choose another photo",
                         selection: $choice, matching: .images)
                .onChange(of: choice) { _, item in
                    guard let item else { return }
                    Task { await load(item) }
                }

            if photo != nil || savedPhoto != nil {
                Button("Remove the photo", role: .destructive) {
                    // So that the same photo can be chosen again.
                    choice = nil
                    isLoading = false
                    onRemove()
                }
            }
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        isLoading = true
        let data = try? await item.loadTransferable(type: Data.self)
        let loaded = await data.flatMap(UIImage.init(data:))?.shrunk()
        // Something else was chosen in the meantime.
        guard item == choice else { return }
        isLoading = false
        hasFailed = loaded == nil
        if let loaded { photo = loaded }
    }
}

extension UIImage {
    // Large enough to fill an iPhone's screen, and much smaller than what the camera takes.
    func shrunk() async -> UIImage? {
        // Never more than 1, because enlarging a small picture only makes its file larger.
        let scale = min(1, 1200 / max(size.width, size.height))
        return await byPreparingThumbnail(ofSize: CGSize(width: size.width * scale, height: size.height * scale))
    }
}

#Preview {
    Form {
        PhotoSection(photo: .constant(nil), isLoading: .constant(false), savedPhoto: nil) {}
    }
}
