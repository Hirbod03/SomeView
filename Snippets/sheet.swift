import SwiftUI

private struct EditView: View {
    var body: some View { Text("Edit") }
}

struct Snippet: View {
    @State private var isEditing = false

    var body: some View {
        Button("Edit") { isEditing = true }
            .sheet(isPresented: $isEditing) {
                EditView()
            }
    }
}
