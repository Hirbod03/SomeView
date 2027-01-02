import SwiftUI

struct CoffeeDetail: View {
    let store: CoffeeStore
    let id: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    var body: some View {
        // Looked up each time, so this screen always shows the coffee as it is now.
        if let coffee = store.coffee(id: id) {
            List {
                if let photo = store.photoURL(of: coffee) {
                    SavedPhoto(url: photo)
                }

                Section {
                    LabeledContent("Brew", value: coffee.brew.rawValue)
                    if let size = coffee.size {
                        LabeledContent("Size", value: size.rawValue)
                    }
                    LabeledContent("Rating") {
                        RatingView(rating: coffee.rating)
                    }
                    LabeledContent("Logged") {
                        Text(coffee.date.formatted(date: .abbreviated, time: .shortened))
                    }
                }

                if !coffee.notes.isEmpty {
                    Section("Notes") {
                        Text(coffee.notes)
                    }
                }

                Section {
                    // One tap is easy to do by accident, and there's no way to undo this.
                    Button("Delete coffee", role: .destructive) { isConfirmingDelete = true }
                        .confirmationDialog("Delete this coffee?", isPresented: $isConfirmingDelete,
                                            titleVisibility: .visible) {
                            Button("Delete", role: .destructive) {
                                store.delete([id])
                                dismiss()
                            }
                        } message: {
                            Text("You can't undo this.")
                        }
                }
            }
            .navigationTitle(coffee.name)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { isEditing = true }
                }
            }
            .sheet(isPresented: $isEditing) {
                CoffeeForm(title: "Edit coffee", coffee: coffee, savedPhoto: store.photoURL(of: coffee)) {
                    store.update($0, photo: $1)
                }
            }
        }
    }
}

// The preview needs a store with a coffee in it. It has no file, so the preview saves nothing.
#Preview {
    let store = CoffeeStore(file: nil)
    let coffee = Coffee(name: "Flat white", rating: 4, brew: .espresso, notes: "Nutty and sweet.")
    store.add(coffee)
    return NavigationStack {
        CoffeeDetail(store: store, id: coffee.id)
    }
}
