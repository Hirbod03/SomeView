import SwiftUI

struct CoffeeForm: View {
    // Called with the finished coffee. What happens to it is up to the screen that opened the form.
    let onSave: (Coffee) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var brew = Brew.pourOver
    @State private var rating = 3

    // What was typed, without spaces before or after it.
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name (required)") {
                    TextField("Name", text: $name, prompt: Text("Flat white"))
                        .accessibilityLabel("Name")
                }

                Section {
                    Picker("Brew", selection: $brew) {
                        ForEach(Brew.allCases, id: \.self) { brew in
                            Text(brew.rawValue)
                        }
                    }

                    Stepper(value: $rating, in: 1...5) {
                        VStack(alignment: .leading) {
                            Text("Rating")
                            RatingView(rating: rating)
                        }
                    }
                }
            }
            .navigationTitle("New coffee")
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
        onSave(Coffee(name: trimmedName, rating: rating, brew: brew))
        dismiss()
    }
}

#Preview {
    CoffeeForm { _ in }
}
