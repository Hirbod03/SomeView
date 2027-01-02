import Foundation

extension BasicsContent {
    static let structs = BasicsContent(
        title: "Structs and enums",
        summary: "How to describe your own data.",
        keywords: ["struct", "enum", "switch", "closure", "$0", "filter", "Identifiable", "UUID", "copy", "value type"],
        intro: ["An app has its own kinds of data. A coffee log needs coffees, and each one has a name, a rating and a way it was brewed.",
                "A struct groups values like these into one type. You've met structs before, because every view is one. Swift also gives a struct an initializer with its properties, so you can write Coffee(name: \"Latte\", rating: 4, brew: .espresso).",
                "A struct is a value, like a number. When you put it in another variable, you copy it."],
        tryThis: "Copy a coffee, then predict what renaming the copy does.",
        details: ["Nothing can change your coffee from somewhere else, because everyone else has a copy. To change the original, change it where it lives, or through a binding.",
                  "An enum is a type with a fixed set of choices. A brew is one of the three below, so you can't misspell it like a piece of text. A switch says what to do for each choice, and the code won't compile if you forget one.",
                  "String gives each choice some text, its rawValue. CaseIterable gives you all the choices in order, as Brew.allCases.",
                  "Two coffees can have the same name, so each gets an id to tell them apart. Identifiable is a promise that a type has one. Lists rely on it.",
                  "The part in braces after filter is a closure: a function without a name, like a button's action. Filter runs it for every coffee and keeps those where the answer is true. $0 is short for the closure's first argument, which is the coffee it's looking at."],
        code: """
        enum Brew: String, CaseIterable {
            case espresso = "Espresso"
            case pourOver = "Pour-over"
            case frenchPress = "French press"

            var minutes: Int {
                switch self {
                case .espresso: 1
                case .pourOver: 3
                case .frenchPress: 4
                }
            }
        }

        struct Coffee: Identifiable {
            let id = UUID()
            var name: String
            var rating: Int
            var brew: Brew
        }

        let coffees = [
            Coffee(name: "Latte", rating: 4, brew: .espresso),
            Coffee(name: "Kenya", rating: 2, brew: .pourOver)
        ]
        let good = coffees.filter { $0.rating > 3 }

        // The same, without the short name
        let alsoGood = coffees.filter { coffee in
            coffee.rating > 3
        }
        """,
        takeaway: "Use a struct for things that have several properties, and an enum for a choice from a fixed set.",
        check: .init(
            prompt: "What does coffees.filter { $0.name.isEmpty } give you?",
            answer: "The coffees without a name",
            distractors: ["The coffees that have a name", "The first coffee without a name", "True, if a coffee has no name"],
            explanation: "Filter keeps every coffee for which the closure is true. $0 is the coffee it's looking at."))
}
