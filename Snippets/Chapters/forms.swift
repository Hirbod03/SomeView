import SwiftUI

enum Brew {
    case espresso, pourOver
}

struct Coffee: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
}

struct CoffeeForm: View {
    let original: Coffee
    let onSave: (Coffee) -> Void
    @State private var draft: Coffee
    @Environment(\.dismiss) private var dismiss

    // @escaping: the closure is kept, to be called later.
    init(coffee: Coffee, onSave: @escaping (Coffee) -> Void) {
        original = coffee
        draft = coffee  // a copy
        self.onSave = onSave
    }

    private var isValid: Bool {
        !draft.name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $draft.name)
                Stepper("Rating: \(draft.rating)",
                        value: $draft.rating, in: 1...5)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(draft)  // hands it back
                        dismiss()      // closes the sheet
                    }
                    .disabled(!isValid)
                }
            }
        }
        // != works because Coffee is Hashable.
        .interactiveDismissDisabled(draft != original)
    }
}

struct CoffeeList: View {
    @State private var coffees: [Coffee] = []
    // The sheet is open while there's a coffee in here.
    @State private var editing: Coffee?

    var body: some View {
        List {
            ForEach(coffees) { coffee in
                Button(coffee.name) { editing = coffee }
            }
            Button("Add a coffee") {
                editing = Coffee(name: "", rating: 3, brew: .pourOver)
            }
        }
        .sheet(item: $editing) { coffee in
            CoffeeForm(coffee: coffee) { save($0) }
        }
    }

    private func save(_ coffee: Coffee) {
        if let index = coffees.firstIndex(where: { $0.id == coffee.id }) {
            coffees[index] = coffee  // edited
        } else {
            coffees.append(coffee)   // new
        }
    }
}
