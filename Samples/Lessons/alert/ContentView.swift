import SwiftUI

struct ContentView: View {
    @State private var photos = 12
    @State private var isDeleting = false
    @State private var isErasing = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Photos: \(photos)")
                .font(.title)

            // A dialog suits a choice about something the person just did.
            Button("Delete a photo") { isDeleting = true }
                .confirmationDialog("Delete this photo?", isPresented: $isDeleting,
                                    titleVisibility: .visible) {
                    Button("Delete", role: .destructive) { photos -= 1 }
                    Button("Cancel", role: .cancel) { }
                }

            // An alert stops everything, so it's kept for losing them all.
            Button("Erase all photos", role: .destructive) { isErasing = true }
                .alert("Erase all photos?", isPresented: $isErasing) {
                    Button("Erase", role: .destructive) { photos = 0 }
                    // Any button closes the alert, so this one has nothing to do.
                    Button("Cancel", role: .cancel) { }
                } message: {
                    Text("You can't undo this.")
                }
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
        .disabled(photos == 0)
    }
}

#Preview {
    ContentView()
}
