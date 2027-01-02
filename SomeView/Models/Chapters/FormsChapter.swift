import Foundation

extension BasicsContent {
    static let forms = BasicsContent(
        title: "Forms",
        summary: "One screen for adding and editing, with Save and Cancel.",
        keywords: ["Form", "edit", "add", "save", "cancel", "draft", "validation", "dismiss", "interactiveDismissDisabled", "sheet"],
        intro: ["Most apps have a screen for filling something in: a contact, an event, a coffee. It's usually a Form in a sheet, with Cancel on the left and Save on the right. Form is a container like List that groups controls and styles them for you.",
                "The form doesn't work on the coffee in your list. It works on a copy, called a draft. Structs are copied when you pass them on, so you get that copy for free."],
        tryThis: "Edit the latte, change its name, then swipe the sheet down. Protect unsaved changes and try that again.",
        details: ["Save hands the draft back. The form doesn't know about your list. Whoever opens the form gives it a closure, and Save calls that closure with the draft.",
                  "Cancel only closes the sheet. The draft goes with it. The list never heard about the changes, so there's nothing to undo.",
                  "Save stays disabled until the draft is valid. Here that means a name that isn't only spaces. Say on the form what's missing, because a gray button doesn't explain itself.",
                  "Swiping the sheet down does the same as Cancel, and it's easy to do by accident. interactiveDismissDisabled turns the swipe off while there are unsaved changes. Cancel still works, so nobody gets stuck. If there's a lot to lose, let Cancel ask first. The next lesson, Alerts & dialogs, shows how.",
                  "The same form adds and edits. To add, open it with an empty coffee. To edit, open it with one from the list. A copy keeps its id, so when a coffee comes back, its id tells you whether to replace one or add one."],
        code: """
        struct CoffeeForm: View {
            let original: Coffee
            let onSave: (Coffee) -> Void
            @State private var draft: Coffee
            @Environment(\\.dismiss) private var dismiss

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
                        Stepper("Rating: \\(draft.rating)",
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
        """,
        takeaway: "Edit a copy. Save hands it back, and Cancel throws it away.",
        check: .init(
            prompt: "Someone renames a coffee in the form, then taps Cancel. Why does the list still show the old name?",
            answer: "Only the form's copy was renamed",
            distractors: ["Cancel changes the name back", "The list hasn't been redrawn yet", "The sheet blocks changes to the list"],
            explanation: "The form edits a draft, and the list gets it only when Save hands it back. Cancel has nothing to undo."))
}
