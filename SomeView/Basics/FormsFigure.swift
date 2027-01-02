import SwiftUI

private enum Brew: String, CaseIterable {
    case espresso = "Espresso"
    case pourOver = "Pour-over"
    case frenchPress = "French press"
}

private struct Coffee: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
}

/// A list of coffees with a real form, to lose changes with and then protect them.
struct FormsFigure: View {
    /// How the sheet was closed last.
    fileprivate enum Ending { case saved, cancelled, swiped }

    @State private var coffees = [Coffee(name: "Latte", rating: 4, brew: .espresso)]
    @State private var editing: Coffee?
    @State private var isProtected = false
    @State private var hasChanges = false
    @State private var ending: Ending?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 6) {
                ForEach(coffees) { coffee in
                    Button { open(coffee) } label: { row(coffee) }
                        .buttonStyle(.plain)
                        .accessibilityHint("Opens the form")
                }
            }
            Button("Add a coffee", systemImage: "plus") {
                open(Coffee(name: "", rating: 3, brew: .pourOver))
            }
            .buttonStyle(.bordered)
            Toggle("Protect unsaved changes", isOn: $isProtected)
            Caption(explanation)
                .frame(minHeight: 44, alignment: .top)
        }
        .sheet(item: $editing) { coffee in
            CoffeeForm(coffee: coffee, isProtected: isProtected,
                       hasChanges: $hasChanges, ending: $ending, onSave: save)
        }
    }

    private func row(_ coffee: Coffee) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(coffee.name).font(.headline)
                Text("\(coffee.rating) of 5, \(coffee.brew.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("Edit").foregroundStyle(Color.accentColor)
        }
        .padding(12)
        .background(.inset, in: .rect(cornerRadius: 12))
        .contentShape(.rect)
    }

    private var explanation: String {
        switch ending {
        case nil: "This is the list. The form opens on top of it."
        case .saved: "Save handed the draft back, and the list took it."
        case .cancelled: "Cancel closed the sheet. The list is as it was."
        case .swiped where hasChanges: "The swipe closed the sheet, and the changes are gone."
        case .swiped: "The swipe closed the sheet. Nothing had changed, so nothing was lost."
        }
    }

    private func open(_ coffee: Coffee) {
        hasChanges = false
        // Cancel and Save say so. Nothing does for a swipe.
        ending = .swiped
        editing = coffee
    }

    private func save(_ coffee: Coffee) {
        if let index = coffees.firstIndex(where: { $0.id == coffee.id }) {
            coffees[index] = coffee
        } else {
            coffees.append(coffee)
        }
    }
}

private struct CoffeeForm: View {
    let original: Coffee
    let isProtected: Bool
    /// Only for the explanation in the figure.
    @Binding var hasChanges: Bool
    @Binding var ending: FormsFigure.Ending?
    let onSave: (Coffee) -> Void
    @State private var draft: Coffee
    @Environment(\.dismiss) private var dismiss

    init(coffee: Coffee, isProtected: Bool, hasChanges: Binding<Bool>,
         ending: Binding<FormsFigure.Ending?>, onSave: @escaping (Coffee) -> Void) {
        original = coffee
        self.isProtected = isProtected
        _hasChanges = hasChanges
        _ending = ending
        self.onSave = onSave
        draft = coffee
    }

    private var isNew: Bool { original.name.isEmpty }

    private var isValid: Bool {
        !draft.name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $draft.name)
                    Picker("Brew", selection: $draft.brew) {
                        ForEach(Brew.allCases, id: \.self) { brew in
                            Text(brew.rawValue)
                        }
                    }
                    Stepper("Rating: \(draft.rating)", value: $draft.rating, in: 1...5)
                } footer: {
                    if !isValid { Text("Give the coffee a name to save it.") }
                }
                Section {
                    LabeledContent("The draft", value: describe(draft))
                    LabeledContent("The list", value: isNew ? "doesn't have it yet" : describe(original))
                } header: {
                    Text("Behind the scenes")
                } footer: {
                    Text(swipeNote)
                }
            }
            .navigationTitle(isNew ? "New coffee" : "Edit coffee")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        ending = .cancelled
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        ending = .saved
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
        .interactiveDismissDisabled(isProtected && draft != original)
        .onChange(of: draft) { hasChanges = draft != original }
    }

    private func describe(_ coffee: Coffee) -> String {
        let name = coffee.name.isEmpty ? "no name" : "“\(coffee.name)”"
        return "\(name), \(coffee.rating) of 5, \(coffee.brew.rawValue)"
    }

    private var swipeNote: String {
        if draft == original {
            "No unsaved changes. Swipe down to close."
        } else if isProtected {
            "Unsaved changes, and they're protected. Try to swipe down."
        } else {
            "Unsaved changes. Swiping down loses them."
        }
    }
}
