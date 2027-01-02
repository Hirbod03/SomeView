import SwiftUI

struct CoffeeForm: View {
    let title: String
    let savedPhoto: URL?
    // Called with the finished coffee, and a new photo if one was chosen. What happens to them is
    // up to the screen that opened the form.
    let onSave: (Coffee, Data?) -> Void

    @Environment(\.dismiss) private var dismiss
    // Belongs to this form, and becomes part of the log only on Save.
    @State private var draft: Coffee
    // How the coffee was when the form opened, to see if anything changed. It's in @State
    // because a plain property gets a new value each time the screen behind is updated.
    @State private var original: Coffee
    // Nil as long as no new photo was chosen.
    @State private var newPhoto: UIImage?
    @State private var isLoadingPhoto = false
    @State private var isConfirmingCancel = false

    init(title: String, coffee: Coffee, savedPhoto: URL? = nil, onSave: @escaping (Coffee, Data?) -> Void) {
        self.title = title
        self.savedPhoto = savedPhoto
        self.onSave = onSave
        original = coffee
        draft = coffee  // a copy, with the same id
    }

    // What was typed, without spaces before or after it.
    private var trimmedName: String {
        draft.name.trimmingCharacters(in: .whitespaces)
    }

    private var hasChanges: Bool { draft != original || newPhoto != nil }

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

                    Picker("Size", selection: $draft.size) {
                        // The tags are optional too, because they have to match the selection.
                        Text("Not set").tag(nil as Size?)
                        ForEach(Size.allCases, id: \.self) { size in
                            Text(size.rawValue).tag(size as Size?)
                        }
                    }

                    Stepper(value: $draft.rating, in: 1...5) {
                        VStack(alignment: .leading) {
                            Text("Rating")
                            RatingView(rating: draft.rating)
                        }
                    }
                }

                PhotoSection(photo: $newPhoto, isLoading: $isLoadingPhoto, savedPhoto: draft.photo == nil ? nil : savedPhoto) {
                    newPhoto = nil
                    draft.photo = nil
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
                    Button("Cancel") {
                        if hasChanges {
                            isConfirmingCancel = true
                        } else {
                            dismiss()
                        }
                    }
                    .confirmationDialog("Discard your changes?", isPresented: $isConfirmingCancel,
                                        titleVisibility: .visible) {
                        Button("Discard changes", role: .destructive) { dismiss() }
                        Button("Keep editing", role: .cancel) {}
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedName.isEmpty || isLoadingPhoto)
                }
            }
            // Swiping the form away would skip the question.
            .interactiveDismissDisabled(hasChanges)
        }
    }

    private func save() {
        draft.name = trimmedName
        // JPEG makes small files. At 0.8, hardly anyone sees the difference.
        onSave(draft, newPhoto?.jpegData(compressionQuality: 0.8))
        dismiss()
    }
}

#Preview {
    CoffeeForm(title: "New coffee", coffee: Coffee(name: "", rating: 3, brew: .pourOver)) { _, _ in }
}
