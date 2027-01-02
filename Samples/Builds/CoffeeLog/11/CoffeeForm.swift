import SwiftUI

struct CoffeeForm: View {
    let title: String
    // Called with the finished coffee. What happens to it is up to the screen that opened the form.
    let onSave: (Coffee) -> Void

    @Environment(\.dismiss) private var dismiss
    // Belongs to this form, and becomes part of the log only on Save.
    @State private var draft: Coffee

    init(title: String, coffee: Coffee, onSave: @escaping (Coffee) -> Void) {
        self.title = title
        self.onSave = onSave
        draft = coffee  // a copy, with the same id
    }

    // What was typed, without spaces before or after it.
    private var trimmedName: String {
        draft.name.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name (required)") {
                    TextField("Name", text: $draft.name, prompt: Text("Flat white"))
                        .accessibilityLabel("Name")
                }

                Section {
                    Picker("Brew", selection: $draft.brew) {
                        ForEach(Brew.allCases, id: \.self) { brew in
                            Text(brew.rawValue)
                        }
                    }

                    Stepper(value: $draft.rating, in: 1...5) {
                        VStack(alignment: .leading) {
                            Text("Rating")
                            RatingView(rating: draft.rating)
                        }
                    }
                }

                Section("Notes") {
                    TextField("Notes", text: $draft.notes, prompt: Text("Nutty and sweet"), axis: .vertical)
                        .accessibilityLabel("Notes")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private func save() {
        draft.name = trimmedName
        onSave(draft)
        dismiss()
    }
}

#Preview {
    CoffeeForm(title: "New coffee", coffee: Coffee(name: "", rating: 3, brew: .pourOver)) { _ in }
}
