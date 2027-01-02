import Foundation

extension BasicsContent {
    static let owners = BasicsContent(
        title: "Who owns this?",
        summary: "Where each piece of data should live.",
        keywords: ["@Observable", "@Bindable", "@Environment", "@State", "@Binding", "class", "model", "shared data", "reference type"],
        intro: ["Each piece of data has one owner, and everyone else borrows it. You've seen that with a parent and its child. It's the same for whole screens: a list, a form and a statistics screen may all need the same coffees.",
                "Structs are copied when you pass them on, so they can't be shared like that. Classes can. A class is another kind of type, and passing one on doesn't copy it. Every screen gets the same one.",
                "Write @Observable in front of a class, and SwiftUI updates the views that use its data when that data changes."],
        tryThis: "Add a coffee on one screen and compare. Then let the screens share one log.",
        details: ["When you add a piece of data, ask who uses it.",
                  "Only this view? Make it @State private var. Whether a sheet is open is a good example.",
                  "A child that changes one value of its parent? The parent keeps it in @State, and the child has a @Binding.",
                  "Many screens? Put it in an @Observable class. One view above all of them makes the log and keeps it in @State. It can pass the log to a child like any other value, or offer it to every view inside with .environment(log).",
                  "A view further down gets it with @Environment(CoffeeLog.self). If no view above it offers a log, the app crashes when that view appears.",
                  "Any view that has the log can read it and change it. Only controls that need a binding, such as a text field, ask for one more step: mark the log @Bindable, and $log.title is a binding to its title."],
        code: """
        @Observable
        class CoffeeLog {
            var title = "My coffees"
            var coffees: [Coffee] = []
        }

        struct ContentView: View {
            // The owner
            @State private var log = CoffeeLog()

            var body: some View {
                NavigationStack {
                    CoffeeList()
                }
                .environment(log)
            }
        }

        struct CoffeeList: View {
            // Borrows it from the environment
            @Environment(CoffeeLog.self) private var log

            var body: some View {
                List {
                    TitleField(log: log)
                    ForEach(log.coffees) { coffee in
                        Text(coffee.name)
                    }
                }
            }
        }

        struct TitleField: View {
            // Is given it, and needs a binding
            @Bindable var log: CoffeeLog

            var body: some View {
                TextField("Title", text: $log.title)
            }
        }
        """,
        takeaway: "Start with @State. If many screens need the data, move it into one @Observable class that they all share.",
        check: .init(
            prompt: "A list, a form and a statistics screen all use the same coffees. Where should the coffees live?",
            answer: "In an @Observable class that one view owns",
            distractors: ["In @State on each of the three screens", "In a struct that gets passed on to each screen", "In the form, because that's where they're added"],
            explanation: "All three get the same log, so a coffee added in the form shows up everywhere. With copies, the screens would disagree."))
}
