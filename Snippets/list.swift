import SwiftUI

private struct Note: Identifiable {
    let id = UUID()
    var title: String
}

struct Snippet: View {
    @State private var notes = [Note(title: "Milk"), Note(title: "Bread")]

    var body: some View {
        List {
            ForEach(notes) { note in
                Text(note.title)
            }
            .onDelete { notes.remove(atOffsets: $0) }
        }
    }
}
