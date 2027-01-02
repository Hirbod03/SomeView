import SwiftUI

struct Snippet: View {
    @State private var isAsking = false

    var body: some View {
        Button("Delete", role: .destructive) { isAsking = true }
            .alert("Delete this note?", isPresented: $isAsking) {
                Button("Delete", role: .destructive) { delete() }
                Button("Cancel", role: .cancel) { }
            }
    }

    private func delete() { }
}
