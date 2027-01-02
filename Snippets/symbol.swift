import SwiftUI

struct Snippet: View {
    var body: some View {
        Button(action: delete) {
            Image(systemName: "trash")
        }
        .accessibilityLabel("Delete photo")
    }

    private func delete() { }
}
