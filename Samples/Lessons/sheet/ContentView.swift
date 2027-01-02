import SwiftUI

struct ContentView: View {
    @State private var isPresented = false
    @State private var notes = ["Water the plants"]

    var body: some View {
        List {
            ForEach(notes.indices, id: \.self) { Text(notes[$0]) }
            Button("Write a note") { isPresented = true }
        }
        .sheet(isPresented: $isPresented) {
            DetailView { notes.append($0) }
                .presentationDetents([.medium, .large])
        }
    }
}

struct DetailView: View {
    let save: (String) -> Void
    @Environment(\.dismiss) private var dismiss  // closes the sheet
    @State private var text = ""
    @State private var isConfirming = false

    var body: some View {
        // The stack gives the sheet a bar for its buttons.
        NavigationStack {
            Form {
                // The axis lets the field grow with the text, instead of staying on one line.
                TextField("Your note", text: $text, axis: .vertical)
            }
            .navigationTitle("New note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if text.isEmpty { dismiss() } else { isConfirming = true }
                    }
                    .confirmationDialog("Throw this note away?", isPresented: $isConfirming,
                                        titleVisibility: .visible) {
                        Button("Discard Note", role: .destructive) { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        save(text)
                        dismiss()
                    }
                    .disabled(text.isEmpty)
                }
            }
        }
        // A stray swipe can't lose the text. Cancel still closes the sheet, and asks first.
        .interactiveDismissDisabled(!text.isEmpty)
    }
}

#Preview {
    ContentView()
}
